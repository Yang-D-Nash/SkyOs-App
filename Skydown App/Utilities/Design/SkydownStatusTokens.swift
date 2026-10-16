import SwiftUI

struct SkydownStatusTokens {
    let colorScheme: ColorScheme
    let accent: Color
    let increasedContrast: Bool

    var background: Color { AppColors.secondaryBackground(for: colorScheme) }
    var foreground: Color { AppColors.text(for: colorScheme) }
    var supportingText: Color { AppColors.secondaryText(for: colorScheme) }
    var border: Color { accent.opacity(increasedContrast ? 1 : 0.35) }
    var borderWidth: CGFloat { increasedContrast ? 2 : 1 }
    var radius: CGFloat { SkydownLayout.denseRadius }
    var inset: CGFloat { SkydownLayout.inlineSurfacePadding }
    var spacing: CGFloat { SkydownLayout.stackSpacingPill }
    var titleFont: Font { .subheadline.weight(.semibold) }
    var bodyFont: Font { .body }
    var detailFont: Font { .footnote }
}
