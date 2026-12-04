import SwiftUI

/// Kopf und Ziele setzen sich mit dem Titel, ein einmaliger Lichtstreif läuft über „Eintreten“.
/// Alles hängt am selben endlichen
/// `titleProgress` (0…1) – keine Timer, keine Schleifen; Reduce Motion setzt ihn sofort auf 1. Werte wie Compose.
enum SkydownArrivalStageTokens {
    static let header: ClosedRange<Double> = 0.30...0.62
    static let destinations: ClosedRange<Double> = 0.62...0.94
    static let sweep: ClosedRange<Double> = 0.80...1.0
    static let rise: CGFloat = 8
}

/// Setzt sichtbare Elemente, sobald der Fortschritt ihr Fenster erreicht.
struct SkydownArrivalReveal: ViewModifier, Animatable {
    var progress: Double
    let window: ClosedRange<Double>
    var animatableData: Double { get { progress } set { progress = newValue } }

    func body(content: Content) -> some View {
        let t = skydownPhase(progress, from: window.lowerBound, to: window.upperBound)
        content
            .opacity(0.82 + 0.18 * t)
            .offset(y: (1 - t) * SkydownArrivalStageTokens.rise)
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

/// Der Pfeil bleibt lesbar, während die Kapsel mit der gemeinsamen Druckfeder reagiert.
struct SkydownArrivalEnterButton: View {
    let title: String
    let progress: Double
    let ink: Color
    let cloud: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Text(title)
                Image(systemName: "arrow.forward")
                    .font(.body.weight(.semibold))
                    .accessibilityHidden(true)
            }
            .font(.inter(.body).weight(.semibold))
            .foregroundStyle(ink)
            .padding(.horizontal, 32)
            .padding(.vertical, 12)
            .frame(minWidth: 220, minHeight: 54)
            .background {
                Capsule().fill(LinearGradient(colors: [cloud, cloud.opacity(0.78)],
                                               startPoint: .top, endPoint: .bottom))
            }
            .overlay {
                Capsule().strokeBorder(.white.opacity(0.35)).allowsHitTesting(false)
            }
            .modifier(SkydownArrivalSweep(progress: progress))
            .shadow(color: cloud.opacity(0.16), radius: 12, y: 4)
        }
        .buttonStyle(SkydownTactileButtonStyle())
    }
}

/// Schnelle Tonblende von der Nacht in die gewählte Szene. Compose nutzt dieselbe Dauer und Kurve.
enum SkydownArrivalHandoffTokens {
    static let duration: Double = 0.36
    static let night = Color(red: 4 / 255, green: 6 / 255, blue: 11 / 255)
}

extension Animation {
    static let skydownArrivalHandoff = Animation.timingCurve(0, 0, 0.2, 1, duration: SkydownArrivalHandoffTokens.duration)
}
