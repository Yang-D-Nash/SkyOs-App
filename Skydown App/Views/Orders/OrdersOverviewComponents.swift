import SwiftUI

private enum OrdersOpeningTokens { static let markSize: CGFloat = 52 }

struct OrdersHeroCard: View {
    let colorScheme: ColorScheme
    let orderCount: Int
    let completedCount: Int

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
            HStack(spacing: SkydownLayout.stackSpacingCompact) {
                Image("SkydownX22BrandLogo").resizable().scaledToFit()
                    .frame(width: OrdersOpeningTokens.markSize, height: OrdersOpeningTokens.markSize).accessibilityHidden(true)
                Text("22KYDWN / ORDERS").font(AppTypography.sectionEyebrow)
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
            }
            SkydownCinemaHorizon(colorScheme: colorScheme, world: .shop)
            Text(AppLocalized.text("orders.hero.title", fallback: "Orders"))
                .font(AppTypography.cinemaEditorialTitle).foregroundStyle(AppColors.text(for: colorScheme)).fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(AppLocalized.text("orders.hero.subtitle", fallback: "Status and shipping, always clear."))
                .font(AppTypography.body).foregroundStyle(AppColors.secondaryText(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: SkydownLayout.stackSpacingMicro) { counts }.fixedSize(horizontal: true, vertical: false)
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) { counts }
            }
            Text(AppLocalized.text("orders.hero.loaded_scope", fallback: "Counts refer to loaded orders, not a payment confirmation."))
                .font(AppTypography.bodyCaption).foregroundStyle(AppColors.secondaryText(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
        }.accessibilityIdentifier("orders.scene.opening")
    }

    @ViewBuilder private var counts: some View {
        OrdersBadge(text: orderCount == 1 ? AppLocalized.text("orders.hero.badge_order_one", fallback: "1 order")
            : String(format: AppLocalized.text("orders.hero.badge_order_many", fallback: "%d orders"), orderCount), colorScheme: colorScheme)
        OrdersBadge(text: String(format: AppLocalized.text("orders.hero.badge_completed", fallback: "%d completed"), completedCount), colorScheme: colorScheme)
        OrdersBadge(text: String(format: AppLocalized.text("orders.hero.badge_open", fallback: "%d open"), max(orderCount - completedCount, 0)), colorScheme: colorScheme)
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
                .stroke(AppColors.accent(for: colorScheme).opacity(0.12), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous))
    }
}
