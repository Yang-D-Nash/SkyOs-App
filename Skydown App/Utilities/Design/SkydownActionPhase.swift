import Foundation

/// Presentation only: an operation remains recognizable while its owner reports it busy.
/// This never authorizes a request or replaces feature/server idempotency.
enum SkydownActionPhase: Equatable {
    case ready, busy, unavailable

    init(isEnabled: Bool, isLoading: Bool) {
        self = isLoading ? .busy : (isEnabled ? .ready : .unavailable)
    }

    var canActivate: Bool { self == .ready }
    var preservesIntentAppearance: Bool { self != .unavailable }
}

enum SkydownActionTokens {
    static let minimumTarget: CGFloat = 48
    static let indicatorSize: CGFloat = 20
    static let contentSpacing: CGFloat = 8
    static let horizontalPadding: CGFloat = 14
    static let cornerRadius: CGFloat = 22
    static let standardVerticalPadding: CGFloat = 14
    static let pressedScale: CGFloat = 0.965
    static let pressedTravel: CGFloat = 0.8
    static let pressedOpacity: Double = 0.82
    /// Sichtbarer Druck-Zustand: das Element leuchtet unter dem Finger auf (dunkel) bzw. dunkelt leicht ab (hell).
    /// Nicht für Marken-CTAs, deren gemessene Füllfarbe unverändert bleibt. Android: `pressedLightDark/Light`.
    static let pressedLightDark: Double = 0.10
    static let pressedLightLight: Double = -0.05
    static let restingElevation: CGFloat = 6
    static let pressedElevation: CGFloat = 1

    /// Maximum sRGB contrast for an opaque button fill; the label uses actual white or black.
    static func labelUsesWhite(red: Double, green: Double, blue: Double) -> Bool {
        func linear(_ component: Double) -> Double {
            let value = component.isFinite ? min(1, max(0, component)) : 0
            return value <= 0.04045 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
        }
        let luminance = 0.2126 * linear(red) + 0.7152 * linear(green) + 0.0722 * linear(blue)
        return 1.05 / (luminance + 0.05) > (luminance + 0.05) / 0.05
    }
}
