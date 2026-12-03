import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// Resolve translucent accents to one opaque sRGB material before measuring label contrast.
struct SkydownBrandActionMaterial {
    let surface: Color
    let foreground: Color

    init(accent: Color, base: Color, colorScheme: ColorScheme) {
        #if canImport(UIKit)
        let traits = UITraitCollection(userInterfaceStyle: colorScheme == .dark ? .dark : .light)
        if let front = Self.components(UIColor(accent), traits: traits),
           let back = Self.components(UIColor(base), traits: traits) {
            let alpha = min(1, max(0, front[3]))
            let rgb = (0..<3).map { min(1, max(0, front[$0] * alpha + back[$0] * (1 - alpha))) }
            surface = Color(.sRGB, red: rgb[0], green: rgb[1], blue: rgb[2], opacity: 1)
            foreground = SkydownActionTokens.labelUsesWhite(red: rgb[0], green: rgb[1], blue: rgb[2])
                ? .white : .black
            return
        }
        #endif
        // An unsupported color representation must not produce an unmeasured accent/label pair.
        surface = colorScheme == .dark ? .black : .white
        foreground = colorScheme == .dark ? .white : .black
    }

    #if canImport(UIKit)
    private static func components(_ color: UIColor, traits: UITraitCollection) -> [Double]? {
        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
              let rgb = color.resolvedColor(with: traits).cgColor.converted(
                to: space, intent: .relativeColorimetric, options: nil
              ),
              let components = rgb.components, components.count == 4 else { return nil }
        let result = components.map(Double.init)
        return result.allSatisfy(\.isFinite) ? result : nil
    }
    #endif
}

/// Native pressed state owns both the material response and its single press haptic.
struct SkydownBrandActionChrome: ButtonStyle {
    let phase: SkydownActionPhase
    let isPrimary: Bool
    let surface: Color
    let accent: Color
    let colorScheme: ColorScheme
    let cornerRadius: CGFloat

    func makeBody(configuration: Configuration) -> some View {
        ChromeBody(configuration: configuration, style: self)
    }

    private struct ChromeBody: View {
        let configuration: ButtonStyle.Configuration
        let style: SkydownBrandActionChrome
        @Environment(\.accessibilityReduceMotion) private var reduceMotion
        @Environment(\.isEnabled) private var isEnabled
        @State private var emittedPressHaptic = false

        private var pressed: Bool {
            isEnabled && style.phase.canActivate && configuration.isPressed
        }

        private var elevated: Bool {
            style.isPrimary && style.phase.preservesIntentAppearance
        }

        private var elevation: CGFloat {
            guard elevated else { return 0 }
            return pressed ? SkydownActionTokens.pressedElevation : SkydownActionTokens.restingElevation
        }

        var body: some View {
            let shape = RoundedRectangle(cornerRadius: style.cornerRadius, style: .continuous)
            let bordered = !style.isPrimary || !style.phase.preservesIntentAppearance
            configuration.label
                .background(shape.fill(style.surface))
                .overlay(shape.strokeBorder(
                    pressed ? Color.white.opacity(0.22) : style.accent.opacity(
                        style.phase.preservesIntentAppearance ? 0.14 : 0.10
                    ),
                    lineWidth: pressed || bordered ? 1 : 0
                ))
                .clipShape(shape)
                .shadow(color: elevated ? style.accent.opacity(style.colorScheme == .dark ? 0.20 : 0.12) : .clear,
                        radius: elevation, y: elevation * 0.5)
                .scaleEffect(pressed && !reduceMotion ? SkydownActionTokens.pressedScale : 1)
                .offset(y: pressed && !reduceMotion ? SkydownActionTokens.pressedTravel : 0)
                .animation(SkydownMotion.preferredPressResponse(pressed: pressed, accessibilityReduceMotion: reduceMotion),
                           value: pressed)
                .onChange(of: pressed) { _, value in
                    if value && !emittedPressHaptic {
                        emittedPressHaptic = true
                        #if canImport(UIKit)
                        SkydownHaptics.impact(.light)
                        #endif
                    } else if !value {
                        emittedPressHaptic = false
                    }
                }
        }
    }
}
