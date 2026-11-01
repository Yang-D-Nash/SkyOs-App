import SwiftUI

enum HomeCinemaFinishTokens {
    static let indicatorSize: CGFloat = 48
    static let iconSize: CGFloat = 18
    static let restingShadow: CGFloat = 8
    static let pressedShadow: CGFloat = 2
    static let restingOffset: CGFloat = 5
    static let pressedOffset: CGFloat = 1
    static let arrowTravel: CGFloat = 2
    static let bridgeHeight: CGFloat = 24
    static let titleShadow: CGFloat = 10
    static let pressSeconds: Double = 0.16
    static var pressAnimation: Animation { .timingCurve(0.17, 0.92, 0.26, 1, duration: pressSeconds) }
}

private struct HomeCinemaPressedKey: EnvironmentKey { static let defaultValue = false }
extension EnvironmentValues {
    var homeCinemaPressed: Bool {
        get { self[HomeCinemaPressedKey.self] }
        set { self[HomeCinemaPressedKey.self] = newValue }
    }
}

/// Native Button owns press, drag-off cancellation, keyboard and accessibility activation.
struct HomeCinemaActionStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.environment(\.homeCinemaPressed, configuration.isPressed)
    }
}

/// Portable glass-like finish, not a live blur or a claim of cross-platform Liquid Glass.
struct HomeCinemaActionIndicator: View {
    let colorScheme: ColorScheme
    @Environment(\.homeCinemaPressed) private var pressed
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    var body: some View {
        Image(systemName: "arrow.up.right")
            .font(.system(size: HomeCinemaFinishTokens.iconSize, weight: .semibold))
            .offset(x: reduceMotion || !pressed ? 0 : HomeCinemaFinishTokens.arrowTravel,
                    y: reduceMotion || !pressed ? 0 : -HomeCinemaFinishTokens.arrowTravel)
            .frame(width: HomeCinemaFinishTokens.indicatorSize, height: HomeCinemaFinishTokens.indicatorSize)
            .foregroundStyle(AppColors.text(for: colorScheme))
            .background {
                Circle().fill(AppColors.primaryBackground(for: colorScheme))
                    .overlay {
                        if !reduceTransparency {
                            Circle().fill(LinearGradient(colors: [.white.opacity(0.14), .white.opacity(0.02)],
                                startPoint: .topLeading, endPoint: .bottomTrailing))
                        }
                    }
                    .overlay(Circle().strokeBorder(AppColors.text(for: colorScheme).opacity(0.18), lineWidth: 1))
                    .shadow(color: .black.opacity(0.22),
                        radius: pressed ? HomeCinemaFinishTokens.pressedShadow : HomeCinemaFinishTokens.restingShadow,
                        y: pressed ? HomeCinemaFinishTokens.pressedOffset : HomeCinemaFinishTokens.restingOffset)
            }
            .animation(reduceMotion ? nil : HomeCinemaFinishTokens.pressAnimation, value: pressed)
            .accessibilityHidden(true)
    }
}

struct HomeCinemaPosterStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.environment(\.homeCinemaPressed, configuration.isPressed)
            .opacity(configuration.isPressed ? 0.98 : 1)
            .animation(reduceMotion ? nil : HomeCinemaFinishTokens.pressAnimation, value: configuration.isPressed)
    }
}
