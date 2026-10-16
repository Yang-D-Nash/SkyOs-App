import Foundation

/// Retail proposals only. Never embed supplier costs in the app bundle.
struct MerchRetailPriceProposal: Equatable {
    let grossMinor: Int64
    let currency: String
    let isOwnerApproved: Bool
    let plannedOn: String

    var amountText: String { MerchPricingPlan.text(minor: grossMinor) }

    static func catalog(productID: String?, currency: String) -> Self? {
        guard currency.trimmingCharacters(in: .whitespacesAndNewlines).uppercased() == "EUR",
              let productID else { return nil }
        let grossMinor: Int64
        switch productID {
        case "catalog-main-hoodie": grossMinor = 8490
        case "catalog-main-full-zip": grossMinor = 8990
        case "catalog-main-sweatshirt": grossMinor = 7490
        case "catalog-main-snapback": grossMinor = 3990
        case "catalog-main-pants": grossMinor = 6490
        case "catalog-main-shorts": grossMinor = 5990
        case "catalog-main-t-shirt": grossMinor = 5990
        case "catalog-main-crop-top": grossMinor = 4490
        case "catalog-horizon-t-shirt": grossMinor = 6490
        case "catalog-horizon-pants": grossMinor = 6990
        case "catalog-horizon-hoodie": grossMinor = 8490
        case "catalog-horizon-balloon-zip": grossMinor = 8990
        case "catalog-horizon-bomber": grossMinor = 8990
        case "catalog-horizon-tank": grossMinor = 4490
        case "catalog-horizon-sweatshirt": grossMinor = 7990
        case "catalog-hentai-t-shirt": grossMinor = 6490
        case "catalog-hentai-hoodie": grossMinor = 8490
        default: return nil
        }
        let approvedIDs = ["catalog-horizon-t-shirt", "catalog-horizon-pants",
                           "catalog-horizon-hoodie", "catalog-horizon-balloon-zip"]
        return Self(grossMinor: grossMinor, currency: "EUR",
                    isOwnerApproved: approvedIDs.contains(productID), plannedOn: "16.10.2026")
    }
}
