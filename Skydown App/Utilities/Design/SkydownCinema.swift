import SwiftUI

/// Photographic stages, not a simulated 3D scene. Keep numeric values aligned with Compose.
enum SkydownCinemaTokens {
    static let imageBreathingRoom: CGFloat = 72
    static let accessibleBreathingRoom: CGFloat = 16
    static let topInk: Double = 0.24
    static let middleInk: Double = 0.64
    static let bottomInk: Double = 0.96
    static let lightEdge: Double = 0.12
    static let openingMinHeight: CGFloat = 440
    static let openingAccessibleMinHeight: CGFloat = 320
    static let openingImageRoom: CGFloat = 112
    static let openingAccessibleImageRoom: CGFloat = 64
    static let editorialTitleSize: CGFloat = 46
    static let worldPhotoHeight: CGFloat = 320
    /// Welt-Hero (Video, Musik-Hub, Shop …): größer und kinoreif wie Home (Owner 03.12. „Hero-Karte lasch“).
    static let heroPhotoHeight: CGFloat = 460
    static let heroPhotoAccessibleHeight: CGFloat = 240
    static let heroImageRoom: CGFloat = 210
    static let heroAccessibleImageRoom: CGFloat = 120
    static let heroTitleSize: CGFloat = 56
    static let worldPhotoAccessibleHeight: CGFloat = 180
    static let photoTopFull: CGFloat = 0.18
    static let photoFadeStart: CGFloat = 0.44
    static let photoBottomClear: CGFloat = 0.72
    static let photoSideFull: CGFloat = 0.01
    static let photoInk: Double = 0.10
    static let photoWorldLight: Double = 0.06
    static let photoVerticalAnchor: CGFloat = 0.38
    static let worldStagePadding: CGFloat = 24
    static let worldStageSpacing: CGFloat = 16
    static let worldLogoWidth: CGFloat = 68
    static let worldLogoHeight: CGFloat = 80
    // SKYDOWN Deep launch: the skyline mark is the hero of the arrival.
    static let openingMarkWidth: CGFloat = 300
    static let openingMarkHeight: CGFloat = 354
    static let releasePhotoAnchor: CGFloat = 0.44
    static let releasePhotoFadeStart: CGFloat = 0.54
    static let releasePhotoBottomClear: CGFloat = 0.82
    static let releasePhotoSideFull: CGFloat = 0.04
    static let artistPhotoAnchor: CGFloat = 0.30
    static let artistPhotoFadeStart: CGFloat = 0.34
    static let artistPhotoBottomClear: CGFloat = 0.55
    static let artistPhotoSideFull: CGFloat = 0.06
    // Artist page portrait: taller stage, identity starts only after the photo has nearly dissolved.
    static let portraitPhotoHeight: CGFloat = 560
    static let portraitPhotoAccessibleHeight: CGFloat = 260
    static let portraitReadingTop: CGFloat = 470
    static let portraitAccessibleReadingTop: CGFloat = 230
    static let portraitPhotoAnchor: CGFloat = 0.28
    static let portraitPhotoFadeStart: CGFloat = 0.58
    static let portraitPhotoBottomClear: CGFloat = 0.92
    static let portraitPhotoSideFull: CGFloat = 0.01
    static let filmPhotoAnchor: CGFloat = 0.50
    static let filmPhotoFadeStart: CGFloat = 0.58
    static let filmPhotoBottomClear: CGFloat = 0.82
    static let filmPhotoSideFull: CGFloat = 0.01
    static let horizonLength: CGFloat = 64
    static let horizonHeight: CGFloat = 12
}

/// A quiet seam between the photographic scene and its reading plane: one neutral hairline,
/// like the rule under a film credit. No brand-colour gradient; the room light already carries the world.
/// Decorative only: no progress, interaction, extra renderer or ambient animation.
struct SkydownCinemaHorizon: View {
    let colorScheme: ColorScheme
    var world: SkydownAtmosphereWorld = .home
    /// Centered titles fade the rule out to both sides instead of anchoring it left.
    var centered = false
    var body: some View {
        let ink = AppColors.text(for: colorScheme)
        Group {
            if centered {
                LinearGradient(colors: [.clear, ink.opacity(0.55), .clear], startPoint: .leading, endPoint: .trailing)
                    .frame(height: 1)
            } else {
                HStack(spacing: 0) {
                    Rectangle().fill(ink.opacity(0.55)).frame(width: SkydownCinemaTokens.horizonLength, height: 1)
                    LinearGradient(colors: [ink.opacity(0.14), .clear], startPoint: .leading, endPoint: .trailing)
                        .frame(height: 1)
                }
            }
        }
        .frame(height: SkydownCinemaTokens.horizonHeight)
        .allowsHitTesting(false).accessibilityHidden(true)
    }
}

/// Static viewfinder-like edge cues. Decorative and deliberately absent from utility screens.
struct SkydownCinemaFrame: View {
    let accent: Color
    var body: some View {
        GeometryReader { proxy in
            Path { path in
                let inset: CGFloat = 14
                let arm: CGFloat = 24
                let right = proxy.size.width - inset
                path.move(to: CGPoint(x: inset, y: inset + arm))
                path.addLine(to: CGPoint(x: inset, y: inset))
                path.addLine(to: CGPoint(x: inset + arm, y: inset))
                path.move(to: CGPoint(x: right - arm, y: inset))
                path.addLine(to: CGPoint(x: right, y: inset))
                path.addLine(to: CGPoint(x: right, y: inset + arm))
            }
            .stroke(accent.opacity(0.55), lineWidth: 1)
        }
        .allowsHitTesting(false).accessibilityHidden(true)
    }
}

/// Stable text protection without flattening the whole photograph. No blur, timer or IO.
struct SkydownCinemaScrim: View {
    let accent: Color
    var body: some View {
        ZStack {
            LinearGradient(stops: [
                .init(color: .black.opacity(SkydownCinemaTokens.topInk), location: 0),
                .init(color: .black.opacity(SkydownCinemaTokens.middleInk), location: 0.38),
                .init(color: .black.opacity(SkydownCinemaTokens.bottomInk), location: 1)
            ], startPoint: .top, endPoint: .bottom)
            LinearGradient(colors: [accent.opacity(SkydownCinemaTokens.lightEdge), .clear],
                           startPoint: .topTrailing, endPoint: .bottomLeading)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
