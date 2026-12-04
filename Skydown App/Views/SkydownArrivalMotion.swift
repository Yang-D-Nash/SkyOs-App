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
