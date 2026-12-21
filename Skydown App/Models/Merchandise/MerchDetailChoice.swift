import Foundation

/// A selection to restore after visiting the cart. Never stores a price or a purchase result.
struct MerchDetailChoice {
    let productID: String
    let session: UUID
    let size: String
    let color: String
    let quantity: Int
}
