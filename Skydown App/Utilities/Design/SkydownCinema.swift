import SwiftUI

/// Photographic stages, not a simulated 3D scene. Keep numeric values aligned with Compose.
enum SkydownCinemaTokens {
    static let imageBreathingRoom: CGFloat = 72
    static let accessibleBreathingRoom: CGFloat = 16
    static let topInk: Double = 0.24
    static let middleInk: Double = 0.64
    static let bottomInk: Double = 0.96
    static let lightEdge: Double = 0.12
    static let arrivalLogoHeight: CGFloat = 160
    static let accessibleLogoHeight: CGFloat = 96
    static let arrivalTitleInset: CGFloat = 20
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
