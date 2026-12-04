import SwiftUI
import UIKit

/*
 Skydown graffiti type system (Android twin: ui/theme/Type.kt).

 Display faces only for large headlines, Inter for everything else:
  - displayLarge … headlineLarge  → Sedgwick Ave Display
  - headlineMedium … titleLarge   → Caveat Brush
  - every other slot              → Inter
  - AppTextStyles.spray / .marker → Rubik Spray Paint / Permanent Marker

 Rules (scripts/check_graffiti_typography.mjs):
  - every style scales with Dynamic Type (`relativeTo:`); display faces scale with `.largeTitle`, and their base
    sizes keep them ≥ 24 pt (spray ≥ 30 pt) even at the smallest Dynamic Type size (largeTitle × 0.91);
  - display line height 1.1–1.2 × size (iOS 26+, `skydownLineHeight`); earlier systems keep the face's own leading;
  - never for body copy, forms, prices or error messages; at most two display faces per screen;
  - large text wraps, it is never clipped (no `lineLimit(1)` on display styles).
 Faces are swapped in SkydownFonts.swift.
 */

/// Every Skydown text slot, mirroring Material 3 names so both platforms speak the same language.
enum AppTextStyle: String, CaseIterable, Identifiable {
    case displayLarge, displayMedium, displaySmall, headlineLarge
    case headlineMedium, headlineSmall, titleLarge
    case titleMedium, titleSmall, bodyLarge, bodyMedium, bodySmall, labelLarge, labelMedium, labelSmall
    case spray, marker

    var id: String { rawValue }

    struct Spec {
        let face: SkydownFonts.Face
        let size: CGFloat
        let relativeTo: Font.TextStyle
        /// Target line height as a multiple of the size (display faces only).
        let lineHeight: CGFloat?
        let tracking: CGFloat
    }

    var spec: Spec {
        switch self {
        case .displayLarge: return Spec(face: SkydownFonts.display, size: 57, relativeTo: .largeTitle, lineHeight: 1.12, tracking: 0)
        case .displayMedium: return Spec(face: SkydownFonts.display, size: 45, relativeTo: .largeTitle, lineHeight: 1.15, tracking: 0)
        case .displaySmall: return Spec(face: SkydownFonts.display, size: 36, relativeTo: .largeTitle, lineHeight: 1.17, tracking: 0)
        case .headlineLarge: return Spec(face: SkydownFonts.display, size: 40, relativeTo: .largeTitle, lineHeight: 1.15, tracking: 0)
        case .headlineMedium: return Spec(face: SkydownFonts.brush, size: 30, relativeTo: .largeTitle, lineHeight: 1.17, tracking: 0)
        case .headlineSmall: return Spec(face: SkydownFonts.brush, size: 27, relativeTo: .largeTitle, lineHeight: 1.15, tracking: 0)
        // iOS base is 2.5 pt above Android's 24 sp so the brush floor holds at the smallest Dynamic Type size.
        case .titleLarge: return Spec(face: SkydownFonts.brush, size: 26.5, relativeTo: .largeTitle, lineHeight: 1.17, tracking: 0)
        case .titleMedium: return Spec(face: SkydownFonts.interSemiBold, size: 16, relativeTo: .headline, lineHeight: nil, tracking: 0)
        case .titleSmall: return Spec(face: SkydownFonts.interMedium, size: 15, relativeTo: .subheadline, lineHeight: nil, tracking: 0)
        case .bodyLarge: return Spec(face: SkydownFonts.interRegular, size: 17, relativeTo: .body, lineHeight: nil, tracking: 0)
        case .bodyMedium: return Spec(face: SkydownFonts.interRegular, size: 15, relativeTo: .subheadline, lineHeight: nil, tracking: 0)
        case .bodySmall: return Spec(face: SkydownFonts.interMedium, size: 13.4, relativeTo: .footnote, lineHeight: nil, tracking: 0)
        case .labelLarge: return Spec(face: SkydownFonts.interSemiBold, size: 14.2, relativeTo: .subheadline, lineHeight: nil, tracking: 0.12)
        case .labelMedium: return Spec(face: SkydownFonts.interMedium, size: 11.5, relativeTo: .caption, lineHeight: nil, tracking: 0.18)
        case .labelSmall: return Spec(face: SkydownFonts.interSemiBold, size: 10.5, relativeTo: .caption2, lineHeight: nil, tracking: 0.32)
        case .spray: return Spec(face: SkydownFonts.spray, size: 38, relativeTo: .largeTitle, lineHeight: 1.15, tracking: 0)
        case .marker: return Spec(face: SkydownFonts.marker, size: 26.5, relativeTo: .largeTitle, lineHeight: 1.2, tracking: 0.4)
        }
    }

    var isDisplay: Bool { spec.lineHeight != nil }

    var font: Font { Font.skydownCustom(spec.face, size: spec.size, relativeTo: spec.relativeTo) }
}

/// Font accessors with the Material slot names (`AppTextStyles.displayLarge`, `.spray`, `.marker`, …).
enum AppTextStyles {
    static var displayLarge: Font { AppTextStyle.displayLarge.font }
    static var displayMedium: Font { AppTextStyle.displayMedium.font }
    static var displaySmall: Font { AppTextStyle.displaySmall.font }
    static var headlineLarge: Font { AppTextStyle.headlineLarge.font }
    static var headlineMedium: Font { AppTextStyle.headlineMedium.font }
    static var headlineSmall: Font { AppTextStyle.headlineSmall.font }
    static var titleLarge: Font { AppTextStyle.titleLarge.font }
    static var titleMedium: Font { AppTextStyle.titleMedium.font }
    static var titleSmall: Font { AppTextStyle.titleSmall.font }
    static var bodyLarge: Font { AppTextStyle.bodyLarge.font }
    static var bodyMedium: Font { AppTextStyle.bodyMedium.font }
    static var bodySmall: Font { AppTextStyle.bodySmall.font }
    static var labelLarge: Font { AppTextStyle.labelLarge.font }
    static var labelMedium: Font { AppTextStyle.labelMedium.font }
    static var labelSmall: Font { AppTextStyle.labelSmall.font }
    /// Rubik Spray Paint: hero and splash only.
    static var spray: Font { AppTextStyle.spray.font }
    /// Permanent Marker: badges and calls to action, short labels only.
    static var marker: Font { AppTextStyle.marker.font }
}

extension Font {
    /// A bundled face that follows Dynamic Type; falls back to the system face if the file is missing.
    static func skydownCustom(_ face: SkydownFonts.Face, size: CGFloat, relativeTo textStyle: Font.TextStyle) -> Font {
        guard UIFont(name: face.postScriptName, size: size) != nil else {
            return .system(textStyle, design: .default)
        }
        return .custom(face.postScriptName, size: size, relativeTo: textStyle)
    }

    /// Inter at the platform size of a semantic text style; replaces `.system(textStyle)` app-wide.
    static func inter(_ textStyle: Font.TextStyle) -> Font {
        let weight: Font.Weight = textStyle == .headline ? .semibold : .regular
        return inter(size: SkydownInterMetrics.defaultSize(for: textStyle), weight: weight, relativeTo: textStyle)
    }

    /// Inter at a fixed size for decorative glyphs inside fixed-size shapes (avatar initials) only.
    static func inter(fixedSize size: CGFloat, weight: Font.Weight = .regular) -> Font {
        let face = SkydownInterMetrics.face(for: weight)
        guard UIFont(name: face.postScriptName, size: size) != nil else { return .system(size: size, weight: weight) }
        return .custom(face.postScriptName, fixedSize: size)
    }

    /// Inter at an explicit base size that still scales with Dynamic Type through `relativeTo`.
    static func inter(size: CGFloat, weight: Font.Weight = .regular, relativeTo textStyle: Font.TextStyle = .body) -> Font {
        skydownCustom(SkydownInterMetrics.face(for: weight), size: size, relativeTo: textStyle)
    }
}

/// Maps weights and text styles onto the three bundled Inter cuts (Regular, Medium, SemiBold).
enum SkydownInterMetrics {
    static func face(for weight: Font.Weight) -> SkydownFonts.Face {
        switch weight {
        case .medium: return SkydownFonts.interMedium
        case .semibold, .bold, .heavy, .black: return SkydownFonts.interSemiBold
        default: return SkydownFonts.interRegular
        }
    }

    static func uiFace(for weight: UIFont.Weight) -> SkydownFonts.Face {
        switch weight {
        case .medium: return SkydownFonts.interMedium
        case .semibold, .bold, .heavy, .black: return SkydownFonts.interSemiBold
        default: return SkydownFonts.interRegular
        }
    }

    /// iOS default (Large) point sizes of the semantic text styles.
    static func defaultSize(for textStyle: Font.TextStyle) -> CGFloat {
        switch textStyle {
        case .largeTitle: return 34
        case .title: return 28
        case .title2: return 22
        case .title3: return 20
        case .headline: return 17
        case .subheadline: return 15
        case .callout: return 16
        case .footnote: return 13
        case .caption: return 12
        case .caption2: return 11
        default: return 17
        }
    }

    /// Inter as a UIKit font scaled with Dynamic Type (navigation and tab bars).
    static func uiFont(size: CGFloat, weight: UIFont.Weight, textStyle: UIFont.TextStyle) -> UIFont {
        let base = UIFont(name: uiFace(for: weight).postScriptName, size: size) ?? .systemFont(ofSize: size, weight: weight)
        return UIFontMetrics(forTextStyle: textStyle).scaledFont(for: base)
    }
}

/// Natural (hhea) line heights of the faces, used to reach a target leading with CoreText's multiple.
private enum SkydownNaturalLineHeight {
    static func ratio(for face: SkydownFonts.Face) -> CGFloat {
        switch face.postScriptName {
        case SkydownFonts.display.postScriptName: return 1.249
        case SkydownFonts.spray.postScriptName: return 1.185
        case SkydownFonts.brush.postScriptName: return 1.26
        case SkydownFonts.marker.postScriptName: return 1.457
        default: return 1.21
        }
    }
}

/// Which display face a `skydownLineHeight` call tightens.
enum SkydownDisplayFace {
    case display, spray, brush, marker

    fileprivate var face: SkydownFonts.Face {
        switch self {
        case .display: return SkydownFonts.display
        case .spray: return SkydownFonts.spray
        case .brush: return SkydownFonts.brush
        case .marker: return SkydownFonts.marker
        }
    }
}

extension View {
    /// Applies a slot: font, tracking and (iOS 26+) the display line height.
    func appTextStyle(_ style: AppTextStyle) -> some View {
        modifier(SkydownLineHeightModifier(face: style.spec.face, target: style.spec.lineHeight))
            .font(style.font)
            .tracking(style.spec.tracking)
    }

    /// Display leading (default 1.15 × size) for a display face set through `AppTypography`.
    func skydownLineHeight(_ face: SkydownDisplayFace, _ target: CGFloat = 1.15) -> some View {
        modifier(SkydownLineHeightModifier(face: face.face, target: target))
    }
}

private struct SkydownLineHeightModifier: ViewModifier {
    let face: SkydownFonts.Face
    let target: CGFloat?

    func body(content: Content) -> some View {
        if #available(iOS 26.0, *), let target {
            let clamped = min(max(target, SkydownFonts.displayLineHeight.lowerBound), SkydownFonts.displayLineHeight.upperBound)
            content.lineHeight(.multiple(factor: clamped / SkydownNaturalLineHeight.ratio(for: face)))
        } else {
            content
        }
    }
}
