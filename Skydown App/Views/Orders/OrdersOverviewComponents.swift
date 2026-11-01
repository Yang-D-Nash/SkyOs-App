import SwiftUI

struct OrdersHeroCard: View {
    let colorScheme: ColorScheme
    let orderCount: Int
    let completedCount: Int

    var body: some View {
        BrandHeroSurface(colorScheme: colorScheme, eyebrow: "22KYDWN / ORDERS",
            title: AppLocalized.text("orders.hero.title", fallback: "Orders"),
            subtitle: AppLocalized.text("orders.hero.subtitle", fallback: "Status and shipping, always clear."),
            accent: AppColors.accent(for: colorScheme), secondaryAccent: AppColors.accentMystic(for: colorScheme), marks: [.sky22]) {
            SkydownActionGroup {
                OrdersBadge(
                    text: orderCount == 1
                        ? AppLocalized.text("orders.hero.badge_order_one", fallback: "1 order")
                        : String(format: AppLocalized.text("orders.hero.badge_order_many", fallback: "%d orders"), orderCount),
                    colorScheme: colorScheme
                )
                OrdersBadge(
                    text: String(format: AppLocalized.text("orders.hero.badge_completed", fallback: "%d completed"), completedCount),
                    colorScheme: colorScheme
                )
                OrdersBadge(
                    text: String(format: AppLocalized.text("orders.hero.badge_open", fallback: "%d open"), max(orderCount - completedCount, 0)),
                    colorScheme: colorScheme
                )
            }
            Text(AppLocalized.text("orders.hero.loaded_scope", fallback: "Counts refer to loaded orders, not a payment confirmation."))
                .font(.caption).foregroundStyle(AppColors.secondaryText(for: colorScheme))
        }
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
                    .font(.caption.weight(.bold))
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
                Spacer(minLength: 0)
                SkydownBrandActionButton(
                    title: AppLocalized.text("orders.post_checkout.dismiss", fallback: "Got it"),
                    accent: AppColors.accent(for: colorScheme),
                    colorScheme: colorScheme,
                    role: .muted,
                    font: .caption.weight(.semibold),
                    cornerRadius: SkydownLayout.compactRadius,
                    verticalPadding: 6,
                    expandToFullWidth: false,
                    action: onDismiss
                )
            }

            Text(message)
                .font(.footnote.weight(.medium))
                .foregroundColor(AppColors.text(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)

            Text(AppLocalized.text("orders.post_checkout.verification_hint", fallback: "Returning from checkout does not confirm payment. Check the payment status shown on your order."))
                .font(.caption)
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
