import SwiftUI

struct SkydownDisclosureTokens {
    let colorScheme: ColorScheme
    var foreground: Color { AppColors.text(for: colorScheme) }
    var supportingText: Color { AppColors.secondaryText(for: colorScheme) }
    var accent: Color { AppColors.accent(for: colorScheme) }
    var radius: CGFloat { SkydownLayout.cardCornerRadius }
    var inset: CGFloat { SkydownLayout.cardPadding }
    /// SKYDOWN Deep: disclosure headers read like a camera slate, not a filled card.
    var titleFont: Font { AppTypography.heroEyebrow }
    var titleTracking: CGFloat { 2.4 }
    var hairline: Color { AppColors.text(for: colorScheme).opacity(0.14) }
    var summaryFont: Font { .subheadline }
    var headerMinimumHeight: CGFloat { SkydownLayout.minimumTouchTarget }
    /// Feste Symbolbreite: Titel aller gestapelten Zeilen beginnen auf derselben Kante.
    static let iconWidth: CGFloat = 24
}
