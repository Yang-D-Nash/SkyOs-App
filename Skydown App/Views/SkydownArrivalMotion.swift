import SwiftUI

/// Ankunft als Choreografie (Owner 04.12.: „alles soll lebendig sein“): Kopf, Einstieg und Ziele treten gestaffelt
/// mit dem Kino-Titel auf, ein einmaliger Lichtstreif läuft über „Eintreten“. Alles hängt am selben endlichen
/// `titleProgress` (0…1) – keine Timer, keine Schleifen; Reduce Motion setzt ihn sofort auf 1. Werte wie Compose.
enum SkydownArrivalStageTokens {
    static let header: ClosedRange<Double> = 0.30...0.62
    static let enter: ClosedRange<Double> = 0.48...0.80
    static let destinations: ClosedRange<Double> = 0.62...0.94
    static let sweep: ClosedRange<Double> = 0.80...1.0
    static let rise: CGFloat = 18
}

/// Steigt weich auf und blendet ein, sobald der Fortschritt das eigene Fenster erreicht.
struct SkydownArrivalReveal: ViewModifier, Animatable {
    var progress: Double
    let window: ClosedRange<Double>
    var animatableData: Double { get { progress } set { progress = newValue } }

    func body(content: Content) -> some View {
        let t = skydownPhase(progress, from: window.lowerBound, to: window.upperBound)
        content
            .opacity(t)
            .offset(y: (1 - t) * SkydownArrivalStageTokens.rise)
            .scaleEffect(0.96 + 0.04 * t)
    }
}

/// Ein schmaler Lichtstreif läuft genau einmal über die Kapsel.
private struct SkydownArrivalSweep: ViewModifier, Animatable {
    var progress: Double
    var animatableData: Double { get { progress } set { progress = newValue } }

    func body(content: Content) -> some View {
        let t = skydownPhase(progress, from: SkydownArrivalStageTokens.sweep.lowerBound,
                             to: SkydownArrivalStageTokens.sweep.upperBound)
        let light = t > 0 && t < 1 ? sin(t * .pi) : 0
        content.overlay {
            GeometryReader { proxy in
                let w = proxy.size.width
                LinearGradient(colors: [.clear, .white.opacity(0.75 * light), .clear],
                               startPoint: .leading, endPoint: .trailing)
                    .frame(width: w * 0.35)
                    .offset(x: -w * 0.35 + t * w * 1.35)
            }
            .clipShape(Capsule())
            .allowsHitTesting(false)
        }
    }
}

extension View {
    func skydownArrivalReveal(_ progress: Double, _ window: ClosedRange<Double>) -> some View {
        modifier(SkydownArrivalReveal(progress: progress, window: window))
    }
}

/// „Eintreten“: tritt mit dem Titel auf, reagiert auf Druck (taktiler Stil) und wird beim Einstieg selbst zum Licht –
/// wächst, leuchtet, ein Pfeil schiebt sich herein. Der Rest der Ankunft blendet dahinter aus.
struct SkydownArrivalEnterButton: View {
    let title: String
    let progress: Double
    let entering: Bool
    let ink: Color
    let cloud: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: entering ? 10 : 0) {
                Text(title)
                Image(systemName: "arrow.right")
                    .font(.body.weight(.bold))
                    .frame(width: entering ? nil : 0)
                    .opacity(entering ? 1 : 0)
                    .offset(x: entering ? 0 : -8)
            }
            .font(.body.weight(.semibold))
            .foregroundStyle(ink)
            .padding(.horizontal, 32)
            .frame(minWidth: 220, minHeight: 54)
            .background(Capsule().fill(entering ? Color.white : cloud))
            .modifier(SkydownArrivalSweep(progress: progress))
            .shadow(color: cloud.opacity(entering ? 0.75 : 0.18 * progress), radius: entering ? 28 : 12)
            .scaleEffect(entering ? 1.08 : 1)
        }
        .buttonStyle(SkydownTactileButtonStyle())
        .skydownArrivalReveal(progress, SkydownArrivalStageTokens.enter)
    }
}

/// Übergabe Ankunft → Home (Owner 04.12.: „Launch zu Home muss sich steigern … vllt kommt ein Reveal cooler“):
/// Home öffnet sich als wachsender Kreis direkt aus „Eintreten“ – mit weicher Kante und einem Lichtsaum, der beim
/// Aufziehen aufleuchtet und verlischt. Dahinter tritt die Ankunft leicht zurück (dunkler, Kamera fährt weiter).
/// Eine Feder trägt alles, Reduce Motion = einfache Blende. Android gleich (`SkydownArrivalHandoffVeil`).
enum SkydownArrivalHandoffTokens {
    static let duration: Double = 0.85
    static let startScale: CGFloat = 1.04
    static let feather: CGFloat = 0.10
    static let rimOpacity: Double = 0.55
    static let backdropDim: Double = 0.30
}

/// Ursprung des Reveals in globalen Koordinaten; von der Ankunft gesetzt (Mitte von „Eintreten“).
enum SkydownArrivalHandoffState {
    static var origin: CGPoint?
}

private struct SkydownArrivalCircleReveal: ViewModifier, Animatable {
    /// 0 = geschlossen (Punkt im Button), 1 = ganz offen.
    var progress: Double
    var animatableData: Double { get { progress } set { progress = newValue } }
    private static let cloud = Color(red: 201 / 255, green: 216 / 255, blue: 230 / 255)

    func body(content: Content) -> some View {
        content
            .scaleEffect(1 + (SkydownArrivalHandoffTokens.startScale - 1) * (1 - progress))
            .mask { GeometryReader { proxy in circle(in: proxy, filled: true) }.ignoresSafeArea() }
            .overlay { GeometryReader { proxy in circle(in: proxy, filled: false) }.ignoresSafeArea().allowsHitTesting(false) }
    }

    @ViewBuilder
    private func circle(in proxy: GeometryProxy, filled: Bool) -> some View {
        let frame = proxy.frame(in: .global)
        let global = SkydownArrivalHandoffState.origin ?? CGPoint(x: frame.midX, y: frame.maxY - 140)
        let origin = CGPoint(x: global.x - frame.minX, y: global.y - frame.minY)
        let reach = [CGPoint(x: 0, y: 0), CGPoint(x: frame.width, y: 0), CGPoint(x: 0, y: frame.height),
                     CGPoint(x: frame.width, y: frame.height)]
            .map { hypot($0.x - origin.x, $0.y - origin.y) }.max() ?? frame.height
        // Etwas über die Ecke hinaus, damit die weiche Kante am Ende ganz verschwindet.
        let radius = max(1, reach * (1 + SkydownArrivalHandoffTokens.feather) * progress)
        if filled {
            Circle()
                .fill(RadialGradient(stops: [.init(color: .black, location: 1 - SkydownArrivalHandoffTokens.feather),
                                             .init(color: .clear, location: 1)],
                                     center: .center, startRadius: 0, endRadius: radius))
                .frame(width: radius * 2, height: radius * 2)
                .position(origin)
        } else {
            Circle()
                .stroke(Self.cloud.opacity(SkydownArrivalHandoffTokens.rimOpacity * sin(progress * .pi)), lineWidth: 2)
                .frame(width: radius * 2 * (1 - SkydownArrivalHandoffTokens.feather / 2),
                       height: radius * 2 * (1 - SkydownArrivalHandoffTokens.feather / 2))
                .position(origin)
                .accessibilityHidden(true)
        }
    }
}

/// Die Ankunft tritt hinter dem Reveal zurück; die kleine Änderung hält sie zugleich sichtbar, bis der Kreis offen ist.
private struct SkydownArrivalRecede: ViewModifier {
    let amount: Double

    func body(content: Content) -> some View {
        content
            .brightness(-SkydownArrivalHandoffTokens.backdropDim * amount)
            .scaleEffect(1 + 0.03 * amount)
    }
}

extension AnyTransition {
    /// Home: öffnet sich als Kreis aus „Eintreten“.
    static var skydownArrivalReveal: AnyTransition {
        .asymmetric(
            insertion: .modifier(active: SkydownArrivalCircleReveal(progress: 0), identity: SkydownArrivalCircleReveal(progress: 1)),
            removal: .opacity
        )
    }

    /// Ankunft: bleibt liegen und tritt zurück, während Home sich öffnet.
    static var skydownArrivalRecede: AnyTransition {
        .asymmetric(insertion: .opacity,
                    removal: .modifier(active: SkydownArrivalRecede(amount: 1), identity: SkydownArrivalRecede(amount: 0)))
    }
}

extension Animation {
    static let skydownArrivalHandoff = Animation.smooth(duration: SkydownArrivalHandoffTokens.duration)
}
