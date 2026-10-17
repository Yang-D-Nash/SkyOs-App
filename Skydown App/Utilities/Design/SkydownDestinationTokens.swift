import SwiftUI

/// Destination surfaces use the content layer, not a decorative glass layer.
struct SkydownDestinationTokens {
    let colorScheme: ColorScheme
    let tint: Color
    let increasedContrast: Bool

    var background: Color { AppColors.cardBackground(for: colorScheme) }
    var foreground: Color { AppColors.text(for: colorScheme) }
    var supportingText: Color { AppColors.secondaryText(for: colorScheme) }
    var icon: Color { increasedContrast ? foreground : tint }
    var border: Color { supportingText.opacity(increasedContrast ? 0.7 : 0.18) }
    var borderWidth: CGFloat { increasedContrast ? 2 : 1 }
    var radius: CGFloat { SkydownLayout.cardCornerRadius }
    var inset: CGFloat { SkydownLayout.cardPadding }
    var minimumHeight: CGFloat { max(44, SkydownLayout.destinationCardMinimumHeight) }
}
