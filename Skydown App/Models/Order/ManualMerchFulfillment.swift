import Foundation

struct ManualMerchFulfillment {
    var revision = 0
    var status = "preparing"
    var supplierReference = ""
    var trackingNumber = ""
    var trackingURL = ""
    var currency = "EUR"
    var productionMinor: Int?
    var shippingMinor: Int?
    var otherMinor: Int?
}

struct ManualMerchFulfillmentHistoryEntry: Identifiable {
    let id: String
    let revision: Int
    let status: String
    let actor: String
    let date: Date?
    let reference: String
    let tracking: String
}

struct ManualMerchNotificationStatus {
    let status: String
    let email: String
    let push: String
}
