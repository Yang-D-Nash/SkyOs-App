import SwiftUI

/// Shared quiet/accessible surface roles, resolved from the existing palette.
struct SkydownPanelTokens {
    let colorScheme: ColorScheme
    let accent: Color
    let increasedContrast: Bool

    var background: Color { AppColors.cardBackground(for: colorScheme) }
    var border: Color { accent.opacity(increasedContrast ? 1 : 0.14) }
    var borderWidth: CGFloat { increasedContrast ? 2 : 1 }
    var sectionInset: CGFloat { SkydownLayout.panelPadding }
    var sectionRadius: CGFloat { SkydownLayout.elevatedPanelRadius }
}
