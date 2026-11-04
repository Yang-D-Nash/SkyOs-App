import Foundation

@main struct RecoverySelectionChecks {
    static func main() throws {
        func intent(_ rows: [[String: Any]]) throws -> DirectOrderIntent {
            .init(owner: "A", requestID: UUID(), payload: try JSONSerialization.data(withJSONObject: ["items": rows]))
        }
        let row: [String: Any] = ["productId": "p", "catalogVariantId": "v", "name": "Original piece", "size": "M", "color": "Black", "quantity": 2]
        let saved = try intent([row])
        let product = MerchandiseItem(id: "p", name: "Current metadata", price: 40, description: "", imageURLs: [], available: true)
        func line(size: String = "M", color: String = "Black", quantity: Int = 2, variant: String = "v") -> CartItem {
            CartItem(item: product, size: size, color: color, quantity: quantity, shopifyVariantId: nil, sku: nil, unitPrice: 40, catalogVariantId: variant)
        }
        var count = 0
        func check(_ value: Bool) { precondition(value); count += 1 }
        check(try DirectOrderRecoverySelection.matches(saved, cart: []))
        check(try DirectOrderRecoverySelection.matches(saved, cart: [line()]))
        check(try DirectOrderRecoverySelection.summary(saved) == "2 × Original piece")
        for cart in [[line(size: "L")], [line(color: "Blue")], [line(quantity: 1)], [line(variant: "other")], [line(), line()]] {
            check(try !DirectOrderRecoverySelection.matches(saved, cart: cart))
        }
        for quantity: Any in [0, 11, true, 1.5, "2"] {
            var invalid = row; invalid["quantity"] = quantity
            do { _ = try DirectOrderRecoverySelection.matches(intent([invalid]), cart: []); fatalError("Invalid saved intent accepted") }
            catch DirectOrderJournalFailure.conflictingIntent { count += 1 }
        }
        for epoch in ["B-2", "A-3"] {
            check(!DirectOrderResumeAdmission.allows(expectedRequest: "request", currentRequest: "request", expectedEpoch: "A-1",
                currentEpoch: epoch, owner: "A", currentOwner: "A", busy: false, blocked: false))
        }
        check(DirectOrderResumeAdmission.allows(expectedRequest: "request", currentRequest: "request", expectedEpoch: "A-3",
            currentEpoch: "A-3", owner: "A", currentOwner: "A", busy: false, blocked: false))
        for busy in [true, false] {
            check(!DirectOrderResumeAdmission.allows(expectedRequest: "request", currentRequest: "other", expectedEpoch: "A-3",
                currentEpoch: "A-3", owner: "A", currentOwner: "A", busy: busy, blocked: false))
        }
        check(!DirectOrderResumeAdmission.allows(expectedRequest: "request", currentRequest: "request", expectedEpoch: "A-3",
            currentEpoch: "A-3", owner: "A", currentOwner: "B", busy: false, blocked: false))
        check(!DirectOrderResumeAdmission.allows(expectedRequest: "request", currentRequest: "request", expectedEpoch: "A-3",
            currentEpoch: "A-3", owner: "A", currentOwner: "A", busy: false, blocked: true))
        check(!DirectOrderResumeAdmission.allows(expectedRequest: "request", currentRequest: "request", expectedEpoch: "A-3",
            currentEpoch: "A-3", owner: "A", currentOwner: "A", busy: true, blocked: false))
        check(!DirectOrderResumeAdmission.allows(expectedRequest: "", currentRequest: "", expectedEpoch: "A-3",
            currentEpoch: "A-3", owner: "A", currentOwner: "A", busy: false, blocked: false))
        check(!DirectOrderResumeAdmission.allows(expectedRequest: "request", currentRequest: nil, expectedEpoch: "A-3",
            currentEpoch: "A-3", owner: "A", currentOwner: "A", busy: false, blocked: false))
        check(!DirectOrderResumeAdmission.allows(expectedRequest: "request", currentRequest: "request", expectedEpoch: "",
            currentEpoch: "", owner: "A", currentOwner: "A", busy: false, blocked: false))
        print("PASS: \(count) actual saved-selection/admission checks; no SDK, account, network or native UI execution.")
    }
}
