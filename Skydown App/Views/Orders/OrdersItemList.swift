import SwiftUI

/// Stored customer line items only. No totals are inferred from missing amounts.
struct OrdersItemList: View {
    let items: [OrderItem]
    let colorScheme: ColorScheme
    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingComfortable) {
            ForEach(items) { item in
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
                    Text(item.name).font(AppTypography.listTitle).foregroundStyle(AppColors.text(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                    Text((["\(item.quantity) ×", item.size?.orderDetailValue(), item.color?.orderDetailValue()]
                        .compactMap { $0 }).joined(separator: " · "))
                        .font(AppTypography.bodyCaption).foregroundStyle(AppColors.secondaryText(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                    if let price = item.unitPrice {
                        OrderMetaBlock(label: AppLocalized.text("orders.scene.unit_price", fallback: "Unit price"),
                            value: price.formatted(.currency(code: "EUR")), colorScheme: colorScheme)
                    }
                    Divider().accessibilityHidden(true)
                }
            }
        }
        .accessibilityIdentifier("orders.card.items")
    }
}
