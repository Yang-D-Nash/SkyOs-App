import SwiftUI

/// Segment der Bereichswahl (Premium-Audit 04.12.): Text statt Kachel, Auswahl als Akzent-Kapsel, kein Rahmen
/// außer bei erhöhtem Kontrast. Android: `SettingsAreaButton.kt`.
enum SettingsAreaTokens {
    static let minimumHeight: CGFloat = 44
    static let inset: CGFloat = 12
    static let gap: CGFloat = 4
    static let radius: CGFloat = 22
    static let selectedTint = 0.16
}

struct SettingsAreaButton: View {
    let title: String
    let selected: Bool
    let scheme: ColorScheme
    let onSelect: () -> Void
    @Environment(\.colorSchemeContrast) private var contrast
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button {
            withAnimation(reduceMotion ? nil : .spring(response: 0.32, dampingFraction: 0.86)) { onSelect() }
        } label: {
            Text(title)
                .font(.inter(.subheadline).weight(selected ? .semibold : .medium))
                .lineLimit(1)
                .minimumScaleFactor(0.85)
                .padding(.horizontal, SettingsAreaTokens.inset)
                .frame(maxWidth: .infinity, minHeight: SettingsAreaTokens.minimumHeight)
                .foregroundStyle(selected ? AppColors.text(for: scheme) : AppColors.secondaryText(for: scheme))
                .background {
                    Capsule().fill(AppColors.accent(for: scheme).opacity(selected ? SettingsAreaTokens.selectedTint : 0))
                }
                .overlay(Capsule()
                    .strokeBorder(AppColors.accent(for: scheme).opacity(contrast == .increased && selected ? 1 : 0), lineWidth: 2)
                    .allowsHitTesting(false))
                .contentShape(Capsule())
        }
        .buttonStyle(SkydownTactileButtonStyle())
        .accessibilityLabel(title)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
