import SwiftUI

/// Supplied recovery copy only. Decoration cannot imply a confirmed payment or restart a request.
struct CartRecoveryHeader: View {
    let title: String
    let message: String
    let hint: String?
    let busy: Bool
    let colorScheme: ColorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
            HStack(alignment: .top, spacing: SkydownLayout.stackSpacingCompact) {
                Group {
                    if busy {
                        SkydownLottieAccent(kind: .pending, tint: AppColors.accent(for: colorScheme), active: busy)
                    } else {
                        Image(systemName: "clock.arrow.circlepath").foregroundStyle(AppColors.accent(for: colorScheme))
                    }
                }
                .frame(width: SkydownActionTokens.indicatorSize, height: SkydownActionTokens.indicatorSize)
                .accessibilityHidden(true)
                Text(title).font(AppTypography.sectionHeadline)
                    .foregroundStyle(AppColors.text(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
            }
            Text(message).font(AppTypography.body).foregroundStyle(AppColors.text(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
            if let hint, !hint.isEmpty {
                Text(hint).font(AppTypography.bodyCaption).foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
