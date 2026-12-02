import SwiftUI

/// Read-only facts. Completion never substitutes for a payment or shipping status.
struct OrdersOrderSummary: View {
    let title: String
    let date: Date
    let total: Double?
    let quantity: Int
    let completed: Bool
    let payment: String?
    let shipping: String?
    let colorScheme: ColorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
            Text(title).font(AppTypography.sectionHeadline).foregroundStyle(AppColors.text(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
            Text(date.formatted(date: .abbreviated, time: .omitted) + " · "
                + String(format: AppLocalized.text("orders.scene.quantity", fallback: "%d items"), quantity))
                .font(AppTypography.bodyCaption).foregroundStyle(AppColors.secondaryText(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
            if completed { OrdersBadge(text: AppLocalized.text("orders.scene.completed", fallback: "Completed"), colorScheme: colorScheme) }
            if let total, total.isFinite {
                Text(total.formatted(.currency(code: "EUR"))).font(AppTypography.primaryAction).monospacedDigit()
                    .foregroundStyle(AppColors.accent(for: colorScheme))
            } else {
                Text(AppLocalized.text("orders.scene.amount_unknown", fallback: "Amount not provided"))
                    .font(AppTypography.bodyCaption).foregroundStyle(AppColors.secondaryText(for: colorScheme))
            }
            OrderMetaBlock(label: AppLocalized.text("orders.scene.payment", fallback: "Payment"),
                value: payment ?? AppLocalized.text("orders.scene.unknown", fallback: "Not provided"), colorScheme: colorScheme)
            OrderMetaBlock(label: AppLocalized.text("orders.scene.shipping", fallback: "Shipping"),
                value: shipping ?? AppLocalized.text("orders.scene.unknown", fallback: "Not provided"), colorScheme: colorScheme)
        }
        .accessibilityIdentifier("orders.card.summary")
    }
}
