import SwiftUI

/// Hero-Moment-Fundament (Phase 0, docs/hero-moments-plan.md).
/// Eine Vorschau wächst per System-Zoom ins Vollbild und kehrt beim Schließen an ihren Platz zurück.
/// Reine Präsentation: keine Daten, keine Wiedergabe-Logik. Android-Gegenstück: `SkydownHeroScope.kt`.
enum SkydownHeroTokens {
    /// Öffnen: Feder ~0,38 s. iOS nutzt die Zoom-Feder des Systems; Android setzt diese Werte direkt.
    static let openResponse: Double = 0.38
    static let openDampingFraction: Double = 0.86
    /// Schließen/Andocken ~0,30 s.
    static let closeDuration: Double = 0.30
    /// „Bewegung reduzieren“: kurzes Überblenden statt Zoom (Android; iOS: System-Präsentation ohne Zoom).
    static let reduceMotionFadeDuration: Double = 0.18
    /// Anteil der Bildschirmhöhe, ab dem Wischen nach unten schließt (Android; iOS: System-Geste).
    static let dismissDragFraction: CGFloat = 0.18
    /// Ecken der Quelle während des Zooms, gleich Kartenradius.
    static let sourceCornerRadius: CGFloat = SkydownLayout.cardCornerRadius
}

/// Stabile Quell-IDs, damit Quelle und Ziel nie auseinanderlaufen.
enum SkydownHeroSourceID {
    static let musicPlayer = "music.player"
    static let aiVisual = "ai.visual"
    static func videoStage(_ videoID: String) -> String { "video.stage.\(videoID)" }
    static func profileGallery(_ itemID: String) -> String { "profile.gallery.\(itemID)" }
    static let merchGallery = "merch.gallery"
    static func shopProduct(_ itemID: String) -> String { "shop.product.\(itemID)" }
    static func artistPortrait(_ artist: String) -> String { "artist.portrait.\(artist)" }
    static func chatConversation(_ chatID: String) -> String { "chat.conversation.\(chatID)" }
    static let videoHubHero = "video.hub.hero"
    static let homeFeaturedVideo = "home.featured.video"
}

enum SkydownHeroFeedback {
    /// Leicht beim Öffnen.
    static func open() { SkydownHaptics.impact(.light) }
    /// Weich beim Andocken an die Quelle.
    static func dock() { SkydownHaptics.impact(.soft) }
}

private struct SkydownHeroNamespaceKey: EnvironmentKey {
    static let defaultValue: Namespace.ID? = nil
}

extension EnvironmentValues {
    var skydownHeroNamespace: Namespace.ID? {
        get { self[SkydownHeroNamespaceKey.self] }
        set { self[SkydownHeroNamespaceKey.self] = newValue }
    }
}

extension View {
    /// Stellt den Hero-Namespace für verschachtelte Quellen bereit (z. B. Karten in Unteransichten).
    func skydownHeroScope(_ namespace: Namespace.ID) -> some View {
        environment(\.skydownHeroNamespace, namespace)
    }

    /// Markiert eine Vorschau als Quelle eines Hero-Moments. Ohne Scope bleibt die Ansicht unverändert.
    func skydownHeroSource(_ id: String) -> some View {
        modifier(SkydownHeroSourceModifier(id: id, explicitNamespace: nil))
    }

    func skydownHeroSource(_ id: String, in namespace: Namespace.ID) -> some View {
        modifier(SkydownHeroSourceModifier(id: id, explicitNamespace: namespace))
    }

    /// Ziel eines Hero-Moments (Sheet oder Vollbild). Ohne Quell-ID: normale Präsentation.
    func skydownHeroDestination(_ id: String?, in namespace: Namespace.ID) -> some View {
        modifier(SkydownHeroDestinationModifier(id: id, namespace: namespace))
    }
}

private struct SkydownHeroSourceModifier: ViewModifier {
    let id: String
    let explicitNamespace: Namespace.ID?
    @Environment(\.skydownHeroNamespace) private var scopedNamespace

    func body(content: Content) -> some View {
        if let namespace = explicitNamespace ?? scopedNamespace {
            content.matchedTransitionSource(id: id, in: namespace) { source in
                source.clipShape(RoundedRectangle(cornerRadius: SkydownHeroTokens.sourceCornerRadius, style: .continuous))
            }
        } else {
            content
        }
    }
}

private struct SkydownHeroDestinationModifier: ViewModifier {
    let id: String?
    let namespace: Namespace.ID
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        if let id, !reduceMotion {
            // Zoom inkl. System-Geste: Wischen nach unten lässt das Bild schrumpfen und an der Quelle andocken.
            content.navigationTransition(.zoom(sourceID: id, in: namespace))
        } else {
            // Reduce Motion oder keine Quelle: Standard-Präsentation des Systems, kein Zoom.
            content
        }
    }
}
