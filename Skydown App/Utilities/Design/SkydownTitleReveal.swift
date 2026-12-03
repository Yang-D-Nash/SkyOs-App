import SwiftUI

/// Kino-Titel: one finite title sequence. A single linear progress (0...1) drives every phase,
/// so there are no timers, delays or loops. Keep numeric values aligned with Compose.
enum SkydownTitleRevealTokens {
    static let durationMillis: Double = 2200
    static let pushScale: CGFloat = 1.035
    static let edgeFeather: CGFloat = 0.22
    static let lightWidth: CGFloat = 0.16
    static let lightOpacity: Double = 0.85
    static let letterboxFraction: CGFloat = 0.11
}

/// Smoothstep of `t` between `a` and `b`; 0 before, 1 after.
func skydownPhase(_ t: Double, from a: Double, to b: Double) -> Double {
    guard b > a else { return t >= b ? 1 : 0 }
    let x = min(max((t - a) / (b - a), 0), 1)
    return x * x * (3 - 2 * x)
}

/// The mark is uncovered left to right by a soft edge that carries a narrow light while the camera settles.
struct SkydownTitleReveal: ViewModifier, Animatable {
    var progress: Double
    var animatableData: Double { get { progress } set { progress = newValue } }

    func body(content: Content) -> some View {
        let reveal = skydownPhase(progress, from: 0.08, to: 0.62)
        let light = reveal > 0 && reveal < 1 ? sin(reveal * .pi) : 0
        let push = 1 - skydownPhase(progress, from: 0, to: 1)
        content
            .overlay {
                GeometryReader { proxy in
                    let w = proxy.size.width
                    let feather = w * SkydownTitleRevealTokens.edgeFeather
                    LinearGradient(colors: [.clear, .white.opacity(SkydownTitleRevealTokens.lightOpacity * light), .clear],
                                   startPoint: .leading, endPoint: .trailing)
                        .frame(width: w * SkydownTitleRevealTokens.lightWidth, height: proxy.size.height)
                        .offset(x: reveal * (w + feather) - feather / 2 - w * SkydownTitleRevealTokens.lightWidth / 2)
                }
                .mask(content)
            }
            .mask {
                GeometryReader { proxy in
                    let w = proxy.size.width
                    let feather = w * SkydownTitleRevealTokens.edgeFeather
                    HStack(spacing: 0) {
                        Rectangle().frame(width: w)
                        LinearGradient(colors: [.white, .clear], startPoint: .leading, endPoint: .trailing)
                            .frame(width: feather)
                    }
                    .frame(height: proxy.size.height)
                    .offset(x: reveal * (w + feather) - (w + feather))
                }
            }
            .scaleEffect(1 + (SkydownTitleRevealTokens.pushScale - 1) * push)
    }
}

/// A later phase of the same sequence: fades (and optionally rises) between `from` and `to`.
struct SkydownPhaseFade: ViewModifier, Animatable {
    var progress: Double
    let from: Double
    let to: Double
    var rise: CGFloat = 0
    var animatableData: Double { get { progress } set { progress = newValue } }

    func body(content: Content) -> some View {
        let p = skydownPhase(progress, from: from, to: to)
        content.opacity(p).offset(y: rise * (1 - p))
    }
}

/// Cinema letterbox: the black veil lifts first, the bars hold through the title and open at the end.
struct SkydownKinoLetterbox: View, Animatable {
    var progress: Double
    let height: CGFloat
    var animatableData: Double { get { progress } set { progress = newValue } }

    var body: some View {
        let veil = 1 - skydownPhase(progress, from: 0, to: 0.22)
        let bars = 1 - skydownPhase(progress, from: 0.72, to: 1)
        ZStack {
            Color.black.opacity(veil)
            VStack(spacing: 0) {
                Color.black.frame(height: height * SkydownTitleRevealTokens.letterboxFraction * bars)
                Spacer(minLength: 0)
                Color.black.frame(height: height * SkydownTitleRevealTokens.letterboxFraction * bars)
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
