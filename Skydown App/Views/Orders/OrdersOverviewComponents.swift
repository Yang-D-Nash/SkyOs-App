import SwiftUI

struct OrdersHeroCard: View {
    let colorScheme: ColorScheme
    let orderCount: Int
    let completedCount: Int

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
            SkydownCinemaHorizon(colorScheme: colorScheme, world: .shop)
            SkydownWorldSectionHeader(
                colorScheme: colorScheme,
                section: "SKYDOWN / ORDERS",
                title: AppLocalized.text("orders.hero.title", fallback: "Orders"),
                message: AppLocalized.text("orders.hero.subtitle", fallback: "Status and shipping, always clear."),
                world: .shop, flush: true
            ) {
                // Premium-Audit 04.12.: ruhige Zahlenzeile statt gerahmter Pillen; ohne Bestellungen keine „0 · 0 · 0“.
                if orderCount > 0 {
                    Text(countLine)
                        .font(.inter(.footnote).weight(.semibold)).monospacedDigit()
                        .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                        .lineLimit(1).minimumScaleFactor(0.85)
                    Text(AppLocalized.text("orders.hero.loaded_scope", fallback: "Counts refer to loaded orders, not a payment confirmation."))
                        .font(AppTypography.bodyCaption).foregroundStyle(AppColors.secondaryText(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }.accessibilityIdentifier("orders.scene.opening")
    }

    private var countLine: String {
        [orderCount == 1 ? AppLocalized.text("orders.hero.badge_order_one", fallback: "1 order")
            : String(format: AppLocalized.text("orders.hero.badge_order_many", fallback: "%d orders"), orderCount),
         String(format: AppLocalized.text("orders.hero.badge_completed", fallback: "%d completed"), completedCount),
         String(format: AppLocalized.text("orders.hero.badge_open", fallback: "%d open"), max(orderCount - completedCount, 0))]
            .joined(separator: " · ")
    }
}

struct OrdersPostCheckoutStrip: View {
    let colorScheme: ColorScheme
    let message: String
    let onDismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
            SkydownActionGroup {
                Image(systemName: "info.circle")
                    .font(.caption.weight(.bold))
                    .foregroundColor(AppColors.accent(for: colorScheme))
                Text(AppLocalized.text("orders.post_checkout.header", fallback: "After checkout"))
                    .font(AppTypography.bodyCaption)
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
                Spacer(minLength: 0)
                SkydownBrandActionButton(
                    title: AppLocalized.text("orders.post_checkout.dismiss", fallback: "Got it"),
                    accent: AppColors.accent(for: colorScheme),
                    colorScheme: colorScheme,
                    role: .muted,
                    font: AppTypography.buttonLabel,
                    cornerRadius: SkydownLayout.compactRadius,
                    verticalPadding: 6,
                    expandToFullWidth: false,
                    action: onDismiss
                )
            }

            Text(message)
                .font(AppTypography.body)
                .foregroundColor(AppColors.text(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)

            Text(AppLocalized.text("orders.post_checkout.verification_hint", fallback: "Returning from checkout does not confirm payment. Check the payment status shown on your order."))
                .font(AppTypography.bodyCaption)
                .foregroundColor(AppColors.secondaryText(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(AppColors.secondaryBackground(for: colorScheme).opacity(0.78))
        .overlay(
            RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous)
                .stroke(AppColors.hairline(for: colorScheme), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous))
    }
}
