import Foundation

@MainActor private final class MemoryRecords: CheckoutResumePersisting {
    var records: [String: CheckoutResumeRecord] = [:]
    var beforeSave: (() -> Void)?
    var afterSave: (() -> Void)?
    var failNextSave = false
    var writes = 0
    func load(uid: String) throws -> CheckoutResumeRecord? { records[uid] }
    func save(_ record: CheckoutResumeRecord) throws {
        let before = beforeSave; beforeSave = nil; before?()
        if failNextSave { failNextSave = false; throw CheckoutResumeFailure.storage }
        records[record.ownerUID] = try CheckoutResumeCodec.decode(CheckoutResumeCodec.encode(record), uid: record.ownerUID)
        writes += 1
        let after = afterSave; afterSave = nil; after?()
    }
    func remove(uid: String) throws { records.removeValue(forKey: uid) }
}

/// Deliberately ignores cancellation: the production caller must fence late replies.
@MainActor private final class MemoryReply<Value> {
    var immediate: Value
    var suspended = false
    private(set) var calls = 0
    private var replies: [Int: CheckedContinuation<Value, Error>] = [:]
    private var waiters: [(Int, CheckedContinuation<Void, Never>)] = []
    init(_ value: Value) { immediate = value }
    func next() async throws -> Value {
        calls += 1
        let index = calls
        if !suspended { return immediate }
        return try await withCheckedThrowingContinuation { reply in
            replies[index] = reply
            let ready = waiters.filter { $0.0 <= calls }
            waiters.removeAll { $0.0 <= calls }
            for (_, waiter) in ready { waiter.resume() }
        }
    }
    func waitForCalls(_ count: Int) async {
        if calls >= count { return }
        await withCheckedContinuation { waiters.append((count, $0)) }
    }
    func resolve(_ call: Int, _ value: Value) {
        guard let reply = replies.removeValue(forKey: call) else { fatalError("No suspended reply \(call)") }
        reply.resume(returning: value)
    }
}

@MainActor private final class MemoryVerification: CheckoutResumeVerifying {
    let reply = MemoryReply<CheckoutResumePaymentState>(.unresolved)
    func verify(uid: String, orderID: String, sessionID: String?) async throws -> CheckoutResumePaymentState {
        try await reply.next()
    }
}
@MainActor private final class MemoryRecovery: CheckoutRequestRecovering {
    let recoverReply = MemoryReply<CheckoutRequestOutcome>(.notFound)
    let closeReply = MemoryReply<CheckoutRequestOutcome>(.closedWithoutOrder)
    func recover(uid: String, requestID: String) async throws -> CheckoutRequestOutcome { try await recoverReply.next() }
    func closeWithoutOrder(uid: String, requestID: String) async throws -> CheckoutRequestOutcome { try await closeReply.next() }
}

@MainActor private final class Harness {
    let records = MemoryRecords()
    let verification = MemoryVerification()
    let recovery = MemoryRecovery()
    let store: CheckoutResumeStore
    let line: CartItem
    let session = HostedCheckoutSession(orderID: "order-memory", checkoutURL: URL(string: "https://checkout.stripe.com/memory")!, sessionID: "session-memory")
    init() {
        store = CheckoutResumeStore(persistence: records, verification: verification, requestRecovery: recovery)
        let item = MerchandiseItem(id: "piece-memory", name: "Memory piece", price: 40, description: "", imageURLs: [], available: true)
        line = CartItem(item: item, size: "M", color: "Black", quantity: 1, shopifyVariantId: nil, sku: "memory-sku", unitPrice: 40)
        _ = store.activate(uid: "A")
    }
    func pending(attached: Bool = false) throws {
        try store.reserve([line]); store.markStartReturned()
        if attached { precondition(store.attach(session)) }
    }
}

@MainActor private struct Surface: Equatable {
    let uid: String?
    let pending, canRestore, checking, starting, storageBlocked: Bool
    let message, url: String?
    init(_ store: CheckoutResumeStore) {
        uid = store.uid; pending = store.pending; canRestore = store.canRestore
        checking = store.checking; starting = store.starting; storageBlocked = store.storageBlocked
        message = store.message; url = store.resumeURL?.absoluteString
    }
}

@main private struct CheckoutReentrantPersistenceChecks {
    @MainActor private static var assertions = 0
    @MainActor private static var failures = 0
    @MainActor private static func check(_ value: @autoclosure () -> Bool, _ label: String) {
        assertions += 1
        if !value() { failures += 1; print("FAIL \(label)") }
    }
    @MainActor private static func accountFailure(_ body: () throws -> Void, _ label: String) {
        do { try body(); check(false, "\(label)/missing-account-error") }
        catch CheckoutResumeFailure.account { check(true, "\(label)/account-error") }
        catch { check(false, "\(label)/wrong-error: \(error)") }
    }

    @MainActor static func main() async throws {
        try persistencePublication()
        try await reentrantWrites()
        try await reentrantFailures()
        try await failedCommitsAndRetry()
        try await discardAuthorityAndRetry()
        try await outcomeAuthority()
        try await canceledReplies()
        try await staleReplies()
        assertions += try CheckoutRecoveryBoundaryChecks.run()
        print("Actual CheckoutResumeStore/RecordStore memory checks: \(assertions) assertions, \(failures) failures. No Keychain, provider, Firebase SDK, accounts or payments.")
        if failures > 0 { throw CheckoutResumeFailure.unverified }
    }

    @MainActor private static func persistencePublication() throws {
        let h = Harness()
        h.records.beforeSave = { check(!h.store.pending && !h.store.starting, "reserve/before-save-not-published") }
        h.records.afterSave = { check(!h.store.pending && !h.store.starting, "reserve/after-adapter-before-publication") }
        let request = try h.store.reserve([h.line])
        check(h.store.pending && h.store.starting, "reserve/published-after-save")
        check(h.records.records["A"]?.checkoutRequestID == request, "reserve/request-persisted")
        h.records.beforeSave = { check(h.store.resumeURL == nil, "attach/before-save-no-resume") }
        h.records.afterSave = { check(h.store.resumeURL == nil, "attach/after-adapter-before-publication") }
        check(h.store.attach(h.session), "attach/accepted")
        check(h.store.resumeURL == h.session.checkoutURL && !h.store.starting, "attach/published-after-save")

        let f = Harness()
        f.store.saveCart([f.line])
        f.records.failNextSave = true
        do { try f.store.reserve([f.line]); check(false, "reserve/failure-no-receipt") } catch { check(true, "reserve/failure") }
        check(!f.store.pending && !f.store.starting, "reserve/failure-no-publish")
        check(f.records.records["A"]?.cart.count == 1 && f.records.records["A"]?.pending == nil, "reserve/failure-retains-prior-record")

        // A second synchronous writer must not enter an already active save, even on the same account.
        let persistence = MemoryRecords()
        let boundary = CheckoutResumeRecordStore(persistence: persistence)
        _ = boundary.begin(uid: "A")
        let first = CheckoutResumeRecord(ownerUID: "A", cart: [f.line])
        let nested = CheckoutResumeRecord(ownerUID: "A", cart: [])
        persistence.beforeSave = { accountFailure({ try boundary.save(nested) }, "nested-write") }
        try boundary.save(first)
        check(persistence.writes == 1 && boundary.record?.cart.count == 1, "nested-write/outer-only")
    }

    @MainActor private static func reentrantWrites() async throws {
        for operation in ["reserve", "attach", "saveCart", "addition", "paid", "restore", "discard"] {
            for afterWrite in [false, true] {
                for returnToA in [false, true] {
                    let h = Harness()
                    if ["attach", "paid", "restore", "discard"].contains(operation) { try h.pending(attached: operation == "paid") }
                    if ["restore", "discard"].contains(operation) { await h.store.closeUnknownRequest() }
                    if operation == "paid" { h.verification.reply.immediate = .paid }
                    var activated: Surface?
                    let hook = {
                        _ = h.store.activate(uid: "B")
                        if returnToA { _ = h.store.activate(uid: "A") }
                        activated = Surface(h.store)
                    }
                    if afterWrite { h.records.afterSave = hook } else { h.records.beforeSave = hook }
                    let label = "\(operation)/\(afterWrite ? "after" : "before")/\(returnToA ? "ABA" : "AB")"
                    switch operation {
                    case "reserve": accountFailure({ _ = try h.store.reserve([h.line]) }, label)
                    case "attach": check(!h.store.attach(h.session), "\(label)/no-attach-receipt")
                    case "saveCart": h.store.saveCart([h.line])
                    case "addition": accountFailure({ try h.store.commitCartAddition([h.line], expectedUID: "A") }, label)
                    case "paid": await h.store.refresh()
                    case "restore": accountFailure({ _ = try h.store.restored(alongside: []) }, label)
                    case "discard": accountFailure({ try h.store.discardRestorableSelection() }, label)
                    default: fatalError("Unknown operation")
                    }
                    check(activated != nil && Surface(h.store) == activated, "\(label)/new-generation-unchanged")
                    check(h.records.records["B"] == nil, "\(label)/no-foreign-write")
                }
            }
        }
    }

    @MainActor private static func failedCommitsAndRetry() async throws {
        let paid = Harness(); try paid.pending(attached: true)
        paid.verification.reply.immediate = .paid
        paid.records.failNextSave = true
        await paid.store.refresh()
        check(paid.store.pending && paid.store.storageBlocked && !paid.store.canRestore, "paid/save-fail-protects-intent")
        check(paid.records.records["A"]?.pending?.count == 1, "paid/save-fail-preserves-disk-pending")
        await paid.store.refresh()
        check(!paid.store.pending && !paid.store.storageBlocked, "paid/retry-clears-after-save")
        let writes = paid.records.writes, calls = paid.verification.reply.calls
        await paid.store.refresh()
        check(paid.records.writes == writes && paid.verification.reply.calls == calls, "paid/retry-idempotent")

        let restored = Harness(); try restored.pending()
        await restored.store.closeUnknownRequest()
        let original = [restored.line]
        let before = Surface(restored.store)
        restored.records.failNextSave = true
        do { _ = try restored.store.restored(alongside: original); check(false, "restore/failure-no-result") } catch { check(true, "restore/save-failure") }
        check(Surface(restored.store) == before && restored.records.records["A"]?.pending != nil, "restore/failure-preserves-pending")
        check(original.count == 1 && original[0].quantity == 1, "restore/input-unmodified")
        let merged = try restored.store.restored(alongside: original)
        check(merged.count == 1 && merged[0].quantity == 2, "restore/retry-merges-once")
        check(restored.records.records["A"]?.cart.first?.quantity == 2 && !restored.store.pending, "restore/retry-persists-before-result")
        do { _ = try restored.store.restored(alongside: merged); check(false, "restore/second-retry-rejected") } catch { check(true, "restore/second-retry-rejected") }

        let attached = Harness(); try attached.pending()
        attached.records.failNextSave = true
        check(!attached.store.attach(attached.session), "attach/failure-no-receipt")
        check(attached.store.pending && attached.store.resumeURL == nil && attached.records.records["A"]?.orderID == nil, "attach/failure-no-false-resume")

        let cart = Harness(); cart.store.saveCart([cart.line])
        cart.records.failNextSave = true; cart.store.saveCart([])
        let retained = cart.store.activate(uid: "A")
        check(retained.count == 1 && retained[0].quantity == 1, "saveCart/failure-retains-prior-record")

        let addition = Harness(); addition.store.saveCart([addition.line])
        addition.records.failNextSave = true
        do { try addition.store.commitCartAddition([], expectedUID: "A"); check(false, "addition/failure-no-receipt") }
        catch { check(true, "addition/save-failure") }
        check(!addition.store.pending && addition.records.records["A"]?.cart.count == 1, "addition/failure-preserves-cart")
    }

    @MainActor private static func reentrantFailures() async throws {
        for operation in ["reserve", "attach", "saveCart", "addition", "paid", "restore", "discard"] {
            for returnToA in [false, true] {
                let h = Harness()
                if ["attach", "paid", "restore", "discard"].contains(operation) { try h.pending(attached: operation == "paid") }
                if ["restore", "discard"].contains(operation) { await h.store.closeUnknownRequest() }
                if operation == "paid" { h.verification.reply.immediate = .paid }
                var activated: Surface?
                let writes = h.records.writes
                h.records.beforeSave = {
                    _ = h.store.activate(uid: "B")
                    if returnToA { _ = h.store.activate(uid: "A") }
                    activated = Surface(h.store)
                }
                h.records.failNextSave = true
                let label = "failed-\(operation)/\(returnToA ? "ABA" : "AB")"
                switch operation {
                case "reserve":
                    do { _ = try h.store.reserve([h.line]); check(false, "\(label)/no-receipt") }
                    catch { check(true, "\(label)/no-receipt") }
                case "addition":
                    do { try h.store.commitCartAddition([h.line], expectedUID: "A"); check(false, "\(label)/no-receipt") }
                    catch { check(true, "\(label)/no-receipt") }
                case "attach": check(!h.store.attach(h.session), "\(label)/no-receipt")
                case "saveCart": h.store.saveCart([h.line])
                case "paid": await h.store.refresh()
                case "restore":
                    do { _ = try h.store.restored(alongside: []); check(false, "\(label)/no-receipt") }
                    catch { check(true, "\(label)/no-receipt") }
                case "discard":
                    do { try h.store.discardRestorableSelection(); check(false, "\(label)/no-receipt") }
                    catch { check(true, "\(label)/no-receipt") }
                default: fatalError("Unknown operation")
                }
                check(activated != nil && Surface(h.store) == activated, "\(label)/new-generation-not-blocked")
                check(h.records.writes == writes && h.records.records["B"] == nil, "\(label)/no-partial-memory-write")
            }
        }
    }

    @MainActor private static func discardAuthorityAndRetry() async throws {
        let h = Harness(); try h.pending(attached: true)
        let unresolvedWrites = h.records.writes
        do { try h.store.discardRestorableSelection(); check(false, "discard/unresolved-rejected") }
        catch { check(true, "discard/unresolved-rejected") }
        check(h.store.pending && h.records.writes == unresolvedWrites, "discard/unresolved-no-write")
        h.verification.reply.immediate = .terminalUnpaid
        await h.store.refresh()
        h.store.saveCart([h.line])
        let before = Surface(h.store)
        h.records.failNextSave = true
        do { try h.store.discardRestorableSelection(); check(false, "discard/save-failure-no-receipt") }
        catch { check(true, "discard/save-failure") }
        check(Surface(h.store) == before && h.records.records["A"]?.pending != nil, "discard/failure-retains-pending-and-surface")
        try h.store.discardRestorableSelection()
        check(!h.store.pending && !h.store.canRestore && h.records.records["A"]?.pending == nil, "discard/retry-clears-intent-after-save")
        check(h.records.records["A"]?.cart.count == 1, "discard/does-not-delete-current-cart")
        check(h.store.message?.contains("nicht storniert") == true, "discard/no-cancellation-claim")
        let writes = h.records.writes
        do { try h.store.discardRestorableSelection(); check(false, "discard/repeated-rejected") }
        catch { check(true, "discard/repeated-rejected") }
        check(h.records.writes == writes, "discard/no-double-write")

        let context = Harness()
        let first = context.store.actionContext
        _ = context.store.activate(uid: "B"); _ = context.store.activate(uid: "A")
        check(context.store.actionContext != first, "action-context/ABA-invalidates-modal")
        let idle = context.store.actionContext
        try context.pending()
        check(context.store.actionContext != idle, "action-context/reservation-invalidates-modal")
        let pending = context.store.actionContext
        check(context.store.attach(context.session) && context.store.actionContext != pending, "action-context/attachment-invalidates-modal")
    }

    @MainActor private static func outcomeAuthority() async throws {
        for outcome in [CheckoutRequestOutcome.notFound, .closedWithoutOrder, .orderExists] {
            let h = Harness(); try h.pending()
            h.recovery.recoverReply.immediate = outcome
            await h.store.refresh()
            check(h.store.pending && h.records.records["A"]?.pending != nil, "recovery/nonpayment-never-clears")
            check(h.verification.reply.calls == 0, "recovery/no-order-no-payment-verification")
            check(h.store.message?.contains("Zahlung wurde serverseitig bestätigt") != true, "recovery/nonpayment-no-paid-receipt")
        }
        let unresolved = Harness(); try unresolved.pending(attached: true)
        await unresolved.store.refresh()
        check(unresolved.store.pending && !unresolved.store.canRestore, "verification/unresolved-keeps-intent")
        let close = Harness(); try close.pending()
        close.recovery.closeReply.immediate = .orderExists
        await close.store.closeUnknownRequest()
        check(close.store.pending && !close.store.canRestore, "closure/order-exists-not-cancellation")
        check(close.records.records["A"]?.pending != nil, "closure/order-exists-keeps-record")
    }

    @MainActor private static func canceledReplies() async throws {
        for kind in ["paid", "recovery-closed", "recovery-session", "close"] {
            let h = Harness(); try h.pending(attached: kind == "paid")
            let writes = h.records.writes
            let task: Task<Void, Never>
            if kind == "paid" {
                h.verification.reply.suspended = true
                task = Task { await h.store.refresh() }
                await h.verification.reply.waitForCalls(1)
                task.cancel(); h.verification.reply.resolve(1, .paid)
            } else if kind == "close" {
                h.recovery.closeReply.suspended = true
                task = Task { await h.store.closeUnknownRequest() }
                await h.recovery.closeReply.waitForCalls(1)
                task.cancel(); h.recovery.closeReply.resolve(1, .closedWithoutOrder)
            } else {
                h.recovery.recoverReply.suspended = true
                task = Task { await h.store.refresh() }
                await h.recovery.recoverReply.waitForCalls(1)
                task.cancel(); h.recovery.recoverReply.resolve(1, kind == "recovery-session" ? .session(h.session) : .closedWithoutOrder)
            }
            await task.value
            check(h.store.pending && !h.store.canRestore && !h.store.checking, "cancel/\(kind)/no-new-outcome")
            check(h.records.writes == writes && h.records.records["A"]?.pending != nil, "cancel/\(kind)/no-local-commit")
            check(h.store.message?.contains("Zahlung wurde serverseitig bestätigt") != true, "cancel/\(kind)/no-paid-receipt")
        }
    }

    @MainActor private static func staleReplies() async throws {
        for kind in ["paid", "recovery", "close"] {
            let h = Harness(); try h.pending(attached: kind == "paid")
            let old: Task<Void, Never>
            if kind == "paid" {
                h.verification.reply.suspended = true
                old = Task { await h.store.refresh() }
                await h.verification.reply.waitForCalls(1)
            } else if kind == "close" {
                h.recovery.closeReply.suspended = true
                old = Task { await h.store.closeUnknownRequest() }
                await h.recovery.closeReply.waitForCalls(1)
            } else {
                h.recovery.recoverReply.suspended = true
                old = Task { await h.store.refresh() }
                await h.recovery.recoverReply.waitForCalls(1)
            }
            _ = h.store.activate(uid: "B"); _ = h.store.activate(uid: "A")
            let fresh: Task<Void, Never>
            if kind == "paid" {
                fresh = Task { await h.store.refresh() }; await h.verification.reply.waitForCalls(2)
            } else if kind == "close" {
                fresh = Task { await h.store.closeUnknownRequest() }; await h.recovery.closeReply.waitForCalls(2)
            } else {
                fresh = Task { await h.store.refresh() }; await h.recovery.recoverReply.waitForCalls(2)
            }
            let before = Surface(h.store), writes = h.records.writes
            if kind == "paid" { h.verification.reply.resolve(1, .paid) }
            else if kind == "close" { h.recovery.closeReply.resolve(1, .closedWithoutOrder) }
            else { h.recovery.recoverReply.resolve(1, .closedWithoutOrder) }
            await old.value
            check(Surface(h.store) == before && h.store.checking, "ABA/\(kind)/old-reply-cannot-release-fresh-request")
            check(h.records.writes == writes && h.records.records["A"]?.pending != nil, "ABA/\(kind)/old-reply-no-write")
            if kind == "paid" { h.verification.reply.resolve(2, .unresolved) }
            else if kind == "close" { h.recovery.closeReply.resolve(2, .orderExists) }
            else { h.recovery.recoverReply.resolve(2, .notFound) }
            await fresh.value
            check(h.store.pending && !h.store.checking && !h.store.canRestore, "ABA/\(kind)/fresh-outcome-owned")
        }
    }
}
