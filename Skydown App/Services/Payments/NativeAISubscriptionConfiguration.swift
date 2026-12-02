import Foundation
import StoreKit

struct NativeAISubscriptionConfig: Equatable {
    let isEnabled: Bool
    let appleAppID: String
    let defaultAnnual: Bool
    let offers: [MembershipOfferIdentity: String]
    init(settings: PaymentMethodSettings) {
        let s = settings.aiSubscriptions
        isEnabled = s.enabled; appleAppID = s.iosAppAppleID.trimmingCharacters(in: .whitespacesAndNewlines)
        defaultAnnual = s.defaultAnnualToggle
        let entries: [(String, MembershipBillingPeriod, String)] = [
            ("creator", .monthly, s.iosCreatorProductID), ("studio", .monthly, s.iosStudioProductID),
            ("creator", .yearly, s.iosCreatorYearlyProductID), ("studio", .yearly, s.iosStudioYearlyProductID)]
        offers = Dictionary(uniqueKeysWithValues: entries.compactMap { plan, period, raw in
            let id = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            return id.isEmpty ? nil : (MembershipOfferIdentity(plan: plan, period: period), id)
        })
    }
    var isStoreKitReady: Bool { isEnabled && hasProductMapping }
    var hasProductMapping: Bool {
        MembershipCatalogPolicy.validAppID(appleAppID) && MembershipCatalogPolicy.uniqueIDs(Array(offers.values)) &&
        productID(plan: .creator, period: .monthly) != nil && productID(plan: .studio, period: .monthly) != nil
    }
    var productIDs: Set<String> { Set(offers.values) }
    func productID(plan: UserQuotaPlan, period: MembershipBillingPeriod) -> String? { offers[.init(plan: plan.rawValue, period: period)] }
    func plan(for productID: String) -> UserQuotaPlan? { offers.first { $0.value == productID }.flatMap { UserQuotaPlan(rawValue: $0.key.plan) } }
    func matches(_ product: Product) -> Bool {
        guard let key = offers.first(where: { $0.value == product.id })?.key, let period = product.subscription?.subscriptionPeriod else { return false }
        let unit: String
        switch period.unit { case .month: unit = "month"; case .year: unit = "year"; default: return false }
        return key.period.matches(unit: unit, value: period.value)
    }
    func displayProducts(from catalog: [String: Product]) -> [NativeAISubscriptionProduct] {
        [UserQuotaPlan.creator, .studio].flatMap { plan in MembershipBillingPeriod.allCases.compactMap { period -> NativeAISubscriptionProduct? in
            guard let id = productID(plan: plan, period: period), let product = catalog[id] else { return nil }
            return NativeAISubscriptionProduct(plan: plan, productID: id, displayName: product.displayName,
                displayPrice: product.displayPrice + " " + period.suffix, description: product.description, period: period)
        } }
    }
}
