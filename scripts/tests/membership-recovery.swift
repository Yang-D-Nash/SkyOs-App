import Foundation
enum AppLocalized { static func text(_ key: String, fallback: String) -> String { fallback } }
enum FakeFailure: Error { case connection }
@MainActor final class ReplyGate {
    var continuation: CheckedContinuation<Void, Never>?
    func wait() async { await withCheckedContinuation { continuation = $0 } }
    func finish() { continuation?.resume(); continuation = nil }
}
@MainActor final class RecoveryMemory: MembershipRecoveryServing {
    var admission: MembershipRecoveryAdmission?
    var receipts: [MembershipRecoveryReceipt] = []
    var result = MembershipRecoveryConfirmation(status: "active", provider: "app_store", plan: "creator")
    var reads = 0, queries = 0, syncs = 0, refreshes = 0
    var inspectFails = false, queryFails = false, refreshFails = false
    var queryGate: ReplyGate?, syncGate: ReplyGate?
    func inspect(accountID: String) async throws -> MembershipRecoveryAdmission? { reads += 1; if inspectFails { throw FakeFailure.connection }; return admission }
    func owned() async throws -> [MembershipRecoveryReceipt] { queries += 1; let rows = receipts; await queryGate?.wait(); if queryFails { throw FakeFailure.connection }; return rows }
    func sync(_ receipts: [MembershipRecoveryReceipt], accountID: String) async throws -> MembershipRecoveryConfirmation { syncs += 1; await syncGate?.wait(); return result }
    func refresh(context: MembershipRecoveryContext) async throws { refreshes += 1; if refreshFails { throw FakeFailure.connection } }
}
@main struct MembershipRecoveryChecks {
    @MainActor static func main() async throws {
        var assertions = 0
        func check(_ value: Bool, _ message: String) { precondition(value, message); assertions += 1 }
        let receipt = MembershipRecoveryReceipt(productID: "creator.year", proof: "memory-proof", binding: "binding:A", pending: false)
        let pending = MembershipRecoveryReceipt(productID: receipt.productID, proof: receipt.proof, binding: receipt.binding, pending: true)
        let reserved = MembershipRecoveryAdmission(status: "reserved", provider: "app_store", productID: receipt.productID)
        func store(_ io: RecoveryMemory, current: @escaping () -> MembershipRecoveryContext? = { .init(accountID: "A", revision: "1") }, now: @escaping () -> TimeInterval = { 0 }) -> MembershipRecoveryStore {
            .init(service: io, current: current, binding: { "binding:\($0)" }, configured: { ["creator.year"] }, provider: "app_store", now: now)
        }
        let io = RecoveryMemory(); io.admission = reserved; io.receipts = [pending]; let s = store(io)
        await s.resume(); check(s.state.phase == .pending && io.syncs == 0 && io.refreshes == 0, "pending cannot acknowledge/grant")
        check(s.beginPurchase() == nil, "pending blocks second launch")
        io.receipts = [receipt]; await s.resume(.event)
        check(s.state.phase == .confirmed && io.syncs == 1 && io.refreshes == 1, "pending completion verified")
        check(s.beginPurchase() == nil, "existing confirmed purchase is managed, not purchased again")
        let lost = RecoveryMemory(); lost.admission = reserved
        for _ in 0..<2 { let reopened = store(lost); await reopened.resume(); check(reopened.state.phase == .unresolved && reopened.beginPurchase() == nil, "restart retains server journal") }
        check(lost.syncs == 0, "empty unknown journal not uploaded as inactive")
        for rows in [[MembershipRecoveryReceipt(productID: receipt.productID, proof: receipt.proof, binding: nil, pending: false)],
            [MembershipRecoveryReceipt(productID: receipt.productID, proof: receipt.proof, binding: "binding:B", pending: false)],
            [MembershipRecoveryReceipt(productID: "unknown", proof: receipt.proof, binding: receipt.binding, pending: false)], [receipt, pending]] {
            let f = RecoveryMemory(); f.receipts = rows; let recovery = store(f); await recovery.resume()
            check(recovery.state.phase == .review && f.syncs == 0, "unknown/foreign/conflicting receipt is review only")
        }
        let cache = RecoveryMemory(); cache.receipts = [receipt, receipt]; var time = 0.0; let cached = store(cache, now: { time })
        await cached.resume(); await cached.resume(.event); check(cache.syncs == 1, "duplicate callbacks share short verified cache")
        time = 31; await cached.resume(); check(cache.syncs == 2, "cache not permanent: renewal status rechecked")
        await cached.resume(.manual); check(cache.syncs == 3, "manual check bypasses verified cache")
        let empty = RecoveryMemory(); let e = store(empty); await e.resume(); check(e.state.phase == .none, "fresh account has no admission")
        empty.inspectFails = true; await e.resume(.manual); check(e.state.phase == .retry && e.beginPurchase() == nil, "failed inspection is not none")
        empty.receipts = [receipt]; await e.resume(.manual); check(empty.syncs == 0, "failed inspection cannot trigger entitlement mutation")
        empty.receipts = []
        empty.inspectFails = false; empty.admission = .init(status: "reserved", provider: "play_store", productID: "x"); await e.resume(.manual)
        check(e.state.phase == .review, "other provider cannot be resumed as Apple")
        for result in [MembershipRecoveryConfirmation(status: "pending", provider: "app_store", plan: "creator"),
            .init(status: "active", provider: "stripe", plan: "creator"), .init(status: "active", provider: "app_store", plan: "unknown"), .init(status: "", provider: "app_store", plan: "creator")] {
            let unknown = RecoveryMemory(); unknown.receipts = [receipt]; unknown.result = result; let u = store(unknown); await u.resume()
            check(u.state.phase != .confirmed && unknown.refreshes == 0, "unknown server result cannot activate")
        }
        let changing = RecoveryMemory(); changing.receipts = [receipt]; let oldReply = ReplyGate(); changing.syncGate = oldReply
        var context: MembershipRecoveryContext? = .init(accountID: "A", revision: "1"); let scoped = store(changing, current: { context })
        let old = Task { await scoped.resume() }
        for _ in 0..<1000 { if oldReply.continuation != nil { break }; await Task.yield() }
        context = .init(accountID: "B", revision: "2"); scoped.invalidate(); context = .init(accountID: "A", revision: "3")
        changing.receipts = []; let newReply = ReplyGate(); changing.queryGate = newReply
        let next = Task { await scoped.resume() }
        for _ in 0..<1000 { if newReply.continuation != nil { break }; await Task.yield() }
        oldReply.finish(); await old.value
        check(changing.refreshes == 0 && scoped.state.phase == .checking, "old A reply/cleanup cannot touch new A session")
        newReply.finish(); await next.value; check(scoped.state.phase == .none, "new session survives old cleanup")
        let interrupted = RecoveryMemory(); interrupted.admission = reserved; let pause = ReplyGate(); interrupted.queryGate = pause; let recoverable = store(interrupted)
        let cancelled = Task { await recoverable.resume() }; for _ in 0..<1000 { if pause.continuation != nil { break }; await Task.yield() }
        cancelled.cancel(); pause.finish(); await cancelled.value; check(recoverable.state.phase == .retry, "cancelled view cannot strand checking")
        interrupted.queryGate = nil; interrupted.receipts = [receipt]; interrupted.refreshFails = true; await recoverable.resume(.manual)
        check(recoverable.state.phase == .retry, "failed profile refresh is retryable")
        interrupted.refreshFails = false; await recoverable.resume(.manual); check(recoverable.state.phase == .confirmed, "failed recovery can be retried")
        let leaseIO = RecoveryMemory(); let leaseStore = store(leaseIO); await leaseStore.resume(); let lease = leaseStore.beginPurchase()!
        await leaseStore.resume(); check(leaseIO.queries == 1 && leaseStore.beginPurchase() == nil, "foreground checks cannot overlap store launch")
        leaseStore.endPurchase(lease); await leaseStore.resume(); check(leaseIO.queries == 2, "purchase outcome releases local recovery lease only")
        let direct = RecoveryMemory(); let directStore = store(direct); await directStore.resume(); let directLease = directStore.beginPurchase()!
        directStore.recordVerified(directLease, proofs: [receipt.proof], result: .init(status: "pending", provider: "app_store", plan: "creator"))
        check(directStore.state.phase == .checking, "pending is not cached as a verified purchase")
        directStore.recordVerified(directLease, proofs: [receipt.proof], result: .init(status: "active", provider: "app_store", plan: "creator"))
        directStore.endPurchase(directLease); direct.receipts = [receipt]; await directStore.resume(.event)
        check(directStore.state.phase == .confirmed && direct.syncs == 0, "direct verified receipt avoids immediate duplicate sync")
        directStore.invalidate(); directStore.recordVerified(directLease, proofs: [receipt.proof], result: .init(status: "active", provider: "app_store", plan: "creator"))
        check(directStore.state.phase == .idle, "stale direct purchase cannot seed a new session")
        let restoreIO = RecoveryMemory(); let restoreStore = store(restoreIO); let restoreLease = restoreStore.beginRestore()!
        await restoreStore.resume(.event); check(restoreIO.queries == 0 && restoreStore.beginRestore() == nil, "system restore holds recovery lease")
        restoreStore.endPurchase(restoreLease); await restoreStore.resume(.manual)
        check(restoreStore.state.phase == .none && restoreIO.queries == 1, "restore reads once after system sync")
        let late = RecoveryMemory(); late.admission = reserved; late.receipts = [pending]; let query = ReplyGate(); late.queryGate = query; let draining = store(late)
        let read = Task { await draining.resume() }; for _ in 0..<1000 { if query.continuation != nil { break }; await Task.yield() }
        await draining.resume(.event); await draining.resume(.event); check(late.queries == 1, "no parallel duplicate query")
        late.receipts = [receipt]; late.queryGate = nil; query.finish(); await read.value
        for _ in 0..<1000 { if draining.state.phase == .confirmed { break }; await Task.yield() }
        check(draining.state.phase == .confirmed && late.syncs == 1 && late.queries == 2, "event during old pending query is not lost")
        for phase in [MembershipRecoveryPhase.idle, .checking, .none, .pending, .unresolved, .confirmed, .review, .retry] {
            let state = MembershipRecoveryState(phase: phase)
            check(!state.title.isEmpty && !state.message.isEmpty && state.blocksPurchase == (phase != .none), "all phases communicate and gate honestly")
        }
        print("Membership recovery: \(assertions) assertions passed; injected reads/receipts, restart, pending completion, replay, cancellation and A-B-A; no SDK/network.")
    }
}
