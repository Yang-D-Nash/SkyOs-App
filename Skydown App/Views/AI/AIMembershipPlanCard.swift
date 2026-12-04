import SwiftUI

/// Price text comes from the storefront; this card does not initiate a purchase.
struct AIMembershipPlanCard: View {
    let title: String
    let detail: String
    let price: String?
    let colorScheme: ColorScheme
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        SkydownActionGroup(spacing: SkydownLayout.stackSpacingCompact) {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
                Text(title)
                    .font(AppTypography.cardTitle)
                    .accessibilityAddTraits(.isHeader)
                    .foregroundStyle(AppColors.text(for: colorScheme))
                Text(detail)
                    .font(.inter(.subheadline))
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
            if let price {
                Text(price)
                    .font(.inter(.subheadline).weight(.semibold))
                    .foregroundStyle(AppColors.text(for: colorScheme))
                    .multilineTextAlignment(typeSize.isAccessibilitySize ? .leading : .trailing)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(SkydownLayout.inlineSurfacePadding)
        .skydownPanelSurface(colorScheme: colorScheme, appearance: .quiet)
    }
}
