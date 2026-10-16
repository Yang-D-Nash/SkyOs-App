import SwiftUI

struct SkydownPremiumToggleStyle: ToggleStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let colorScheme: ColorScheme
    var accent: Color? = nil

    func makeBody(configuration: Configuration) -> some View {
        let tokens = SkydownToggleTokens()
        return Button {
            SkydownHaptics.selection()
            withAnimation(reduceMotion ? nil : SkydownMotion.microInteraction) {
                configuration.isOn.toggle()
            }
        } label: {
            HStack(spacing: SkydownLayout.stackSpacingCompact) {
                configuration.label
                    .foregroundColor(AppColors.text(for: colorScheme))

                Spacer(minLength: SkydownLayout.stackSpacingPill)

                ZStack(alignment: configuration.isOn ? .trailing : .leading) {
                    Capsule(style: .continuous)
                        .fill(trackColor(isOn: configuration.isOn))
                        .overlay(
                            Capsule(style: .continuous)
                                .stroke(activeAccent.opacity(configuration.isOn ? 0.32 : 0.16), lineWidth: 1)
                        )
                        .shadow(
                            color: configuration.isOn ? activeAccent.opacity(0.18) : .clear,
                            radius: 10,
                            y: 4
                        )

                    Circle()
                        .fill(configuration.isOn ? AppColors.primaryBackground(for: colorScheme) : AppColors.text(for: colorScheme).opacity(0.88))
                        .frame(width: tokens.thumbSize, height: tokens.thumbSize)
                        .padding(tokens.thumbInset)
                }
                .frame(width: tokens.trackWidth, height: tokens.trackHeight)
                .accessibilityHidden(true)
            }
            .frame(minWidth: tokens.minimumHeight, minHeight: tokens.minimumHeight)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityRepresentation {
            Toggle(isOn: configuration.$isOn) { configuration.label }
                .toggleStyle(.switch)
        }
    }

    private var activeAccent: Color {
        accent ?? AppColors.accent(for: colorScheme)
    }

    private func trackColor(isOn: Bool) -> Color {
        if isOn {
            return activeAccent.opacity(colorScheme == .dark ? 0.86 : 0.78)
        }
        return AppColors.secondaryBackground(for: colorScheme).opacity(colorScheme == .dark ? 0.74 : 0.58)
    }
}
