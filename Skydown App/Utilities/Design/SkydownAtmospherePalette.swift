import SwiftUI

/// Decorative room identities, deliberately separate from success/error feedback.
/// HEX values and normalized geometry match Android `SkydownAtmospherePalette.kt`.
enum SkydownAtmosphereWorld: Equatable, Hashable {
    case home, music, video, shop, intelligence, administration, connection, identity

    func palette(for colorScheme: ColorScheme) -> SkydownAtmospherePalette {
        let dark = colorScheme == .dark
        switch self {
        case .home:
            return dark
                ? .init(0x0C1119, 0x1C2B40, 0x070A10, 0x236FFF, 0xBF9A6F)
                : .init(0xE8EAF0, 0xF7F7F5, 0xDBDFE6, 0x2C66B5, 0xB79A7F)
        case .music:
            return dark
                ? .init(0x111018, 0x2B2435, 0x090A0F, 0x753CFF, 0xA68AA4)
                : .init(0xE9E6EC, 0xF8F6F8, 0xDDD8E3, 0x6A50B7, 0x9A7C96)
        case .video:
            return dark
                ? .init(0x191211, 0x382925, 0x0D0B0B, 0xE46B37, 0xA58279)
                : .init(0xEFE9E4, 0xFAF7F4, 0xE3DCD5, 0xAB593B, 0x977D77)
        case .shop:
            return dark
                ? .init(0x191711, 0x332D20, 0x0D0C09, 0xE5A32A, 0xA89570)
                : .init(0xEFECE5, 0xFAF8F2, 0xE2DDD0, 0xAD7E2D, 0x94856B)
        case .intelligence:
            return dark
                ? .init(0x0E171B, 0x233239, 0x080D10, 0x00A9AF, 0x8B9FA9)
                : .init(0xE7EDEE, 0xF7FAF9, 0xD6E0E2, 0x267F88, 0x7B929C)
        case .administration:
            return dark
                ? .init(0x121820, 0x29333D, 0x0A1017, 0x6D8BA6, 0x8B99AB)
                : .init(0xE8ECF0, 0xF7F8FA, 0xDCE2E8, 0x607D98, 0x7C8899)
        case .connection:
            return dark
                ? .init(0x101A17, 0x25382F, 0x090F0C, 0x22C998, 0x8DA69D)
                : .init(0xE8EFEB, 0xF7FAF7, 0xD8E1DB, 0x267A5E, 0x7B9587)
        case .identity:
            return dark
                ? .init(0x1A141B, 0x352A34, 0x0E0B10, 0xC45D9A, 0xA397AB)
                : .init(0xEEE8EC, 0xFBF7FA, 0xE0D8DE, 0x985575, 0x8F818E)
        }
    }

    var roomGeometry: SkydownAtmosphereGeometry {
        switch self {
        case .home: return .init(0.16, 0.20, 0.90, 0.42, 1.02, 0.74, 0.43)
        case .music: return .init(0.91, 0.12, 0.08, 0.48, 0.82, 0.62, 0.57)
        case .video: return .init(0.10, 0.10, 0.94, 0.39, 0.88, 0.64, 0.46)
        case .shop: return .init(0.48, 0.10, 0.08, 0.60, 0.90, 0.70, 0.64)
        case .intelligence: return .init(0.74, 0.24, 0.08, 0.56, 0.68, 0.62, 0.50)
        case .administration: return .init(0.38, 0.12, 0.94, 0.48, 1.08, 0.78, 0.60)
        case .connection: return .init(0.12, 0.26, 0.90, 0.50, 0.76, 0.72, 0.54)
        case .identity: return .init(0.66, 0.14, 0.10, 0.54, 0.84, 0.68, 0.62)
        }
    }

    var lightIntensity: Double { self == .administration ? 0.62 : 1 }
}

struct SkydownAtmospherePalette {
    let top: Color
    let middle: Color
    let floor: Color
    let key: Color
    let rim: Color

    init(_ top: UInt32, _ middle: UInt32, _ floor: UInt32, _ key: UInt32, _ rim: UInt32) {
        func color(_ hex: UInt32) -> Color {
            Color(red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255)
        }
        self.top = color(top)
        self.middle = color(middle)
        self.floor = color(floor)
        self.key = color(key)
        self.rim = color(rim)
    }
}

struct SkydownAtmosphereGeometry {
    let keySource: UnitPoint
    let rimSource: UnitPoint
    let keySpread: CGFloat
    let rimSpread: CGFloat
    let horizon: CGFloat

    init(_ keyX: CGFloat, _ keyY: CGFloat, _ rimX: CGFloat, _ rimY: CGFloat,
         _ keySpread: CGFloat, _ rimSpread: CGFloat, _ horizon: CGFloat) {
        keySource = UnitPoint(x: keyX, y: keyY)
        rimSource = UnitPoint(x: rimX, y: rimY)
        self.keySpread = keySpread
        self.rimSpread = rimSpread
        self.horizon = horizon
    }
}

/// Shared field strengths; the opaque three-plane base carries the room's identity.
enum SkydownAtmosphereLighting {
    static let darkKeyAlpha = 0.36
    static let lightKeyAlpha = 0.34
    static let darkRimAlpha = 0.20
    static let lightRimAlpha = 0.16
    static let darkArchitectureAlpha = 0.04
    static let lightArchitectureAlpha = 0.05
    static let darkHorizonAlpha = 0.14
    static let lightHorizonAlpha = 0.14
    static let darkForegroundAlpha = 0.58
    static let lightForegroundAlpha = 0.32
    static let horizonBandFraction: CGFloat = 0.14
    /// Seitliche Perspektivlinien aus (Owner 03.12. „keine Kanten in der App“).
    static let darkPerspectiveAlpha = 0.0
    static let lightPerspectiveAlpha = 0.0
}
