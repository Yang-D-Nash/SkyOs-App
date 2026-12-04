import SwiftUI

/// Abschnitte unterhalb des ersten Bildschirms entstehen erst, wenn der Einstiegs-Reveal offen ist (Premium-Audit 04.12.):
/// Vorher baute Home beim Eintreten alles auf einmal und der Main-Thread stand während des Kreises bis zu 0,7 s.
/// Jede Stufe kommt ein Stück später, damit sich die Arbeit über mehrere Bilder verteilt. Einmal gebaut, bleibt der
/// Abschnitt (Zustand, Scrollposition). Ohne Bewegung (Reduce Motion) erscheint er ohne Blende.
enum HomeDeferredSectionTokens {
    /// Reveal (0,85 s) plus kurze Ruhe; danach je Stufe ein Versatz.
    static let firstDelay: Duration = .milliseconds(900)
    static let stageSpacing: Duration = .milliseconds(140)
}

struct HomeDeferredSection<Content: View>: View {
    let stage: Int
    @ViewBuilder let content: () -> Content
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isBuilt = false

    var body: some View {
        Group {
            if isBuilt {
                content().transition(.opacity)
            } else {
                Color.clear.frame(height: 1).accessibilityHidden(true)
            }
        }
        .task {
            guard !isBuilt else { return }
            try? await Task.sleep(for: HomeDeferredSectionTokens.firstDelay
                + HomeDeferredSectionTokens.stageSpacing * stage)
            guard !Task.isCancelled else { return }
            withAnimation(reduceMotion ? nil : SkydownMotion.contentReveal) { isBuilt = true }
        }
    }
}
