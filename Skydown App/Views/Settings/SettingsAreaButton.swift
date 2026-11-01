import SwiftUI

enum SettingsAreaTokens {
    static let minimumWidth: CGFloat = 145
    static let minimumHeight: CGFloat = 56
    static let iconSize: CGFloat = 20
    static let checkSize: CGFloat = 18
    static let inset: CGFloat = 12
    static let gap: CGFloat = 8
    static let radius: CGFloat = 16
    static let selectedTint = 0.08
}

struct SettingsAreaButton: View {
    let title: String
    let symbol: String
    let selected: Bool
    let scheme: ColorScheme
    let onSelect: () -> Void
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: SettingsAreaTokens.gap) {
                Image(systemName: symbol).font(.system(size: SettingsAreaTokens.iconSize))
                    .frame(width: SettingsAreaTokens.iconSize).accessibilityHidden(true)
                Text(title).font(.subheadline.weight(.semibold)).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                if selected { Image(systemName: "checkmark").font(.system(size: SettingsAreaTokens.checkSize))
                    .accessibilityHidden(true) }
            }
            .padding(SettingsAreaTokens.inset)
            .frame(maxWidth: .infinity, minHeight: SettingsAreaTokens.minimumHeight, alignment: .leading)
            .foregroundStyle(AppColors.text(for: scheme))
            .background {
                RoundedRectangle(cornerRadius: SettingsAreaTokens.radius).fill(AppColors.cardBackground(for: scheme))
                    .overlay(RoundedRectangle(cornerRadius: SettingsAreaTokens.radius)
                        .fill(AppColors.accent(for: scheme).opacity(selected ? SettingsAreaTokens.selectedTint : 0)))
            }
            .overlay(RoundedRectangle(cornerRadius: SettingsAreaTokens.radius)
                .strokeBorder(AppColors.accent(for: scheme).opacity(contrast == .increased ? 1 : selected ? 0.6 : 0.12),
                    lineWidth: selected || contrast == .increased ? 2 : 1).allowsHitTesting(false))
            .contentShape(RoundedRectangle(cornerRadius: SettingsAreaTokens.radius))
        }
        .buttonStyle(SkydownTactileButtonStyle())
        .accessibilityLabel(title)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
