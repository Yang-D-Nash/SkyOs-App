import Foundation

struct ManualMerchFulfillment {
    var revision = 0
    var status = "preparing"
    var supplierReference = ""
    var trackingNumber = ""
    var trackingURL = ""
    var shippingCarrier = ""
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

enum ManualFulfillmentPresentation {
    static let stages = ["preparing", "ordered", "shipped", "completed"]
    static let carriers = ["", "dhl", "hermes", "dpd", "gls", "ups", "fedex", "other"]
    static func choices(after saved: String) -> [String] {
        guard let index = stages.firstIndex(of: saved) else { return [] }
        return Array(stages[index...min(index + 1, stages.count - 1)])
    }
    static func title(_ stage: String) -> String {
        switch stage {
        case "preparing": return "Vorbereitung"
        case "ordered": return "Produktion veranlasst"
        case "shipped": return "Versandt"
        case "completed": return "Abgeschlossen"
        default: return "Status prüfen"
        }
    }
    static func carrierTitle(_ carrier: String) -> String {
        switch carrier {
        case "": return "Nicht angegeben"
        case "other": return "Anderer Dienstleister"
        default: return carrier == "fedex" ? "FedEx" : carrier == "hermes" ? "Hermes" : carrier.uppercased()
        }
    }
}
