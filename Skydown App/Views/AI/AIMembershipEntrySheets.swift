import SwiftUI

struct AIMembershipSheet: View {
    let colorScheme: ColorScheme
    let isLoadingProducts: Bool
    let isSyncing: Bool
    let activePurchasePlan: UserQuotaPlan?
    let products: [NativeAISubscriptionProduct]
    let selectedPeriod: MembershipBillingPeriod
    let onSelectPeriod: (MembershipBillingPeriod) -> Void
    let productLoadError: String?
    let onSelectPlan: (UserQuotaPlan) -> Void
    let onRestore: () -> Void
    let onManage: () -> Void
    let onReload: () -> Void
    let recoveryState: MembershipRecoveryState
    let onCheckPurchase: () -> Void

    var body: some View {
        NativeAIMembershipSheet(
            colorScheme: colorScheme, isLoadingProducts: isLoadingProducts, isSyncing: isSyncing,
            activePurchasePlan: activePurchasePlan, products: products, selectedPeriod: selectedPeriod, onSelectPeriod: onSelectPeriod,
            productLoadError: productLoadError, onSelectPlan: onSelectPlan, onRestore: onRestore, onManage: onManage, onReload: onReload,
            recoveryState: recoveryState, onCheckPurchase: onCheckPurchase,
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
    let products: [NativeAISubscriptionProduct]
    let selectedPeriod: MembershipBillingPeriod
    let onSelectPeriod: (MembershipBillingPeriod) -> Void
    let productLoadError: String?
    let onSelectPlan: (UserQuotaPlan) -> Void
    let onRestore: () -> Void
    let onManage: () -> Void
    let onReload: () -> Void
    let recoveryState: MembershipRecoveryState
    let onCheckPurchase: () -> Void

    var body: some View {
        NativeAIMembershipSheet(
            colorScheme: colorScheme, isLoadingProducts: isLoadingProducts, isSyncing: isSyncing,
            activePurchasePlan: activePurchasePlan, products: products, selectedPeriod: selectedPeriod, onSelectPeriod: onSelectPeriod,
            productLoadError: productLoadError, onSelectPlan: onSelectPlan, onRestore: onRestore, onManage: onManage, onReload: onReload,
            recoveryState: recoveryState, onCheckPurchase: onCheckPurchase,
            subtitle: AppLocalized.text("agent.membership.sheet.subtitle", fallback: "Upgrade as progress, never pressure."),
            closeAccent: AppColors.accentMystic(for: colorScheme)
        )
    }
}
