import SwiftUI

struct SkydownFieldTokens {
    let colorScheme: ColorScheme
    let isFocused: Bool
    let hasError: Bool
    let increasedContrast: Bool
    var accent: Color? = nil

    var background: Color { AppColors.secondaryBackground(for: colorScheme) }
    var border: Color {
        if hasError { return AppColors.error(for: colorScheme) }
        return (accent ?? AppColors.accent(for: colorScheme)).opacity(isFocused || increasedContrast ? 1 : 0.14)
    }
    var borderWidth: CGFloat { isFocused || hasError || increasedContrast ? 2 : 1 }
    var radius: CGFloat { SkydownLayout.denseRadius }
    var horizontalInset: CGFloat { SkydownLayout.stackSpacingRelaxed }
    var verticalInset: CGFloat { SkydownLayout.stackSpacingRelaxed }
    var bodyFont: Font { .body }
    var errorFont: Font { .footnote }
    var disabledOpacity: Double { 0.6 }
}
