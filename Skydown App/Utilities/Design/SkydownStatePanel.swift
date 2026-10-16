import SwiftUI

/// Presentation only: callers retain ownership of loading, errors and retry behavior.
struct SkydownStatePanel: View {
    let title: String
    let message: String
    let colorScheme: ColorScheme
    var systemImage = "info.circle"
    var isLoading = false
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil
    var secondaryActionTitle: String? = nil
    var secondaryAction: (() -> Void)? = nil
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 14))
        layout {
            Group {
                if isLoading {
                    ProgressView()
                        .accessibilityLabel(AppLocalized.text("common.loading", fallback: "Loading"))
                } else {
                    Image(systemName: systemImage)
                        .font(.title2)
                        .accessibilityHidden(true)
                }
            }
            .foregroundStyle(AppColors.accent(for: colorScheme))
            VStack(alignment: .leading, spacing: 10) {
                Text(title)
                    .font(AppTypography.sectionHeadline)
                    .fixedSize(horizontal: false, vertical: true)
                    .foregroundStyle(AppColors.text(for: colorScheme))
                    .accessibilityAddTraits(.isHeader)
                Text(message)
                    .font(AppTypography.body)
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                if let actionTitle, let action {
                    SkydownBrandActionButton(
                        title: actionTitle,
                        accent: AppColors.accent(for: colorScheme),
                        colorScheme: colorScheme,
                        role: .primary,
                        isEnabled: !isLoading,
                        action: action
                    )
                }
                if let secondaryActionTitle, let secondaryAction {
                    SkydownBrandActionButton(
                        title: secondaryActionTitle,
                        accent: AppColors.accentMystic(for: colorScheme),
                        colorScheme: colorScheme,
                        role: .muted,
                        isEnabled: !isLoading,
                        action: secondaryAction
                    )
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(SkydownLayout.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .skydownPanelSurface(colorScheme: colorScheme, cornerRadius: SkydownLayout.cardCornerRadius, appearance: .quiet)
    }
}
