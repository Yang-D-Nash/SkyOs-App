import SwiftUI

struct SkydownDisclosureTokens {
    let colorScheme: ColorScheme
    var foreground: Color { AppColors.text(for: colorScheme) }
    var supportingText: Color { AppColors.secondaryText(for: colorScheme) }
    var accent: Color { AppColors.accent(for: colorScheme) }
    var radius: CGFloat { SkydownLayout.cardCornerRadius }
    var inset: CGFloat { SkydownLayout.cardPadding }
    var titleFont: Font { .headline }
    var summaryFont: Font { .subheadline }
    var headerMinimumHeight: CGFloat { SkydownLayout.minimumTouchTarget }
}
