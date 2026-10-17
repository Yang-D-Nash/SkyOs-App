import SwiftUI

struct MerchFinalConfirmSheet: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let colorScheme: ColorScheme
    let itemName: String
    let selectionSummary: String
    let quantity: Int
    let unitPriceLabel: String
    let totalPriceLabel: String
    let onCancel: () -> Void
    let onConfirm: () -> Bool
    let onContinueShopping: () -> Void
    let onGoToCart: () -> Void
    @State private var confirmState: ConfirmState = .ready
    @State private var addFailed = false

    private enum ConfirmState {
        case ready
        case committing
        case success
    }

    private var successBlockTransition: AnyTransition {
        reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingSection) {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingDense) {
                Text(AppLocalized.text("shop.detail.confirm.subtitle", fallback: "Quickly review your selection before adding to cart."))
                    .font(.footnote)
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
                if addFailed {
                    Text(AppLocalized.text("shop.selection.add_failed", fallback: "Nicht hinzugefügt. Bitte prüfe deine Auswahl und die Menge im Warenkorb."))
                        .foregroundStyle(AppColors.error(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
                detailRow(title: AppLocalized.text("shop.detail.confirm.item", fallback: "Item"), value: itemName)
                detailRow(title: AppLocalized.text("shop.detail.confirm.selection", fallback: "Selection"), value: selectionSummary)
                detailRow(title: AppLocalized.text("shop.detail.confirm.unit_price", fallback: "Unit price"), value: unitPriceLabel)
                detailRow(title: AppLocalized.text("shop.detail.confirm.total", fallback: "Total"), value: totalPriceLabel, emphasize: true)
            }
            .padding(14)
            .background(AppColors.secondaryBackground(for: colorScheme))
            .overlay(
                RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous)
                    .stroke(AppColors.accent(for: colorScheme).opacity(0.12), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous))

            if confirmState == .success {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
                    HStack(spacing: SkydownLayout.stackSpacingMicro) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(AppColors.accent(for: colorScheme))
                        Text(AppLocalized.text("shop.detail.confirm.success", fallback: "Cart updated. Choose your next step."))
                            .font(.caption.weight(.semibold))
                            .foregroundColor(AppColors.secondaryText(for: colorScheme))
                        Spacer(minLength: 0)
                        Image(systemName: "cart.fill")
                            .font(.caption.weight(.bold))
                            .foregroundColor(AppColors.accent(for: colorScheme))
                            .scaleEffect(!reduceMotion && confirmState == .success ? 1.08 : 1.0)
                    }

                    SkydownActionGroup(spacing: SkydownLayout.stackSpacingPill) {
                        SkydownBrandActionButton(
                            title: AppLocalized.text("shop.detail.confirm.continue_shopping", fallback: "Continue shopping"),
                            accent: AppColors.accent(for: colorScheme),
                            colorScheme: colorScheme,
                            role: .muted,
                            font: .subheadline.weight(.semibold),
                            cornerRadius: SkydownLayout.compactRadius,
                            verticalPadding: 12,
                            action: onContinueShopping
                        )
                        .frame(minHeight: 44)

                        SkydownBrandActionButton(
                            title: AppLocalized.text("shop.detail.confirm.go_to_cart", fallback: "Go to cart"),
                            accent: AppColors.accent(for: colorScheme),
                            colorScheme: colorScheme,
                            font: .subheadline.weight(.bold),
                            cornerRadius: SkydownLayout.compactRadius,
                            verticalPadding: 12,
                            action: onGoToCart
                        )
                        .frame(minHeight: 44)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(AppColors.secondaryBackground(for: colorScheme).opacity(0.72))
                .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.tightRadius, style: .continuous))
                .transition(successBlockTransition)
            }

            if confirmState != .success {
                SkydownActionGroup(spacing: SkydownLayout.stackSpacingPill) {
                    SkydownBrandActionButton(
                        title: AppLocalized.text("common.cancel", fallback: "Cancel"),
                        accent: AppColors.accent(for: colorScheme),
                        colorScheme: colorScheme,
                        role: .muted,
                        isEnabled: confirmState == .ready,
                        font: .subheadline.weight(.semibold),
                        cornerRadius: SkydownLayout.denseRadius,
                        verticalPadding: 12,
                        action: onCancel
                    )
                    .frame(minHeight: 46)

                    SkydownBrandActionButton(
                        title: confirmButtonTitle,
                        accent: AppColors.accent(for: colorScheme),
                        colorScheme: colorScheme,
                        isEnabled: confirmState == .ready || confirmState == .committing,
                        isLoading: confirmState == .committing,
                        font: .subheadline.weight(.bold),
                        cornerRadius: SkydownLayout.denseRadius,
                        verticalPadding: 12,
                        action: handleConfirmTap
                    )
                    .frame(minHeight: 46)
                }
            }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .padding(.bottom, SkydownLayout.cardPadding)
            .background(AppColors.cardBackground(for: colorScheme))
            .animation(SkydownMotion.preferredStatusTransition(accessibilityReduceMotion: reduceMotion), value: confirmState)
            }
            .scrollBounceBehavior(.basedOnSize)
            .navigationTitle(AppLocalized.text("shop.detail.confirm.title", fallback: "Review selection"))
            .navigationBarTitleDisplayMode(.inline)
            .skydownNavigationChrome(colorScheme: colorScheme)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    SkydownBrandActionButton(
                        title: AppLocalized.text("common.done", fallback: "Done"),
                        accent: AppColors.accent(for: colorScheme),
                        colorScheme: colorScheme,
                        role: .muted,
                        isEnabled: confirmState != .committing,
                        font: .subheadline.weight(.semibold),
                        cornerRadius: SkydownLayout.denseRadius,
                        verticalPadding: 8,
                        expandToFullWidth: false,
                        action: onCancel
                    )
                    .skydownInteractiveFeedback()
                }
            }
        }
    }

    private func detailRow(title: String, value: String, emphasize: Bool = false) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundColor(AppColors.secondaryText(for: colorScheme))
            Spacer(minLength: 12)
            Text(value)
                .font(emphasize ? .subheadline.weight(.bold) : .subheadline.weight(.semibold))
                .foregroundColor(emphasize ? AppColors.accent(for: colorScheme) : AppColors.text(for: colorScheme))
                .multilineTextAlignment(.trailing)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var confirmButtonTitle: String {
        switch confirmState {
        case .ready:
            let base = AppLocalized.text("shop.detail.confirm.button.secure_now", fallback: "Secure now")
            return quantity > 1 ? "\(base) (\(quantity)x)" : base
        case .committing:
            return AppLocalized.text("shop.detail.confirm.button.adding", fallback: "Adding...")
        case .success:
            return AppLocalized.text("shop.detail.confirm.button.added", fallback: "Added")
        }
    }

    private func handleConfirmTap() {
        guard confirmState == .ready else { return }
        let successEase = reduceMotion ? Animation.linear(duration: 0.01) : SkydownMotion.screenTransition
        confirmState = .committing
        let added = onConfirm()
        addFailed = !added
        withAnimation(successEase) {
            confirmState = added ? .success : .ready
        }
        SkydownHaptics.notification(added ? .success : .warning)
    }
}
