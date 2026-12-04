import SwiftUI

/// Premium-Audit 04.12.: Status ohne Kasten – Titel mit Symbol, darunter eine ruhige Zeile.
struct SettingsInlineStatusStrip: View {
    let icon: String
    let title: String
    let detail: String?
    let accent: Color
    let colorScheme: ColorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Label {
                Text(title).font(.inter(.subheadline).weight(.semibold))
                    .foregroundStyle(AppColors.text(for: colorScheme))
            } icon: {
                Image(systemName: icon).foregroundStyle(accent)
            }
            if let detail {
                Text(detail).font(.inter(.footnote))
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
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

    // Labels nie trennen („Zahlun-gen“): erst mit Symbol in einer Reihe, dann ohne Symbol, sonst untereinander.
    // Kapseln ohne Kontur (Premium-Audit 04.12.).
    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: SkydownLayout.stackSpacingMicro) { pills(showsIcon: true) }
            HStack(spacing: SkydownLayout.stackSpacingMicro) { pills(showsIcon: false) }
            VStack(spacing: SkydownLayout.stackSpacingMicro) { pills(showsIcon: true) }
        }
        .padding(.top, 2)
        .transition(
            accessibilityReduceMotion
                ? .opacity
                : .opacity.combined(with: .move(edge: .top))
        )
    }

    private func pills(showsIcon: Bool) -> some View {
        ForEach(Array(actions.enumerated()), id: \.offset) { _, item in
            Button(action: item.action) {
                HStack(spacing: SkydownLayout.stackSpacingDense) {
                    if showsIcon {
                        Image(systemName: item.systemImage).font(.caption2.weight(.bold))
                    }
                    Text(item.title)
                        .font(.inter(.subheadline).weight(.semibold))
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                }
                .foregroundColor(item.accent)
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity, minHeight: SkydownLayout.minimumTouchTarget)
                .background(Capsule(style: .continuous).fill(item.accent.opacity(colorScheme == .dark ? 0.16 : 0.12)))
            }
            .buttonStyle(.plain)
            .skydownInteractiveFeedback()
        }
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
