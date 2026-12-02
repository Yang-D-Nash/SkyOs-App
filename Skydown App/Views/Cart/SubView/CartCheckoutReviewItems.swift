import SwiftUI

/// Bounded read-only presentation. Page changes never mutate the reviewed cart.
struct CartCheckoutReviewItems: View {
    let items: [CartItem]
    let colorScheme: ColorScheme
    @State private var page = 0
    private let pageSize = 3
    private var pageCount: Int { max(1, (items.count + pageSize - 1) / pageSize) }
    private var currentPage: Int { min(max(0, page), pageCount - 1) }
    private var summaryItems: [CartItem] { Array(items.dropFirst(currentPage * pageSize).prefix(pageSize)) }

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
            Text(String(format: AppLocalized.text("cart.review.counts", fallback: "%d items · %d units"),
                items.count, items.reduce(0) { $0 + $1.quantity }))
                .font(AppTypography.bodyCaption).foregroundStyle(AppColors.secondaryText(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
            ForEach(summaryItems) { line in
                let color = line.color?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
                    Text(line.item.name).font(AppTypography.listTitle)
                        .foregroundStyle(AppColors.text(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                    Text(String(format: AppLocalized.text("cart.review.variant", fallback: "%d × · Size %@"), line.quantity, line.size)
                        + (color.isEmpty ? "" : " · " + color))
                        .font(AppTypography.bodyCaption).foregroundStyle(AppColors.secondaryText(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                    Text((line.effectiveUnitPrice * Double(line.quantity)).formatted(.currency(code: "EUR")))
                        .font(AppTypography.primaryAction).monospacedDigit()
                        .foregroundStyle(AppColors.accent(for: colorScheme))
                }
                Divider().accessibilityHidden(true)
            }
            if pageCount > 1 { SkydownPageControls(page: $page, pageCount: pageCount) }
        }
        .onChange(of: items.map(\.id)) { page = 0 }
        .accessibilityIdentifier("cart.checkout.review.items")
    }
}
