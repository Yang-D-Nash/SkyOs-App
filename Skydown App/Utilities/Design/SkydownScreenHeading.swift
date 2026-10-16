import SwiftUI

/// Editorial hierarchy shared by secondary screens; no navigation or feature state.
struct SkydownScreenHeading: View {
    let title: String
    let colorScheme: ColorScheme
    var subtitle: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
            Rectangle()
                .fill(AppColors.accent(for: colorScheme))
                .frame(width: 32, height: 3)
                .accessibilityHidden(true)
            Text(title)
                .font(AppTypography.sectionTitle)
                .foregroundStyle(AppColors.text(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if let subtitle, !subtitle.isEmpty {
                Text(subtitle)
                    .font(AppTypography.body)
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
