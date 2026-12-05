import SwiftUI

struct NativeAISubscriptionStatusCard: View {
    let colorScheme: ColorScheme
    let user: User
    let planTitle: (UserQuotaPlan) -> String
    let products: [NativeAISubscriptionProduct]
    let selectedPeriod: MembershipBillingPeriod
    let onSelectPeriod: (MembershipBillingPeriod) -> Void
    let isStorefrontReady: Bool
    let isLoadingProducts: Bool
    let isSyncing: Bool
    let activePurchasePlan: UserQuotaPlan?
    let lastErrorMessage: String?
    let statusLine: String?
    let detailLine: String?
    let purchaseDisabledReason: String?
    let onPurchase: (UserQuotaPlan) -> Void
    let onRestore: () -> Void
    let onManage: () -> Void
    let onReload: () -> Void
    let recoveryState: MembershipRecoveryState
    let onCheckPurchase: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
            SkydownActionGroup {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
                    Text(AppLocalized.text("settings.ai_plan.title", fallback: "AI plan"))
                        .font(AppTypography.cardTitle)
                        .accessibilityAddTraits(.isHeader)
                        .foregroundColor(AppColors.text(for: colorScheme))

                    Text(AppLocalized.text("settings.ai_plan.subtitle", fallback: "Creator and Studio via App Store with account sync."))
                        .font(.inter(.footnote))
                        .foregroundColor(AppColors.secondaryText(for: colorScheme))
                }

                Spacer()

                SettingsBadge(
                    text: isStorefrontReady ? "StoreKit bereit" : "StoreKit in Vorbereitung",
                    colorScheme: colorScheme
                )
            }

            SkydownToggleRow(title: "Jährliche Laufzeit", isOn: Binding(get: { selectedPeriod == .yearly }, set: { onSelectPeriod($0 ? .yearly : .monthly) }), colorScheme: colorScheme).disabled(isLoadingProducts || isSyncing || activePurchasePlan != nil)
            Text("\(AppLocalized.text("settings.ai_plan.current_quota_plan_prefix", fallback: "Current quota plan")): \(planTitle(user.resolvedQuotaPlan))")
                .font(.inter(.footnote))
                .foregroundColor(AppColors.secondaryText(for: colorScheme))

            if let statusLine {
                Text(statusLine)
                    .font(.inter(.footnote).weight(.semibold))
                    .foregroundColor(AppColors.text(for: colorScheme))
            }

            if let detailLine {
                Text(detailLine)
                    .font(.inter(.footnote))
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
            }

            if let purchaseDisabledReason {
                Text(purchaseDisabledReason)
                    .font(.inter(.footnote))
                    .foregroundColor(AppColors.error(for: colorScheme))
            }
            MembershipRecoveryPanel(state: recoveryState, isBusy: isSyncing || activePurchasePlan != nil, colorScheme: colorScheme, onCheck: onCheckPurchase)

            if isLoadingProducts || isSyncing {
                SkydownActionGroup {
                    SkydownPremiumCircularProgress(
                        tint: AppColors.accent(for: colorScheme),
                        colorScheme: colorScheme,
                        scale: 0.76
                    )
                    Text(isLoadingProducts ? "StoreKit-Produkte werden geladen..." : "KI-Abo wird synchronisiert...")
                        .font(.inter(.footnote))
                        .foregroundColor(AppColors.secondaryText(for: colorScheme))
                }
            } else if isStorefrontReady && products.contains(where: { $0.period == selectedPeriod }) {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
                    ForEach(products.filter { $0.period == selectedPeriod }) { product in
                        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
                            SkydownActionGroup {
                                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingHairline) {
                                    Text(planTitle(product.plan))
                                        .font(.inter(.subheadline).weight(.semibold))
                                        .foregroundColor(AppColors.text(for: colorScheme))

                                    Text(product.displayPrice)
                                        .font(.inter(.footnote).weight(.semibold))
                                        .foregroundColor(AppColors.accent(for: colorScheme))
                                        .fixedSize(horizontal: false, vertical: true)
                                }

                                Spacer()

                                if user.hasActiveAISubscription && user.aiSubscriptionProductID == product.productID {
                                    SettingsBadge(text: "Aktiv", colorScheme: colorScheme)
                                }
                            }

                            if !product.description.isEmpty {
                                Text(product.description)
                                    .font(.inter(.footnote))
                                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
                            }

                            SkydownBrandActionButton(
                                title: activePurchasePlan == product.plan
                                    ? "Wird gestartet..."
                                    : "\(planTitle(product.plan)) im App Store aktivieren",
                                accent: AppColors.accent(for: colorScheme),
                                colorScheme: colorScheme,
                                isEnabled: activePurchasePlan == nil && purchaseDisabledReason == nil && !recoveryState.blocksPurchase,
                                isLoading: activePurchasePlan == product.plan,
                                font: .inter(.subheadline).weight(.semibold),
                                cornerRadius: SkydownLayout.denseRadius,
                                verticalPadding: 11,
                                action: { onPurchase(product.plan) }
                            )
                        }
                        .padding(12)
                        .skydownPanelSurface(colorScheme: colorScheme, cornerRadius: SkydownLayout.denseRadius, appearance: .quiet)
                    }
                }
            } else if isStorefrontReady {
                Text(AppLocalized.text("settings.ai_subscriptions.storekit_active_no_products", fallback: "StoreKit is active, but this build has no AI products."))
                    .font(.inter(.footnote))
                    .foregroundColor(AppColors.error(for: colorScheme))
            } else {
                Text(AppLocalized.text("settings.ai_subscriptions.coming_soon_ids_pending", fallback: "Subscriptions are in preparation. IDs are pending."))
                    .font(.inter(.footnote))
                    .foregroundColor(AppColors.error(for: colorScheme))
            }

            if let lastErrorMessage, !lastErrorMessage.isEmpty {
                SkydownStatusCard(
                    title: AppLocalized.text("settings.ai_plan.title", fallback: "AI plan"),
                    message: lastErrorMessage,
                    systemImage: "exclamationmark.triangle",
                    accent: AppColors.error(for: colorScheme), colorScheme: colorScheme
                )
            }
            Button(AppLocalized.text("ai.nativeai_membership_sheet.reload_store_prices", fallback: "Storepreise neu laden"), action: onReload).disabled(isSyncing || isLoadingProducts || activePurchasePlan != nil)

            SkydownActionGroup {
                SkydownBrandActionButton(
                    title: AppLocalized.text("settings.ai_subscriptions.restore_purchases", fallback: "Restore purchases"),
                    accent: AppColors.accent(for: colorScheme),
                    colorScheme: colorScheme,
                    role: .muted,
                    isEnabled: !isSyncing && activePurchasePlan == nil,
                    font: .inter(.subheadline).weight(.semibold),
                    cornerRadius: SkydownLayout.denseRadius,
                    verticalPadding: 11,
                    expandToFullWidth: true,
                    action: onRestore
                )
                .frame(maxWidth: .infinity, alignment: .leading)

                SkydownBrandActionButton(
                    title: AppLocalized.text("settings.ai_subscriptions.manage_subscription", fallback: "Manage subscription"),
                    accent: AppColors.accent(for: colorScheme),
                    colorScheme: colorScheme,
                    role: .muted,
                    isEnabled: !isSyncing && activePurchasePlan == nil,
                    font: .inter(.subheadline).weight(.semibold),
                    cornerRadius: SkydownLayout.denseRadius,
                    verticalPadding: 11,
                    expandToFullWidth: true,
                    action: onManage
                )
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(12)
        .skydownPanelSurface(colorScheme: colorScheme, cornerRadius: SkydownLayout.denseRadius, appearance: .quiet)
    }
}
