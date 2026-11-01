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
    static let editorialTitleSize: CGFloat = 36
    static let openingRevealMillis: Double = 320
    static let worldPhotoHeight: CGFloat = 320
    static let worldPhotoAccessibleHeight: CGFloat = 180
    static let photoTopFull: CGFloat = 0.14
    static let photoFadeStart: CGFloat = 0.40
    static let photoBottomClear: CGFloat = 0.70
    static let photoSideFull: CGFloat = 0.08
    static let photoInk: Double = 0.18
    static let photoWorldLight: Double = 0.10
    static let photoVerticalAnchor: CGFloat = 0.38
    static let worldStagePadding: CGFloat = 24
    static let worldStageSpacing: CGFloat = 16
    static let worldLogoWidth: CGFloat = 68
    static let worldLogoHeight: CGFloat = 80
    static let releasePhotoAnchor: CGFloat = 0.44
    static let releasePhotoFadeStart: CGFloat = 0.48
    static let releasePhotoBottomClear: CGFloat = 0.84
    static let releasePhotoSideFull: CGFloat = 0.04
    static let artistPhotoAnchor: CGFloat = 0.30
    static let artistPhotoFadeStart: CGFloat = 0.26
    static let artistPhotoBottomClear: CGFloat = 0.58
    static let artistPhotoSideFull: CGFloat = 0.06
    static let filmPhotoAnchor: CGFloat = 0.50
    static let filmPhotoFadeStart: CGFloat = 0.52
    static let filmPhotoBottomClear: CGFloat = 0.86
    static let filmPhotoSideFull: CGFloat = 0.03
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
