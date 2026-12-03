import SwiftUI

/// Shared quiet/accessible surface roles, resolved from the existing palette.
struct SkydownPanelTokens {
    let colorScheme: ColorScheme
    let accent: Color
    let increasedContrast: Bool

    var background: Color { AppColors.cardBackground(for: colorScheme) }
    /// Clean edge: a neutral hairline, not a brand-coloured outline (design 03.12.). Increased contrast stays strong.
    var border: Color {
        increasedContrast ? AppColors.text(for: colorScheme)
            : AppColors.text(for: colorScheme).opacity(colorScheme == .dark ? 0.10 : 0.08)
    }
    var borderWidth: CGFloat { increasedContrast ? 2 : 1 }
    var sectionInset: CGFloat { SkydownLayout.panelPadding }
    var sectionRadius: CGFloat { SkydownLayout.elevatedPanelRadius }
}
