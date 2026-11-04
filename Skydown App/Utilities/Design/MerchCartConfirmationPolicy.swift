/// Local feedback sequence only, not an addition ID or proof of checkout/payment.
/// A restored Added presentation is static; observing a non-Added state arms a later local success.
struct MerchCartConfirmationPolicy: Equatable {
    private var presented = false
    private var armed = false

    mutating func appear(isAdded: Bool) {
        presented = true
        armed = !isAdded
    }

    mutating func observe(isAdded: Bool) {
        guard presented else { armed = false; return }
        if !isAdded { armed = true }
    }

    mutating func disappear() {
        presented = false
        armed = false
    }

    func allowsAnimation(isAdded: Bool) -> Bool {
        presented && armed && isAdded
    }
}
