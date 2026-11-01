import Foundation

@MainActor private final class MemoryPersistence: CheckoutResumePersisting {
    var records: [String: CheckoutResumeRecord] = [:]
    var failSave = false
    func load(uid: String) throws -> CheckoutResumeRecord? { records[uid] }
    func save(_ record: CheckoutResumeRecord) throws {
        if failSave { throw CheckoutResumeFailure.storage }
        records[record.ownerUID] = try CheckoutResumeCodec.decode(CheckoutResumeCodec.encode(record), uid: record.ownerUID)
    }
    func remove(uid: String) throws { records.removeValue(forKey: uid) }
}
@MainActor private final class MemoryVerification: CheckoutResumeVerifying {
    var state: CheckoutResumePaymentState = .unresolved
    var delayed = false
    var replies: [CheckedContinuation<CheckoutResumePaymentState, Error>] = []
    func verify(uid: String, orderID: String, sessionID: String?) async throws -> CheckoutResumePaymentState {
        if delayed { return try await withCheckedThrowingContinuation { replies.append($0) } }
        return state
    }
}
@MainActor private final class MemoryRecovery: CheckoutRequestRecovering {
    var outcome: CheckoutRequestOutcome = .notFound
    func recover(uid: String, requestID: String) async throws -> CheckoutRequestOutcome { outcome }
    func closeWithoutOrder(uid: String, requestID: String) async throws -> CheckoutRequestOutcome { outcome }
}
@main struct CheckoutResumeStoreChecks {
    @MainActor static func main() async throws {
        let persistence = MemoryPersistence()
        let verification = MemoryVerification()
        let recovery = MemoryRecovery()
        let store = CheckoutResumeStore(persistence: persistence, verification: verification, requestRecovery: recovery)
        let product = MerchandiseItem(id: "piece", name: "Test piece", price: 40, description: "", imageURLs: [], available: true, unitCost: 77)
        var linkRecord = CheckoutResumeRecord(ownerUID: "link-owner", cart: [])
        for hostile in ["http://checkout.stripe.com/pay", "https://checkout.stripe.com.evil.invalid/pay",
            "https://user:secret@checkout.stripe.com/pay", "https://checkout.stripe.com:444/pay",
            "javascript:alert(1)", "https://example.invalid/pay"] {
            linkRecord.checkoutURL = hostile
            precondition(linkRecord.validatedCheckoutURL == nil, "Reject untrusted hosted checkout origin")
        }
        linkRecord.checkoutURL = "https://checkout.stripe.com:443/pay/example"
        precondition(linkRecord.validatedCheckoutURL != nil, "Retain valid hosted checkout resume origin")
        let line = CartItem(item: product, size: "M", color: "Black", quantity: 1,
            shopifyVariantId: nil, sku: "test-sku", unitPrice: 40)
        _ = store.activate(uid: "A")
        let request = try store.reserve([line])
        precondition(UUID(uuidString: request) != nil && store.pending && store.starting)
        precondition(persistence.records["A"]?.checkoutRequestID == request)
        store.markStartReturned()
        await store.refresh()
        precondition(store.pending && !store.canRestore && !store.checking)
        do { _ = try store.reserve([line]); preconditionFailure("Unresolved checkout allowed a second request") }
        catch is CheckoutResumeFailure {}
        recovery.outcome = .closedWithoutOrder
        await store.closeUnknownRequest()
        precondition(store.canRestore)
        let restored = try store.restored(alongside: [])
        precondition(restored.count == 1 && restored[0].size == "M" && !store.pending)

        // Real codec, no OS Keychain: ownership, schema, malformed record and privacy.
        let encoded = try CheckoutResumeCodec.encode(persistence.records["A"]!)
        let decoded = try CheckoutResumeCodec.decode(encoded, uid: "A")
        precondition(decoded.cart.count == 1)
        precondition(!String(decoding: encoded, as: UTF8.self).contains("unitCost"))
        do { _ = try CheckoutResumeCodec.decode(encoded, uid: "B"); preconditionFailure("Foreign record accepted") }
        catch is CheckoutResumeFailure {}
        do { _ = try CheckoutResumeCodec.decode(Data("{}".utf8), uid: "A"); preconditionFailure("Malformed record accepted") }
        catch {}
        do { _ = try CheckoutResumeCodec.decode(Data(repeating: 32, count: CheckoutResumeCodec.maximumBytes + 1), uid: "A"); preconditionFailure("Oversized record accepted") }
        catch is CheckoutResumeFailure {}
        var malformed = try JSONSerialization.jsonObject(with: encoded) as! [String: Any]
        malformed["schema"] = 2
        do { _ = try CheckoutResumeCodec.decode(JSONSerialization.data(withJSONObject: malformed), uid: "A"); preconditionFailure("Unknown schema accepted") }
        catch is CheckoutResumeFailure {}
        malformed["schema"] = 1
        var rows = malformed["cart"] as! [[String: Any]]
        rows[0]["quantity"] = 0
        malformed["cart"] = rows
        do { _ = try CheckoutResumeCodec.decode(JSONSerialization.data(withJSONObject: malformed), uid: "A"); preconditionFailure("Invalid quantity accepted") }
        catch is CheckoutResumeFailure {}

        // Pending A remains protected after A -> B -> A while a verifier is suspended.
        _ = try store.reserve([line])
        store.attach(.init(orderID: "order-a", checkoutURL: URL(string: "https://checkout.stripe.com/test")!, sessionID: "session-a"))
        verification.delayed = true
        let old = Task { await store.refresh() }
        while verification.replies.count < 1 { await Task.yield() }
        _ = store.activate(uid: "B")
        precondition(!store.pending && store.resumeURL == nil)
        _ = store.activate(uid: "A")
        let fresh = Task { await store.refresh() }
        while verification.replies.count < 2 { await Task.yield() }
        verification.replies[0].resume(returning: .paid)
        await old.value
        precondition(store.pending && store.checking && persistence.records["A"]?.pending != nil)
        verification.replies[1].resume(returning: .unresolved)
        await fresh.value
        precondition(store.pending && !store.checking && !store.canRestore)
        verification.delayed = false; verification.state = .paid
        persistence.failSave = true
        await store.refresh()
        precondition(store.pending && !store.canRestore && !store.checking && store.storageBlocked)
        precondition(store.message?.contains("Zahlung wurde serverseitig bestätigt") == true)
        persistence.failSave = false
        await store.refresh()
        precondition(!store.pending && persistence.records["A"]?.pending == nil)
        print("Production checkout store/models/codec: intent, unknown outcome, closure, restore, ownership, malformed data, A-B-A stale reply and save-failure protection passed. No Keychain/provider IO; Firestore ID compile shim only.")
    }
}
