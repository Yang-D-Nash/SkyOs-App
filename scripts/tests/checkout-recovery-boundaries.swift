import Foundation

/// Actual value policy, not an alternative implementation or payment state oracle.
@MainActor enum CheckoutRecoveryBoundaryChecks {
    private static var assertions = 0
    private struct LineSnapshot: Equatable {
        let id: UUID
        let productID, color, sku, variant: String?
        let size, currency: String
        let quantity: Int
        let priceBits: UInt64
        init(_ line: CartItem) {
            id = line.id; productID = line.item.id; color = line.color; sku = line.sku
            variant = line.catalogVariantId; size = line.size; currency = line.item.currency
            quantity = line.quantity; priceBits = line.effectiveUnitPrice.bitPattern
        }
    }
    private static func check(_ condition: @autoclosure () -> Bool, _ label: String) {
        assertions += 1
        precondition(condition(), label)
    }
    private static func line(id: String = "memory-piece", quantity: Int = 1,
                             size: String = "M", color: String? = "Black", price: Double = 40,
                             currency: String = "EUR", sku: String? = "memory-sku", variant: String? = "black-m") -> CartItem {
        let item = MerchandiseItem(id: id, name: "Memory recovery piece", price: price,
            description: "", imageURLs: [], available: true, currency: currency)
        return CartItem(item: item, size: size, color: color, quantity: quantity,
            shopifyVariantId: nil, sku: sku, unitPrice: price, catalogVariantId: variant)
    }
    private static func sameFailure(_ actual: CartCheckoutRecovery.Failure, _ expected: CartCheckoutRecovery.Failure) -> Bool {
        switch (actual, expected) {
        case (.quantityLimit, .quantityLimit), (.changedVariant, .changedVariant),
             (.capacityLimit, .capacityLimit), (.invalidSelection, .invalidSelection): return true
        default: return false
        }
    }
    private static func allowed(_ label: String, pending: [CartItem], current: [CartItem],
                                inspect: ([CartItem]) -> Void) throws {
        let oldPending = pending.map(LineSnapshot.init), oldCurrent = current.map(LineSnapshot.init)
        let result = try CartCheckoutRecovery.restore(pending: pending, alongside: current)
        inspect(result)
        check(pending.map(LineSnapshot.init) == oldPending, "\(label)/pending-input-unchanged")
        check(current.map(LineSnapshot.init) == oldCurrent, "\(label)/current-input-unchanged")
    }
    private static func blocked(_ label: String, _ expected: CartCheckoutRecovery.Failure,
                                pending: [CartItem], current: [CartItem]) {
        let oldPending = pending.map(LineSnapshot.init), oldCurrent = current.map(LineSnapshot.init)
        do {
            _ = try CartCheckoutRecovery.restore(pending: pending, alongside: current)
            check(false, "\(label)/expected-rejection")
        } catch let error as CartCheckoutRecovery.Failure {
            check(sameFailure(error, expected), "\(label)/typed-rejection")
        } catch { check(false, "\(label)/unexpected-error") }
        check(pending.map(LineSnapshot.init) == oldPending, "\(label)/pending-input-unchanged")
        check(current.map(LineSnapshot.init) == oldCurrent, "\(label)/current-input-unchanged")
    }

    static func run() throws -> Int {
        assertions = 0
        try allowed("normalized-merge", pending: [line(size: "m", color: "black", currency: "EUR")],
                    current: [line(size: " M \n", color: " BLACK ", currency: " eur \n")]) { result in
            check(result.count == 1 && result[0].quantity == 2, "normalized-merge/single-exact-selection")
            check(result[0].size == " M \n" && result[0].color == " BLACK ", "normalized-merge/retains-current-display-labels")
        }
        try allowed("blank-color-normalization", pending: [line(color: " \n")], current: [line(color: nil)]) { result in
            check(result.count == 1 && result[0].quantity == 2 && result[0].color == nil, "blank-color-normalization/nil-merge")
        }
        try allowed("quantity-boundary-ten", pending: [line(quantity: 9)], current: [line()]) { result in
            check(result.count == 1 && result[0].quantity == 10, "quantity-boundary-ten/no-clipping")
        }
        for quantity in [0, 11, Int.max] {
            blocked("pending-quantity-\(quantity)", .quantityLimit, pending: [line(quantity: quantity)], current: [])
            blocked("current-matching-quantity-\(quantity)", .quantityLimit, pending: [line()], current: [line(quantity: quantity)])
        }
        blocked("merged-quantity-eleven", .quantityLimit, pending: [line(quantity: 2)], current: [line(quantity: 9)])
        blocked("changed-sku", .changedVariant, pending: [line(sku: "different-sku")], current: [line()])
        blocked("changed-price", .changedVariant, pending: [line(price: 41)], current: [line()])
        blocked("changed-currency", .changedVariant, pending: [line(currency: "USD")], current: [line()])
        try allowed("distinct-variant", pending: [line(variant: "new-variant")], current: [line()]) { result in
            check(result.count == 2 && result[0].quantity == 1 && result[1].quantity == 1, "distinct-variant/never-silent-merge")
        }

        let full = (0..<100).map { line(id: "capacity-\($0)") }
        try allowed("capacity-full-existing-merge", pending: [line(id: "capacity-0")], current: full) { result in
            check(result.count == 100 && result[0].quantity == 2, "capacity-full-existing-merge/allowed")
        }
        blocked("capacity-full-new-line", .capacityLimit, pending: [line(id: "new-capacity")], current: full)
        blocked("current-over-capacity", .capacityLimit, pending: [], current: full + [line(id: "over-capacity")])
        blocked("pending-over-capacity", .capacityLimit, pending: full + [line(id: "over-capacity")], current: [])
        try allowed("capacity-last-slot", pending: [line(id: "last-slot")], current: Array(full.prefix(99))) { result in
            check(result.count == 100 && result.last?.item.id == "last-slot", "capacity-last-slot/no-dropping")
        }
        blocked("capacity-partial-copy-never-published", .capacityLimit,
                pending: [line(id: "first-new"), line(id: "second-new")], current: Array(full.prefix(99)))
        try allowed("empty-noop", pending: [], current: full) { result in
            check(result.map(LineSnapshot.init) == full.map(LineSnapshot.init), "empty-noop/retains-values-and-order")
        }

        try allowed("zero-price", pending: [line(price: 0)], current: []) { result in
            check(result.count == 1 && result[0].effectiveUnitPrice == 0, "zero-price/policy-does-not-invent-payment-authority")
        }
        for price in [-1.0, Double.infinity, -Double.infinity, Double.nan] {
            blocked("invalid-price-\(price)", .invalidSelection, pending: [line(price: price)], current: [])
        }
        blocked("finite-piece-overflow-quantity-ten", .invalidSelection, pending: [line(quantity: 10, price: 1e308)], current: [])
        try allowed("finite-huge-price-single", pending: [line(price: 1e308)], current: []) { result in
            check(result.count == 1 && result[0].quantity == 1 && result[0].effectiveUnitPrice == 1e308, "finite-huge-price-single/not-silently-scaled")
        }
        blocked("finite-huge-price-merge-overflow", .invalidSelection,
                pending: [line(price: 1e308)], current: [line(price: 1e308)])
        print("Actual CartCheckoutRecovery value-policy boundaries: \(assertions) assertions passed; inputs unchanged on success and failure.")
        return assertions
    }
}
