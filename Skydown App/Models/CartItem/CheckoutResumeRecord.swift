import Foundation

struct HostedCheckoutSession {
    let orderID: String
    let checkoutURL: URL
    let sessionID: String?
}

/// Selection only, never authority for prices, inventory, payment or fulfillment.
struct CheckoutResumeRecord: Codable {
    let schema: Int
    let ownerUID: String
    var cart: [CheckoutResumeLine]
    var pending: [CheckoutResumeLine]?
    var orderID: String?
    var sessionID: String?
    var checkoutURL: String?
    var checkoutRequestID: String?
    var requestProtocolVersion: Int?

    /// Only the expected hosted payment origin may be offered as a resume destination.
    var validatedCheckoutURL: URL? {
        guard let checkoutURL, let url = URL(string: checkoutURL),
              url.scheme == "https", url.host == "checkout.stripe.com",
              url.user == nil, url.password == nil, url.port == nil || url.port == 443 else { return nil }
        return url
    }

    init(ownerUID: String, cart: [CartItem]) {
        schema = 1
        self.ownerUID = ownerUID
        self.cart = cart.map(CheckoutResumeLine.init)
    }
}

/// Explicit, minimal DTO: no Firestore document wrapper or private supplier-cost fields.
struct CheckoutResumeLine: Codable {
    let productID: String?
    let name: String
    let price: Double
    let currency: String
    let images: [String]
    let fulfillmentProvider: String
    let source: String
    let available: Bool
    let availableForSale: Bool
    let archived: Bool
    let variant: MerchandiseVariant?
    let size: String
    let color: String?
    let quantity: Int
    let sku: String?
    let unitPrice: Double?
    let variantID: String?

    init(_ item: CartItem) {
        productID = item.item.id
        name = item.item.name
        price = item.item.price
        currency = item.item.currency
        images = Array(item.item.imageURLs.prefix(2))
        fulfillmentProvider = item.item.fulfillmentProvider
        source = item.item.source
        available = item.item.available
        availableForSale = item.item.availableForSale
        archived = item.item.isArchived
        var selected = item.item.variants.first { $0.id == item.catalogVariantId }
        selected?.unitCost = nil
        selected?.shopifyVariantId = nil
        if let urls = selected?.imageURLs { selected?.imageURLs = Array(urls.prefix(2)) }
        variant = selected
        size = item.size
        color = item.color
        quantity = item.quantity
        sku = item.sku
        unitPrice = item.unitPrice
        variantID = item.catalogVariantId
    }

    func selection() throws -> CartItem {
        guard let productID, !productID.isEmpty, !productID.contains("/"), (1...10).contains(quantity),
              (unitPrice ?? price).isFinite, (unitPrice ?? price) >= 0 else {
            throw CheckoutResumeFailure.invalidRecord
        }
        let restored = MerchandiseItem(id: productID, name: name, price: price, description: "",
            imageURLs: images, available: available, currency: currency, sku: sku,
            availableForSale: availableForSale, variants: variant.map { [$0] } ?? [], source: source,
            fulfillmentProvider: fulfillmentProvider, isArchived: archived)
        return CartItem(item: restored, size: size, color: color, quantity: quantity,
                        shopifyVariantId: nil, sku: sku, unitPrice: unitPrice, catalogVariantId: variantID)
    }
}

enum CheckoutResumeFailure: LocalizedError {
    case invalidRecord, storage, account, unverified
    var errorDescription: String? {
        switch self {
        case .invalidRecord: return "Die gespeicherte Auswahl benötigt eine Prüfung. Bitte keine zweite Bestellung starten."
        case .storage: return "Die Auswahl konnte nicht sicher auf diesem Gerät gespeichert werden."
        case .account: return "Bitte mit dem zugehörigen Konto anmelden."
        case .unverified: return "Der Bestellstatus ist noch nicht eindeutig. Bitte in deinen Bestellungen prüfen."
        }
    }
}

enum CheckoutResumePaymentState { case paid, terminalUnpaid, unresolved }

enum CheckoutRequestOutcome {
    case notFound
    case session(HostedCheckoutSession)
    case closedWithoutOrder
    case orderExists
}

@MainActor
protocol CheckoutResumePersisting {
    func load(uid: String) throws -> CheckoutResumeRecord?
    func save(_ record: CheckoutResumeRecord) throws
    func remove(uid: String) throws
}

@MainActor
protocol CheckoutResumeVerifying {
    func verify(uid: String, orderID: String, sessionID: String?) async throws -> CheckoutResumePaymentState
}

@MainActor
protocol CheckoutRequestRecovering {
    func recover(uid: String, requestID: String) async throws -> CheckoutRequestOutcome
    func closeWithoutOrder(uid: String, requestID: String) async throws -> CheckoutRequestOutcome
}
