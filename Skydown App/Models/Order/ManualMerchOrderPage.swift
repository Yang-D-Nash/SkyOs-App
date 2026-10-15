import Foundation

struct ManualMerchOrderEntry: Identifiable {
    let id: String
    let customer: String
    let address: String
    let items: [String]
    let payment: String
    let provider: String
    let fulfillment: String
    var fulfillmentLabel: String {
        switch fulfillment {
        case "manual_preparing": return "In Vorbereitung"
        case "manual_ordered": return "Bei PODpartner bestellt"
        case "manual_shipped": return "Versendet"
        case "manual_completed": return "Abgeschlossen"
        default: return fulfillment == "unknown" ? "Noch nicht dokumentiert" : fulfillment
        }
    }
}

struct ManualMerchOrderCursor {
    let seconds: Int64
    let nanoseconds: Int32
    let documentID: String
}

struct ManualMerchOrderPage {
    let entries: [ManualMerchOrderEntry]
    let nextCursor: ManualMerchOrderCursor?
    let hasMore: Bool
}
