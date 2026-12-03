import SwiftUI

/// Lebendig-Schicht: Karten setzen sich beim Scrollen sanft am Bildschirmrand ab und steigen beim Eintreten auf.
/// Reine Darstellung im Render-Schritt (`visualEffect`), kein Layout, kein State, keine Schleife.
/// Android-Gegenstück: `SkydownLiveScroll.kt` (gleiche Werte).
enum SkydownLiveScrollTokens {
    /// Randzone, in der eine Karte ein- bzw. ausklingt.
    static let edgeZone: CGFloat = 120
    /// Maximale Verkleinerung am Rand (1 → 0,96).
    static let scaleDepth: CGFloat = 0.04
    /// Maximale Abblendung am Rand.
    static let fadeDepth: CGFloat = 0.35
    /// Weg, den eine eintretende Karte aufsteigt.
    static let rise: CGFloat = 10

    /// 0 = voll sichtbar, 1 = ganz in der Randzone. Große Flächen über den ganzen Bildschirm bleiben bei 0.
    static func edgeFraction(minY: CGFloat, maxY: CGFloat, viewportHeight: CGFloat) -> (entering: CGFloat, leaving: CGFloat) {
        guard viewportHeight > edgeZone * 2 else { return (0, 0) }
        let entering = min(1, max(0, (minY - (viewportHeight - edgeZone)) / edgeZone))
        let leaving = min(1, max(0, (edgeZone - maxY) / edgeZone))
        return (entering, leaving)
    }
}

extension View {
    /// Sanftes Ein- und Ausklingen am Scroll-Rand. Außerhalb einer ScrollView und bei Reduce Motion ohne Wirkung.
    func skydownScrollSettle() -> some View {
        modifier(SkydownScrollSettleModifier())
    }
}

private struct SkydownScrollSettleModifier: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        if reduceMotion {
            content
        } else {
            content.visualEffect { effect, proxy in
                // Sichtfenster der ScrollView in lokalen Koordinaten der Karte; nil außerhalb einer ScrollView.
                let height = proxy.size.height
                let edge = proxy.bounds(of: .scrollView).map {
                    SkydownLiveScrollTokens.edgeFraction(minY: -$0.minY, maxY: height - $0.minY,
                                                         viewportHeight: $0.height)
                } ?? (0, 0)
                let t = max(edge.entering, edge.leaving)
                return effect
                    .scaleEffect(1 - SkydownLiveScrollTokens.scaleDepth * t)
                    .opacity(1 - SkydownLiveScrollTokens.fadeDepth * t)
                    .offset(y: SkydownLiveScrollTokens.rise * edge.entering)
            }
        }
    }
}
