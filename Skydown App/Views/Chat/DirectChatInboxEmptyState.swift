import SwiftUI

/// Describes the loaded window, not a global count or another person's online status.
struct DirectChatInboxEmptyState: View {
    let mode: DirectChatInboxPresentation
    let hasMore: Bool
    let canCompose: Bool
    let onClearSearch: () -> Void
    let onCompose: () -> Void
    @Environment(\.colorScheme) private var scheme

    private var title: String {
        switch mode {
        case .working: return "Chatvorgang wird bearbeitet"
        case .unavailable: return "Chatübersicht prüfen"
        case .noResults: return "Kein passender Chat in dieser Ansicht"
        case .empty: return "Hier sind noch keine Gespräche"
        }
    }
    private var message: String {
        switch mode {
        case .working: return "Bitte warte auf die Rückmeldung und löse die Aktion nicht mehrfach aus."
        case .unavailable: return "Prüfe den Hinweis über dieser Übersicht. Die geladene Ansicht ist leer; eine vollständige Aktualisierung ist damit nicht bestätigt."
        case .noResults: return "Die Suche umfasst nur die bereits geladenen Chats. Passe den Namen an oder lösche den Suchtext." + (hasMore ? " Weitere Chats kannst du unten bewusst laden." : "")
        case .empty: return "Starte mit einem exakten Chatnamen. Neue Kontakte erscheinen zuerst als Anfrage." + (hasMore ? " Weitere Chats kannst du unten bewusst laden." : "")
        }
    }
    private var cue: SkydownLottieKind {
        mode == .working ? .pending : mode == .unavailable ? .attention : .guidance
    }
    private var indicator: AnyView {
        AnyView(SkydownLottieAccent(kind: cue,
            tint: mode == .unavailable ? AppColors.error(for: scheme) : AppColors.accent(for: scheme))
            .frame(width: 24, height: 24).transaction { $0.animation = nil })
    }

    var body: some View {
        SkydownStatePanel(title: title, message: message, colorScheme: scheme,
            systemImage: "bubble.left.and.bubble.right", isLoading: mode == .working,
            actionTitle: mode.canClearSearch ? "Suchtext löschen" : mode.canCompose(allowed: canCompose) ? "Mit Chatnamen starten" : nil,
            action: mode.canClearSearch ? onClearSearch : mode.canCompose(allowed: canCompose) ? onCompose : nil,
            tone: mode == .unavailable ? .error : .neutral,
            activityIndicator: mode == .working ? indicator : nil,
            statusIndicator: mode == .working ? nil : indicator)
            .id(mode)
    }
}
