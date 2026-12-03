import SwiftUI

enum SkydownAtmosphereState: Equatable {
    case idle, loading, success, failure, offline
}

struct SkydownAtmosphereBackdrop: View {
    let colorScheme: ColorScheme
    var world: SkydownAtmosphereWorld = .home
    var state: SkydownAtmosphereState = .idle
    var showsBrandMark = false
    /// Gentle readability veil; the room itself always has an opaque base.
    var showsLuminanceScrim: Bool = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorSchemeContrast) private var contrast

    private var permitsDecorativeLight: Bool { !reduceTransparency && contrast != .increased }
    private var isDark: Bool { colorScheme == .dark }

    /// Status never changes a world's decorative hue into semantic feedback colors.
    private var lightActivity: Double {
        switch state {
        case .loading: return 0.70
        case .offline: return 0.45
        case .idle, .success, .failure: return 1
        }
    }

    var body: some View {
        GeometryReader { geometry in
            let palette = world.palette(for: colorScheme)
            let room = world.roomGeometry
            let width = min(geometry.size.width * 0.94, geometry.size.height * 0.72)
            ZStack {
                if permitsDecorativeLight {
                    Canvas { context, size in
                        let w = size.width
                        let h = size.height
                        let bounds = Path(CGRect(origin: .zero, size: size))
                        let key = CGPoint(x: w * room.keySource.x, y: h * room.keySource.y)
                        let rim = CGPoint(x: w * room.rimSource.x, y: h * room.rimSource.y)
                        let intensity = world.lightIntensity * lightActivity
                        // Opaque planes prevent stacked translucent washes from flattening the room.
                        context.fill(bounds, with: .linearGradient(
                            Gradient(stops: [.init(color: palette.top, location: 0),
                                             .init(color: palette.middle, location: 0.40),
                                             .init(color: palette.floor, location: 1)]),
                            startPoint: .zero, endPoint: CGPoint(x: 0, y: h)))
                        context.fill(bounds, with: .radialGradient(
                            Gradient(colors: [palette.key.opacity((isDark
                                ? SkydownAtmosphereLighting.darkKeyAlpha : SkydownAtmosphereLighting.lightKeyAlpha) * intensity), .clear]),
                            center: key, startRadius: 0, endRadius: max(w * room.keySpread, 1)))
                        context.fill(bounds, with: .radialGradient(
                            Gradient(colors: [palette.rim.opacity((isDark
                                ? SkydownAtmosphereLighting.darkRimAlpha : SkydownAtmosphereLighting.lightRimAlpha) * intensity), .clear]),
                            center: rim, startRadius: 0, endRadius: max(w * room.rimSpread, 1)))
                        let architectureLight = world == .home || world == .shop ? palette.rim : palette.key
                        context.fill(lightArchitecture(in: size), with: .linearGradient(
                            Gradient(colors: [architectureLight.opacity((isDark
                                ? SkydownAtmosphereLighting.darkArchitectureAlpha : SkydownAtmosphereLighting.lightArchitectureAlpha) * intensity), .clear]),
                            startPoint: CGPoint(x: key.x, y: h * 0.12),
                            endPoint: CGPoint(x: rim.x, y: h * 0.76)))
                        let horizonY = h * room.horizon
                        // Peripheral architectural cues frame the room; content keeps its quiet centre.
                        var perspective = Path()
                        for side in [CGFloat(0.04), CGFloat(0.96)] {
                            perspective.move(to: CGPoint(x: w * side, y: h * 0.12))
                            perspective.addLine(to: CGPoint(x: w * side, y: horizonY))
                            perspective.addLine(to: CGPoint(x: w * (side < 0.5 ? -0.32 : 1.32), y: h))
                        }
                        context.stroke(perspective, with: .linearGradient(
                            Gradient(colors: [.clear, palette.rim.opacity((isDark
                                ? SkydownAtmosphereLighting.darkPerspectiveAlpha : SkydownAtmosphereLighting.lightPerspectiveAlpha) * intensity), .clear]),
                            startPoint: CGPoint(x: 0, y: h * 0.12), endPoint: CGPoint(x: 0, y: h)), lineWidth: 1)
                        let band = max(h * SkydownAtmosphereLighting.horizonBandFraction, 1)
                        context.fill(Path(CGRect(x: 0, y: horizonY - band, width: w, height: band * 2)), with: .linearGradient(
                            Gradient(colors: [.clear, palette.rim.opacity((isDark
                                ? SkydownAtmosphereLighting.darkHorizonAlpha : SkydownAtmosphereLighting.lightHorizonAlpha) * intensity), .clear]),
                            startPoint: CGPoint(x: 0, y: horizonY - band),
                            endPoint: CGPoint(x: 0, y: horizonY + band)))
                        // A quiet near plane is negative space for content, not another luminous wash.
                        context.fill(bounds, with: .linearGradient(
                            Gradient(colors: [.clear, palette.floor.opacity(isDark
                                ? SkydownAtmosphereLighting.darkForegroundAlpha : SkydownAtmosphereLighting.lightForegroundAlpha)]),
                            startPoint: CGPoint(x: 0, y: horizonY), endPoint: CGPoint(x: 0, y: h)))
                    }
                    .id(world)
                    .transition(reduceMotion ? .identity : .opacity)
                    if showsBrandMark {
                        AppColors.accent(for: colorScheme)
                            .frame(width: width, height: width * 1024 / 868)
                            .mask {
                                Image("SkydownBrandLogo")
                                    .resizable()
                                    .scaledToFit()
                                    .luminanceToAlpha()
                            }
                            .opacity(isDark ? 0.30 : 0.16)
                            .frame(width: geometry.size.width, height: geometry.size.height)
                    }
                } else {
                    // Increased contrast / reduced transparency gets a clean opaque foundation.
                    AppColors.primaryBackground(for: colorScheme)
                }
            }
        }
        .overlay {
            // SKYDOWN Deep: static film grain over the room, never over increased-contrast fallbacks.
            if permitsDecorativeLight {
                Image("SkydownFilmGrain").resizable(resizingMode: .tile)
                    .blendMode(.overlay).opacity(isDark ? 0.10 : 0.06)
            }
        }
        .overlay {
            if showsLuminanceScrim && permitsDecorativeLight {
                LinearGradient(
                    colors: [.black.opacity(isDark ? 0.10 : 0.02),
                             .black.opacity(isDark ? 0.02 : 0),
                             .black.opacity(isDark ? 0.10 : 0.035)],
                    startPoint: .top, endPoint: .bottom)
            }
        }
        // Performance: flatten room light, film grain (overlay blend) and scrim into one GPU texture,
        // so screen transitions move a finished image instead of re-blending the full screen every frame.
        .drawingGroup()
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        // Only finite route changes animate; no timers or ambient frame loop.
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.35), value: world)
    }

    /// Each room has a different light architecture, with normalized Android parity.
    private func lightArchitecture(in size: CGSize) -> Path {
        let w = size.width
        let h = size.height
        var path = Path()
        switch world {
        case .home:
            path.move(to: CGPoint(x: 0, y: h * 0.43))
            path.addCurve(to: CGPoint(x: w, y: h * 0.36),
                          control1: CGPoint(x: w * 0.26, y: h * 0.29),
                          control2: CGPoint(x: w * 0.60, y: h * 0.51))
            path.addLine(to: CGPoint(x: w, y: h * 0.64))
            path.addLine(to: CGPoint(x: 0, y: h * 0.64))
        case .music:
            path.move(to: CGPoint(x: w * 0.96, y: 0))
            path.addLine(to: CGPoint(x: w * 0.67, y: h * 0.18))
            path.addLine(to: CGPoint(x: w * 0.30, y: h * 0.78))
            path.addLine(to: CGPoint(x: w * 0.88, y: h * 0.62))
        case .video:
            path.move(to: CGPoint(x: w * 0.10, y: h * 0.08))
            path.addLine(to: CGPoint(x: w, y: h * 0.26))
            path.addLine(to: CGPoint(x: w, y: h * 0.70))
        case .shop:
            path.move(to: CGPoint(x: w * 0.28, y: h * 0.04))
            path.addLine(to: CGPoint(x: w * 0.68, y: h * 0.04))
            path.addLine(to: CGPoint(x: w * 0.86, y: h * 0.72))
            path.addLine(to: CGPoint(x: w * 0.12, y: h * 0.72))
        case .intelligence:
            path.addEllipse(in: CGRect(x: w * 0.34, y: h * 0.03, width: w * 0.90, height: h * 0.76))
        case .administration:
            path.move(to: CGPoint(x: w * 0.08, y: 0))
            path.addLine(to: CGPoint(x: w * 0.74, y: 0))
            path.addLine(to: CGPoint(x: w * 0.94, y: h * 0.68))
            path.addLine(to: CGPoint(x: w * 0.24, y: h * 0.68))
        case .connection:
            path.addEllipse(in: CGRect(x: -w * 0.24, y: h * 0.12, width: w * 0.92, height: h * 0.56))
        case .identity:
            path.move(to: CGPoint(x: w * 0.66, y: h * 0.06))
            path.addLine(to: CGPoint(x: w * 0.96, y: h * 0.44))
            path.addLine(to: CGPoint(x: w * 0.66, y: h * 0.82))
            path.addLine(to: CGPoint(x: w * 0.36, y: h * 0.44))
        }
        path.closeSubpath()
        return path
    }
}
