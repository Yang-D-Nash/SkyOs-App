import SwiftUI

/// Labeled internal navigation with native button semantics and restrained press feedback.
struct SkydownDestinationCard: View {
    let title: String
    let systemImage: String
    let tint: Color
    let colorScheme: ColorScheme
    var subtitle: String? = nil
    let action: () -> Void
    @Environment(\.colorSchemeContrast) private var contrast
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        let tokens = SkydownDestinationTokens(colorScheme: colorScheme, tint: tint,
                                              increasedContrast: contrast == .increased)
        Button {
            SkydownHaptics.selection()
            action()
        } label: {
            HStack(spacing: SkydownLayout.stackSpacingPill) {
                Image(systemName: systemImage)
                    .font(.title3.weight(.medium))
                    .foregroundStyle(tokens.icon)
                    .frame(width: SkydownLayout.destinationCardIconWidth)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(AppTypography.buttonLabel)
                        .foregroundStyle(tokens.foreground)
                        .fixedSize(horizontal: false, vertical: true)
                    if let subtitle, !subtitle.isEmpty {
                        Text(subtitle).font(.inter(.subheadline))
                            .foregroundStyle(tokens.supportingText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(tokens.supportingText)
                    .accessibilityHidden(true)
            }
            .padding(tokens.inset)
            .frame(maxWidth: .infinity, minHeight: tokens.minimumHeight, alignment: .leading)
            .background(tokens.background,
                        in: RoundedRectangle(cornerRadius: tokens.radius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: tokens.radius, style: .continuous)
                    .strokeBorder(tokens.border, lineWidth: tokens.borderWidth)
                    .allowsHitTesting(false)
            }
            .contentShape(RoundedRectangle(cornerRadius: tokens.radius, style: .continuous))
        }
        .buttonStyle(SkydownDestinationCardStyle())
        .opacity(isEnabled ? 1 : 0.5)
        .accessibilityLabel(title)
        .accessibilityHint(subtitle ?? "")
    }
}

private struct SkydownDestinationCardStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.85 : 1)
            .scaleEffect(!reduceMotion && configuration.isPressed ? 0.985 : 1)
            .animation(reduceMotion ? nil : SkydownMotion.pressInteraction, value: configuration.isPressed)
    }
}
