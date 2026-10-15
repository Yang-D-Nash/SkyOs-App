import Foundation

struct MerchOrderFinancialSummary: Identifiable {
    let id: String
    let grossRevenue: Double
    let includedTax: Double
    let productCost: Double
    let paymentFee: Double
    let fulfillmentShippingCost: Double
    let contributionMargin: Double
    let currency: String
    let status: String
    let paymentStatus: String
    let createdAt: Date
}

struct MerchProductCosts {
    let version: String?
    let unitCost: Double?
    let minimumProfitAmount: Double?
    let currency: String?
    let variants: [String: Double]
}

enum MerchCatalogEvent {
    case products([MerchandiseItem])
    case costs([String: MerchProductCosts])
    case categories([MerchandiseCategory])
    case financials([MerchOrderFinancialSummary])
    case waitingForServer(MerchCatalogSource)
    case failure(MerchCatalogSource, String)
}

enum MerchCatalogSource { case products, costs, categories, financials }
