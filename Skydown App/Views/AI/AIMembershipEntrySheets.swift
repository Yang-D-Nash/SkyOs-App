import SwiftUI

struct AIMembershipSheet: View {
    let colorScheme: ColorScheme
    let isLoadingProducts: Bool
    let isSyncing: Bool
    let activePurchasePlan: UserQuotaPlan?
    let creatorProduct: NativeAISubscriptionProduct?
    let studioProduct: NativeAISubscriptionProduct?
    let productLoadError: String?
    let onSelectPlan: (UserQuotaPlan) -> Void
    let onRestore: () -> Void
    let onManage: () -> Void

    var body: some View {
        NativeAIMembershipSheet(
            colorScheme: colorScheme, isLoadingProducts: isLoadingProducts, isSyncing: isSyncing,
            activePurchasePlan: activePurchasePlan, creatorProduct: creatorProduct, studioProduct: studioProduct,
            productLoadError: productLoadError, onSelectPlan: onSelectPlan, onRestore: onRestore, onManage: onManage,
            subtitle: AppLocalized.text("ai.membership.sheet.subtitle", fallback: "Capability-first. No credit shop."),
            closeAccent: AppColors.accent(for: colorScheme)
        )
    }
}

struct AgentMembershipSheet: View {
    let colorScheme: ColorScheme
    let isLoadingProducts: Bool
    let isSyncing: Bool
    let activePurchasePlan: UserQuotaPlan?
    let creatorProduct: NativeAISubscriptionProduct?
    let studioProduct: NativeAISubscriptionProduct?
    let productLoadError: String?
    let onSelectPlan: (UserQuotaPlan) -> Void
    let onRestore: () -> Void
    let onManage: () -> Void

    var body: some View {
        NativeAIMembershipSheet(
            colorScheme: colorScheme, isLoadingProducts: isLoadingProducts, isSyncing: isSyncing,
            activePurchasePlan: activePurchasePlan, creatorProduct: creatorProduct, studioProduct: studioProduct,
            productLoadError: productLoadError, onSelectPlan: onSelectPlan, onRestore: onRestore, onManage: onManage,
            subtitle: AppLocalized.text("agent.membership.sheet.subtitle", fallback: "Upgrade as progress, never pressure."),
            closeAccent: AppColors.accentMystic(for: colorScheme)
        )
    }
}
