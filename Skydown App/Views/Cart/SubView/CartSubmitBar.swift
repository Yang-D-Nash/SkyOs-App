import SwiftUI

/// Presentation only: totals and checkout authority are supplied by the feature.
struct CartSubmitBar: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    let colorScheme: ColorScheme
    let itemCount: Int
    let totalPrice: Double
    let readinessTitle: String
    let readinessDetail: String
    let buttonTitle: String
    let trustHint: String
    let isReady: Bool
    let isSubmitting: Bool
    let onSubmit: () -> Void

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 12))
        VStack(spacing: SkydownLayout.stackSpacingCompact) {
            Divider().overlay(AppColors.accent(for: colorScheme).opacity(0.12))
            layout {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingSubtle) {
                    Text(AppLocalized.text("cart.cart_submit_bar.checkout", fallback: "Checkout")).font(AppTypography.bodyCaption)
                        .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    Text(itemCount > 0 ? totalPrice.formatted(.currency(code: "EUR"))
                        : AppLocalized.text("cart.footer.empty", fallback: "Noch leer"))
                        .font(AppTypography.primaryAction).foregroundStyle(AppColors.accent(for: colorScheme))
                    Text(itemCount > 0 ? "\(itemCount) " + AppLocalized.text("cart.footer.items", fallback: "Artikel")
                        + " · " + readinessTitle : readinessTitle)
                        .font(AppTypography.listMeta).foregroundStyle(AppColors.text(for: colorScheme))
                    Text(readinessDetail).font(AppTypography.bodyCaption)
                        .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                }.fixedSize(horizontal: false, vertical: true)
                if !typeSize.isAccessibilitySize { Spacer(minLength: 8) }
                SkydownBrandActionButton(
                    title: isSubmitting ? AppLocalized.text("cart.footer.preparing", fallback: "Wird vorbereitet") : buttonTitle,
                    accent: AppColors.accent(for: colorScheme), colorScheme: colorScheme,
                    isEnabled: isReady && !isSubmitting, isLoading: isSubmitting,
                    font: AppTypography.primaryAction, cornerRadius: SkydownLayout.denseRadius,
                    verticalPadding: 10, action: onSubmit)
                    .frame(minWidth: 132, minHeight: SkydownActionTokens.minimumTarget)
                    .accessibilityLabel(isSubmitting
                        ? AppLocalized.text("cart.footer.preparing", fallback: "Wird vorbereitet") : buttonTitle)
                    .accessibilityHint(AppLocalized.text(isSubmitting ? "cart.footer.wait" : "cart.footer.confirm",
                        fallback: isSubmitting ? "Bitte kurz warten" : "Öffnet die finale Bestätigung"))
            }.padding(.horizontal, 20)
            HStack(alignment: .top, spacing: SkydownLayout.stackSpacingDense) {
                Image(systemName: "checkmark.shield.fill").font(.caption2.weight(.bold))
                    .foregroundStyle(AppColors.accent(for: colorScheme)).accessibilityHidden(true)
                Text(isSubmitting ? AppLocalized.text("cart.footer.checking", fallback: "Die Daten werden für den nächsten Schritt geprüft.") : trustHint)
                    .font(AppTypography.bodyCaption).foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }.padding(.horizontal, 20).padding(.bottom, 14)
        }
        .background(AppColors.cardBackground(for: colorScheme))
        .animation(SkydownMotion.preferredStatusTransition(accessibilityReduceMotion: reduceMotion), value: isSubmitting)
    }
}
