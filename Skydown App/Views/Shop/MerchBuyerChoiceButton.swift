import SwiftUI

enum MerchBuyerChoiceTokens {
    static let minimumWidth: CGFloat = 96
    /// Lange Farbnamen („Charcoal Grey“) bekommen breitere Spalten statt Silbentrennung.
    static let wideMinimumWidth: CGFloat = 160
    static let wideOptionCharacters = 6
    static let minimumHeight: CGFloat = 48
    static let radius: CGFloat = 12
    static let gap: CGFloat = 8
    static let inset: CGFloat = 10
    static let iconSize: CGFloat = 16
    static let selectedTint = 0.16
    static let idleTint = 0.08
    static let selectedBorder = 0.60
    static let idleBorder = 0.0 // Ruhezustand ohne Rahmen; Auswahl zeigt die Kontur.
    static let duration = 0.16
}

/// A named, real catalog option. Never guesses a swatch or authorizes a purchase.
struct MerchBuyerChoiceButton: View {
    let title: String
    let option: String
    let selected: Bool
    let colorScheme: ColorScheme
    let onSelect: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorSchemeContrast) private var contrast
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Button { if !selected { onSelect() } } label: {
            HStack(spacing: MerchBuyerChoiceTokens.gap) {
                Text(option).lineLimit(typeSize.isAccessibilitySize ? nil : 1).minimumScaleFactor(0.85)
                Image(systemName: "checkmark")
                    .font(.system(size: MerchBuyerChoiceTokens.iconSize, weight: .semibold))
                    .frame(width: MerchBuyerChoiceTokens.iconSize)
                    .scaleEffect(selected || reduceMotion ? 1 : 0.72)
                    .opacity(selected ? 1 : 0)
                    .accessibilityHidden(true)
            }
            .font(AppTypography.buttonLabel)
            .padding(.horizontal, MerchBuyerChoiceTokens.inset)
            .frame(maxWidth: .infinity, minHeight: MerchBuyerChoiceTokens.minimumHeight)
            .foregroundStyle(AppColors.text(for: colorScheme))
            .background(AppColors.accent(for: colorScheme).opacity(selected ? MerchBuyerChoiceTokens.selectedTint : MerchBuyerChoiceTokens.idleTint),
                in: RoundedRectangle(cornerRadius: MerchBuyerChoiceTokens.radius))
            .overlay(RoundedRectangle(cornerRadius: MerchBuyerChoiceTokens.radius).stroke(
                AppColors.accent(for: colorScheme).opacity(contrast == .increased ? 1 : selected ? MerchBuyerChoiceTokens.selectedBorder : MerchBuyerChoiceTokens.idleBorder),
                lineWidth: selected || contrast == .increased ? 2 : 1).allowsHitTesting(false))
            .contentShape(Rectangle())
        }
        .buttonStyle(SkydownTactileButtonStyle())
        .animation(reduceMotion ? nil : .easeOut(duration: MerchBuyerChoiceTokens.duration), value: selected)
        .accessibilityLabel(title + ": " + option)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
