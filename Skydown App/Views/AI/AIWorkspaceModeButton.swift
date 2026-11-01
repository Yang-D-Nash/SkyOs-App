import SwiftUI

enum AIWorkspaceModeTokens {
    static let minimumHeight: CGFloat = 64
    static let radius: CGFloat = 16
    static let iconSize: CGFloat = 18
    static let gap: CGFloat = 8
    static let headerInset: CGFloat = 8
    static let inset: CGFloat = 12
    static let titleSize: CGFloat = 14.2
    static let subtitleSize: CGFloat = 12.2
}

/// Presentation only. Selection remains actionable for the optional guided tour.
struct AIWorkspaceModeButton: View {
    let title: String
    let subtitle: String
    let symbol: String
    let selected: Bool
    let accent: Color
    let colorScheme: ColorScheme
    var compact = false
    let onSelect: () -> Void
    @ScaledMetric(relativeTo: .subheadline) private var titleSize = AIWorkspaceModeTokens.titleSize
    @ScaledMetric(relativeTo: .caption) private var subtitleSize = AIWorkspaceModeTokens.subtitleSize

    var body: some View {
        let material = SkydownBrandActionMaterial(accent: accent,
            base: AppColors.secondaryBackground(for: colorScheme), colorScheme: colorScheme)
        Button(action: onSelect) {
            HStack(spacing: AIWorkspaceModeTokens.gap) {
                Image(systemName: selected ? "checkmark.circle.fill" : symbol)
                    .font(.system(size: AIWorkspaceModeTokens.iconSize))
                    .frame(width: AIWorkspaceModeTokens.iconSize).accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(.system(size: titleSize, weight: .semibold))
                    if !compact { Text(subtitle).font(.system(size: subtitleSize, weight: .medium))
                        .foregroundStyle(selected ? material.foreground : AppColors.secondaryText(for: colorScheme))
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(compact ? 8 : AIWorkspaceModeTokens.inset)
            .frame(maxWidth: .infinity, minHeight: compact ? 44 : AIWorkspaceModeTokens.minimumHeight)
            .foregroundStyle(selected ? material.foreground : AppColors.text(for: colorScheme))
            .background(selected ? material.surface : AppColors.secondaryBackground(for: colorScheme),
                in: RoundedRectangle(cornerRadius: AIWorkspaceModeTokens.radius))
            .overlay(RoundedRectangle(cornerRadius: AIWorkspaceModeTokens.radius)
                .strokeBorder(accent.opacity(selected ? 1 : 0.18), lineWidth: selected ? 2 : 1).allowsHitTesting(false))
            .contentShape(RoundedRectangle(cornerRadius: AIWorkspaceModeTokens.radius))
        }
        .buttonStyle(SkydownTactileButtonStyle())
        // Ink and its measured opaque surface switch together, not through low-contrast blends.
        .animation(nil, value: selected)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title + ". " + subtitle)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
