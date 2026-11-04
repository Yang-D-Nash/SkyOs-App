import SwiftUI

/// A real destination: short purpose, directional affordance and native press response.
struct HomeDestinationButton: View {
    let title: String
    let detail: String
    let icon: String
    let id: String
    let colorScheme: ColorScheme
    let compact: Bool
    let action: () -> Void
    @ScaledMetric(relativeTo: .caption) private var detailRoom: CGFloat = 36

    var body: some View {
        Button(action: action) {
            let layout = compact ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10))
                : AnyLayout(HStackLayout(alignment: .center, spacing: 14))
            layout {
                Image(systemName: icon).font(.system(size: 20, weight: .medium))
                    .foregroundStyle(AppColors.accent(for: colorScheme)).accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(AppTypography.buttonLabel)
                    Text(detail).font(AppTypography.bodyCaption)
                        .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                        .frame(minHeight: compact ? detailRoom : 0, alignment: .topLeading)
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                if !compact {
                    Image(systemName: "arrow.up.right").font(.subheadline)
                        .foregroundStyle(AppColors.secondaryText(for: colorScheme)).accessibilityHidden(true)
                }
            }
            .foregroundStyle(AppColors.text(for: colorScheme))
            .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
            .padding(.vertical, 10)
            .overlay(alignment: .bottom) {
                Rectangle().fill(AppColors.secondaryText(for: colorScheme).opacity(0.18)).frame(height: 1)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(SkydownTactileButtonStyle())
        .accessibilityIdentifier("home.destination.\(id)")
    }
}
