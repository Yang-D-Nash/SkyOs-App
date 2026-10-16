import SwiftUI

struct SettingsInlineStatusStrip: View {
    let icon: String
    let title: String
    let message: String
    let detail: String?
    let accent: Color
    let colorScheme: ColorScheme

    var body: some View {
        SkydownStatusCard(
            title: title, message: message, systemImage: icon,
            accent: accent, colorScheme: colorScheme,
            details: detail.map { [$0] } ?? []
        )
    }
}

struct SettingsUtilityAction {
    let title: String
    let systemImage: String
    let accent: Color
    let action: () -> Void
}

struct SettingsUtilityRow: View {
    @Environment(\.accessibilityReduceMotion) private var accessibilityReduceMotion
    let colorScheme: ColorScheme
    let actions: [SettingsUtilityAction]

    var body: some View {
        SkydownActionGroup {
            ForEach(Array(actions.enumerated()), id: \.offset) { _, item in
                Button(action: item.action) {
                    HStack(spacing: SkydownLayout.stackSpacingDense) {
                        Image(systemName: item.systemImage)
                            .font(.caption2.weight(.bold))
                        Text(item.title)
                            .font(.subheadline.weight(.semibold))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .foregroundColor(item.accent)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .frame(minHeight: SkydownLayout.minimumTouchTarget)
                    .background(
                        Capsule(style: .continuous)
                            .fill(item.accent.opacity(colorScheme == .dark ? 0.16 : 0.12))
                    )
                    .overlay(
                        Capsule(style: .continuous)
                            .stroke(item.accent.opacity(0.22), lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
                .skydownInteractiveFeedback()
            }
        }
        .padding(.top, 2)
        .transition(
            accessibilityReduceMotion
                ? .opacity
                : .opacity.combined(with: .move(edge: .top))
        )
    }
}

struct SettingsStatusCard: View {
    let style: ToastStyle
    let title: String
    let message: String
    let details: [String]
    let colorScheme: ColorScheme

    var body: some View {
        SkydownStatusCard(
            title: title, message: message, systemImage: style.icon,
            accent: style.color, colorScheme: colorScheme, details: details
        )
    }
}
