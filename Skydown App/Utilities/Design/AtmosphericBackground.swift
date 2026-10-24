import SwiftUI

enum SkydownAtmosphereWorld: Equatable {
    case home, music, video, shop, intelligence, administration

    fileprivate var light: Color {
        switch self {
        case .home: return Color(red: 0.60, green: 0.73, blue: 0.87)
        case .music: return Color(red: 0.57, green: 0.60, blue: 0.83)
        case .video: return Color(red: 0.62, green: 0.72, blue: 0.76)
        case .shop: return Color(red: 0.84, green: 0.73, blue: 0.59)
        case .intelligence: return Color(red: 0.48, green: 0.75, blue: 0.79)
        case .administration: return Color(red: 0.63, green: 0.70, blue: 0.78)
        }
    }

    fileprivate var horizon: CGFloat {
        switch self {
        case .home: return 0.36
        case .music: return 0.56
        case .video: return 0.28
        case .shop: return 0.66
        case .intelligence: return 0.44
        case .administration: return 0.60
        }
    }

    fileprivate var source: UnitPoint {
        switch self {
        case .home: return UnitPoint(x: 0.18, y: 0.26)
        case .music: return UnitPoint(x: 0.88, y: 0.18)
        case .video: return UnitPoint(x: 0.12, y: 0.12)
        case .shop: return UnitPoint(x: 0.50, y: 0.18)
        case .intelligence: return UnitPoint(x: 0.70, y: 0.42)
        case .administration: return UnitPoint(x: 0.50, y: 0.08)
        }
    }
    fileprivate var spread: CGFloat {
        switch self {
        case .home: return 1.10
        case .music: return 0.72
        case .video: return 0.90
        case .shop: return 1.20
        case .intelligence: return 0.62
        case .administration: return 1.30
        }
    }
}

enum SkydownAtmosphereState: Equatable {
    case idle, loading, success, failure, offline
}

struct SkydownAtmosphereBackdrop: View {
    let colorScheme: ColorScheme
    var world: SkydownAtmosphereWorld = .home
    var state: SkydownAtmosphereState = .idle
    var showsBrandMark = true
    /// Extra luminance scrim on top of the image (other screens). Landing uses `false` — base + image only.
    var showsLuminanceScrim: Bool = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorSchemeContrast) private var contrast

    private var light: Color {
        switch state {
        case .idle, .loading: return world.light
        case .success: return Color(red: 0.55, green: 0.76, blue: 0.70)
        case .failure: return Color(red: 0.77, green: 0.58, blue: 0.57)
        case .offline: return Color(red: 0.62, green: 0.66, blue: 0.71)
        }
    }

    var body: some View {
        GeometryReader { geometry in
            // The original has an opaque black background despite its filename.
            // Use luminance as alpha rather than displaying its rectangular canvas.
            let width = min(geometry.size.width * 0.94, geometry.size.height * 0.72)
            ZStack {
                if !reduceTransparency && contrast != .increased {
                    RadialGradient(colors: [light.opacity(colorScheme == .dark ? 0.24 : 0.22), .clear],
                                   center: world.source, startRadius: 0,
                                   endRadius: max(geometry.size.width * world.spread, 1))
                    .animation(reduceMotion ? nil : .easeInOut(duration: 0.35), value: world)
                    // Procedural light fields, without timers, blur or network media.
                    Canvas { context, size in
                        for index in 0..<4 {
                            let center = CGPoint(
                                x: size.width * (index.isMultiple(of: 2) ? 0.12 : 0.88),
                                y: size.height * (world.horizon + (CGFloat(index) - 1.5) * 0.15)
                            )
                            let radius = max(size.width * 0.85, 1)
                            let rect = CGRect(x: center.x - radius, y: center.y - radius * 0.34,
                                              width: radius * 2, height: radius * 0.68)
                            context.fill(Path(ellipseIn: rect), with: .radialGradient(
                                Gradient(colors: [light.opacity(colorScheme == .dark ? 0.12 : 0.16), .clear]),
                                center: center, startRadius: 0, endRadius: radius
                            ))
                        }
                        let horizonY = size.height * world.horizon
                        let band = size.height * SkydownSpatialDepthTokens.horizonBandFraction
                        let horizonRect = CGRect(x: 0, y: horizonY - band, width: size.width, height: band * 2)
                        context.fill(Path(horizonRect), with: .linearGradient(
                            Gradient(colors: [.clear, light.opacity(colorScheme == .dark
                                ? SkydownSpatialDepthTokens.darkHorizonAlpha : SkydownSpatialDepthTokens.lightHorizonAlpha), .clear]),
                            startPoint: CGPoint(x: 0, y: horizonY - band), endPoint: CGPoint(x: 0, y: horizonY + band)
                        ))
                        context.fill(Path(CGRect(origin: .zero, size: size)), with: .linearGradient(
                            Gradient(colors: [.clear, .black.opacity(colorScheme == .dark
                                ? SkydownSpatialDepthTokens.darkForegroundAlpha : SkydownSpatialDepthTokens.lightForegroundAlpha)]),
                            startPoint: CGPoint(x: 0, y: horizonY), endPoint: CGPoint(x: 0, y: size.height)
                        ))
                    }
                    .opacity(state == .offline ? 0.45 : (state == .loading ? 0.7 : 1))
                }
                if showsBrandMark {
                AppColors.accent(for: colorScheme)
                .frame(width: width, height: width * 1024 / 868)
                .mask {
                    Image("SkydownBrandLogo")
                        .resizable()
                        .scaledToFit()
                        .luminanceToAlpha()
                }
                .opacity(colorScheme == .dark ? 0.48 : 0.24)
                .frame(width: geometry.size.width, height: geometry.size.height)
                }
            }
        }
            .overlay {
                if showsLuminanceScrim {
                    LinearGradient(
                        colors: [
                            Color.black.opacity(colorScheme == .dark ? 0.24 : 0.03),
                            Color.black.opacity(colorScheme == .dark ? 0.12 : 0.00),
                            Color.black.opacity(colorScheme == .dark ? 0.18 : 0.05)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                }
            }
            .ignoresSafeArea()
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.35), value: world)
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.25), value: state)
    }
}
