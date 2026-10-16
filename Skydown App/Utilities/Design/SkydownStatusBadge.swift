import SwiftUI

/// Passive label by default. Navigation/action semantics exist only with a callback.
struct SkydownStatusBadge: View {
    let text: String
    let colorScheme: ColorScheme
    var onTap: (() -> Void)? = nil
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        if let onTap {
            Button(action: onTap) {
                label.frame(minHeight: SkydownLayout.minimumTouchTarget)
            }
            .buttonStyle(.plain)
            .skydownTactileAction()
        } else {
            label
        }
    }

    private var label: some View {
        let accent = AppColors.accentMystic(for: colorScheme)
        let tokens = SkydownStatusTokens(
            colorScheme: colorScheme, accent: accent, increasedContrast: contrast == .increased
        )
        return HStack(spacing: SkydownLayout.stackSpacingSubtle) {
            Text(text)
                .font(tokens.detailFont.weight(.semibold))
                .fixedSize(horizontal: false, vertical: true)
            if onTap != nil {
                Image(systemName: "arrow.right")
                    .font(tokens.detailFont)
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal, tokens.inset)
        .padding(.vertical, SkydownLayout.stackSpacingDense)
        .foregroundStyle(tokens.foreground)
        .background(tokens.background, in: Capsule())
        .overlay { Capsule().stroke(tokens.border, lineWidth: tokens.borderWidth) }
    }
}
