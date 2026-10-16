import SwiftUI

/// Component roles resolve through the existing brand palette and layout system.
struct SkydownChoiceTokens {
    let colorScheme: ColorScheme
    let isSelected: Bool
    let increasedContrast: Bool

    var background: Color {
        isSelected ? AppColors.accent(for: colorScheme) : AppColors.secondaryBackground(for: colorScheme)
    }
    var foreground: Color { isSelected ? .white : AppColors.text(for: colorScheme) }
    var supportingText: Color {
        isSelected ? .white : AppColors.secondaryText(for: colorScheme)
    }
    var border: Color {
        AppColors.accent(for: colorScheme).opacity(isSelected || increasedContrast ? 1 : 0.18)
    }
    var borderWidth: CGFloat { increasedContrast ? 2 : 1 }
    var radius: CGFloat { SkydownLayout.messageBubbleRadius }
    var horizontalInset: CGFloat { SkydownLayout.stackSpacingRelaxed }
    var verticalInset: CGFloat { SkydownLayout.inlineSurfacePadding }
    var minimumHeight: CGFloat { SkydownLayout.minimumTouchTarget }
    var titleFont: Font { .headline }
    var supportingFont: Font { .caption }
}
