import SwiftUI

private struct DeferHomeHeroPhotoKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    var deferHomeHeroPhoto: Bool {
        get { self[DeferHomeHeroPhotoKey.self] }
        set { self[DeferHomeHeroPhotoKey.self] = newValue }
    }
}

enum HomeCinemaLightTokens {
    static let warmX: CGFloat = 0.82
    static let warmY: CGFloat = 0.16
    static let coolX: CGFloat = 0.10
    static let coolY: CGFloat = 0.42
    static let radiusScale: CGFloat = 0.75
    static let warmOpacity = 0.18
    static let coolOpacity = 0.14
    static let pressedWarmOpacity = 0.30
    static let pressedCoolOpacity = 0.22
    static let readingKnee = 0.48
    static let readingInk = 0.46
}

/// Full-width photographic scene. The scrim protects white text in both appearances.
struct HomeCinemaBackdrop: View {
    let imageURL: String?
    @Environment(\.homeCinemaPressed) private var pressed
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.deferHomeHeroPhoto) private var deferHomeHeroPhoto
    private var remoteURL: URL? {
        guard !deferHomeHeroPhoto, let raw = imageURL, let url = URL(string: raw), url.scheme == "https",
              url.host != nil, url.user == nil, url.password == nil else { return nil }
        return url
    }
    var body: some View {
        GeometryReader { geometry in
            // Das Kollektiv-Bild bleibt liegen; das Foto blendet weich darüber, auch wenn es sofort aus dem Cache kommt.
            ZStack {
                photo(Image("SkydownCollectiveHome"), size: geometry.size)
                if let remoteURL {
                    AsyncImage(url: remoteURL, transaction: Transaction(animation: reduceMotion ? nil : .smooth(duration: 0.6))) { phase in
                        if case .success(let image) = phase { photo(image, size: geometry.size).transition(.opacity) }
                    }
                    .id(remoteURL)
                    .transition(.opacity)
                }
            }
            .animation(reduceMotion ? nil : .smooth(duration: 0.6), value: remoteURL)
            .overlay {
                let radius = max(geometry.size.width, geometry.size.height) * HomeCinemaLightTokens.radiusScale
                ZStack {
                    RadialGradient(colors: [Color(red: 0.78, green: 0.62, blue: 0.42)
                        .opacity(pressed ? HomeCinemaLightTokens.pressedWarmOpacity : HomeCinemaLightTokens.warmOpacity), .clear],
                        center: UnitPoint(x: HomeCinemaLightTokens.warmX, y: HomeCinemaLightTokens.warmY),
                        startRadius: 0, endRadius: radius)
                    RadialGradient(colors: [Color(red: 0.30, green: 0.45, blue: 0.56)
                        .opacity(pressed ? HomeCinemaLightTokens.pressedCoolOpacity : HomeCinemaLightTokens.coolOpacity), .clear],
                        center: UnitPoint(x: HomeCinemaLightTokens.coolX, y: HomeCinemaLightTokens.coolY),
                        startRadius: 0, endRadius: radius)
                }
            }
            .overlay {
                if SkydownHomeRivePilot.enabled { HomeRiveLightWorld() }
            }
            .overlay {
                LinearGradient(stops: [
                    .init(color: .black.opacity(0.55), location: 0),
                    .init(color: .black.opacity(0.10), location: 0.28),
                    .init(color: .black.opacity(HomeCinemaLightTokens.readingInk), location: HomeCinemaLightTokens.readingKnee),
                    .init(color: .black.opacity(0.82), location: 0.72),
                    .init(color: .black.opacity(0.96), location: 1)
                ], startPoint: .top, endPoint: .bottom)
            }
        }
        .background(Color.black)
        .skydownCinematicArrival()
        .animation(reduceMotion ? nil : HomeCinemaFinishTokens.pressAnimation, value: pressed)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
    private func photo(_ image: Image, size: CGSize) -> some View {
        image.resizable().scaledToFill()
            .frame(width: size.width, height: size.height, alignment: .center).clipped()
    }
}
