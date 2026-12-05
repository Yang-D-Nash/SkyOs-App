import SwiftUI

struct NativeAIMembershipSheet: View {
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

    let subtitle: String
    var closeAccent: Color? = nil

    @Environment(\.dismiss) private var dismiss

    private var planActionsEnabled: Bool {
        !(isLoadingProducts || isSyncing || activePurchasePlan != nil)
    }

    private var productStatusText: String? {
        if isLoadingProducts {
            return AppLocalized.text("membership.products.loading", fallback: "Loading App Store membership prices...")
        }
        if let productLoadError, !productLoadError.isEmpty {
            return productLoadError
        }
        if product(for: .creator) == nil || product(for: .studio) == nil {
            return AppLocalized.text("membership.products.unavailable", fallback: "Membership prices are not available yet. Please try again shortly.")
        }
        return nil
    }

    private func product(for plan: UserQuotaPlan) -> NativeAISubscriptionProduct? {
        products.first { $0.plan == plan && $0.period == selectedPeriod }
    }

    private func priceText(for plan: UserQuotaPlan) -> String {
        if let product = product(for: plan) {
            return product.displayPrice
        }
        if isLoadingProducts {
            return AppLocalized.text("membership.price.loading", fallback: "Loading price")
        }
        return AppLocalized.text("membership.price.unavailable", fallback: "Price unavailable")
    }

    private func actionTitle(
        for plan: UserQuotaPlan,
        activeKey: String,
        activeFallback: String,
        idleKey: String,
        idleFallback: String
    ) -> String {
        if activePurchasePlan == plan {
            return AppLocalized.text(activeKey, fallback: activeFallback)
        }
        return "\(AppLocalized.text(idleKey, fallback: idleFallback)) · \(priceText(for: plan))"
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
                    SkydownToggleRow(title: "Jährliche Laufzeit", isOn: Binding(get: { selectedPeriod == .yearly }, set: { onSelectPeriod($0 ? .yearly : .monthly) }), colorScheme: colorScheme).disabled(!planActionsEnabled)
                    Text(subtitle)
                        .font(.inter(.subheadline).weight(.semibold))
                        .foregroundColor(AppColors.secondaryText(for: colorScheme))
                    MembershipRecoveryPanel(state: recoveryState, isBusy: isSyncing || activePurchasePlan != nil,
                        colorScheme: colorScheme, onCheck: onCheckPurchase)

                    if let productStatusText {
                        SkydownStatePanel(
                            title: AppLocalized.text("membership.products.status", fallback: "Membership prices"),
                            message: productStatusText, colorScheme: colorScheme,
                            isLoading: isLoadingProducts,
                            tone: isLoadingProducts ? .neutral : productLoadError?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false ? .error : .warning
                        )
                    }
                    Button(AppLocalized.text("ai.nativeai_membership_sheet.reload_store_prices", fallback: "Storepreise neu laden"), action: onReload).disabled(!planActionsEnabled)
                    if isSyncing || activePurchasePlan != nil {
                        SkydownStatePanel(title: isSyncing ? "Kontostatus wird abgeglichen" : "Kauf wird verarbeitet",
                            message: "Prüfe gegebenenfalls den Store-Dialog. Erst die Bestätigung im Konto zeigt deine Freigabe; bitte nicht erneut starten.",
                            colorScheme: colorScheme, isLoading: true)
                    }

                    AIMembershipPlanCard(
                        title: AppLocalized.text("membership.plan.free", fallback: "Free"),
                        detail: AppLocalized.text("ai.membership.free_detail", fallback: "Core bot, fewer images, light agent"),
                        price: nil,
                        colorScheme: colorScheme
                    )
                    AIMembershipPlanCard(
                        title: AppLocalized.text("membership.plan.creator", fallback: "Creator"),
                        detail: AppLocalized.text("ai.membership.creator_detail", fallback: "Workflow depth, premium outputs, priority"),
                        price: priceText(for: .creator),
                        colorScheme: colorScheme
                    )
                    AIMembershipPlanCard(
                        title: AppLocalized.text("membership.plan.studio", fallback: "Studio"),
                        detail: AppLocalized.text("ai.membership.pro_detail", fallback: "Advanced AI workflows and studio productivity tools"),
                        price: priceText(for: .studio),
                        colorScheme: colorScheme
                    )
                    Text(AppLocalized.text("ai.nativeai_membership_sheet.the_selected_term_is", fallback: "Die gewählte Laufzeit wird im Store bestätigt und verlängert sich gemäß dessen Bedingungen. Abos im ursprünglichen Store verwalten."))
                        .font(.inter(.caption))
                        .foregroundColor(AppColors.secondaryText(for: colorScheme))
                    Text(AppLocalized.text("ai.nativeai_membership_sheet.a_start_button_alone", fallback: "Ein Startbutton allein bestätigt noch keinen Kauf. Verbindlich sind der Store-Dialog und der anschließend geprüfte Kontostatus."))
                        .font(.inter(.caption)).foregroundStyle(.secondary)

                    SkydownBrandActionButton(
                        title: actionTitle(
                            for: .creator,
                            activeKey: "membership.creator.starting",
                            activeFallback: "Starting Creator...",
                            idleKey: "membership.creator.activate",
                            idleFallback: "Activate Creator"
                        ),
                        accent: AppColors.accent(for: colorScheme),
                        colorScheme: colorScheme,
                        role: .muted,
                        isEnabled: planActionsEnabled && product(for: .creator) != nil && !recoveryState.blocksPurchase,
                        font: .inter(.subheadline).weight(.semibold),
                        cornerRadius: SkydownLayout.denseRadius,
                        verticalPadding: 11,
                        action: { onSelectPlan(.creator) }
                    )
                    SkydownBrandActionButton(
                        title: actionTitle(
                            for: .studio,
                            activeKey: "membership.studio.starting",
                            activeFallback: "Starting Studio...",
                            idleKey: "membership.studio.activate",
                            idleFallback: "Activate Studio"
                        ),
                        accent: AppColors.accent(for: colorScheme),
                        colorScheme: colorScheme,
                        isEnabled: planActionsEnabled && product(for: .studio) != nil && !recoveryState.blocksPurchase,
                        font: .inter(.subheadline).weight(.semibold),
                        cornerRadius: SkydownLayout.denseRadius,
                        verticalPadding: 11,
                        action: { onSelectPlan(.studio) }
                    )

                    VStack(spacing: SkydownLayout.stackSpacingMicro) {
                        SkydownBrandActionButton(
                            title: AppLocalized.text("membership.restore", fallback: "Restore purchases"),
                            accent: AppColors.accentMystic(for: colorScheme),
                            colorScheme: colorScheme,
                            role: .muted,
                            isEnabled: !isSyncing && activePurchasePlan == nil,
                            font: .inter(.caption).weight(.semibold),
                            cornerRadius: SkydownLayout.denseRadius,
                            verticalPadding: 8,
                            expandToFullWidth: true,
                            action: onRestore
                        )
                        SkydownBrandActionButton(
                            title: AppLocalized.text("membership.manage", fallback: "Manage subscription"),
                            accent: AppColors.accentMystic(for: colorScheme),
                            colorScheme: colorScheme,
                            role: .muted,
                            isEnabled: !isSyncing && activePurchasePlan == nil,
                            font: .inter(.caption).weight(.semibold),
                            cornerRadius: SkydownLayout.denseRadius,
                            verticalPadding: 8,
                            expandToFullWidth: true,
                            action: onManage
                        )
                    }
                }
                .padding(20)
                .frame(maxWidth: 640, alignment: .leading)
                .frame(maxWidth: .infinity)
            }
            .background(SkydownScreenBackground(colorScheme: colorScheme, world: .intelligence))
            .navigationTitle(AppLocalized.text("ai.membership.sheet.title", fallback: "Skydown AI Membership"))
            .navigationBarTitleDisplayMode(.inline)
            .skydownNavigationChrome(colorScheme: colorScheme)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    SkydownToolbarActionButton(
                        title: AppLocalized.text("common.done", fallback: "Done"),
                        accent: closeAccent ?? AppColors.accent(for: colorScheme),
                        colorScheme: colorScheme,
                        role: .muted,
                        font: .inter(.subheadline).weight(.semibold),
                        cornerRadius: SkydownLayout.denseRadius,
                        verticalPadding: 8,
                        expandToFullWidth: false,
                        action: { dismiss() }
                    )
                }
            }
        }
    }
}
