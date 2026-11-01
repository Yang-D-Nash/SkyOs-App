import SwiftUI

/// Relationship presentation only; actions remain server-authorized in the feature store.
struct DirectChatRelationshipCard: View {
    let chat: DirectChatSummary
    let busy: Bool
    let accountDisabled: Bool
    let onAccept: () -> Void
    let onBlock: () -> Void
    @Environment(\.colorScheme) private var scheme
    private var pending: Bool { chat.status == "pending" }
    private var title: String {
        if pending { return chat.incoming ? "Du entscheidest, wer dir schreibt" : "Anfrage gesendet" }
        return chat.status == "blocked" ? "Kontakt blockiert" : "Gespräch nicht verfügbar"
    }
    private var explanation: String {
        if pending {
            return chat.incoming ? "\(chat.peer.name) möchte mit dir schreiben. Nachrichten sind erst nach deiner Annahme möglich." :
                "Sobald \(chat.peer.name) annimmt, könnt ihr hier schreiben. Du musst keine weitere Anfrage senden."
        }
        return chat.status == "blocked" ? "Nachrichten sind gesperrt. Entsperren ist derzeit nicht verfügbar." :
            "Aktualisiere das Gespräch, um den aktuellen Status zu laden."
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: pending ? "person.crop.circle.badge.questionmark" : "hand.raised")
                .font(.title2).foregroundStyle(AppColors.accent(for: scheme)).accessibilityHidden(true)
            Text(title).font(.headline).foregroundStyle(AppColors.text(for: scheme)).accessibilityAddTraits(.isHeader)
            Text(explanation).font(AppTypography.body).foregroundStyle(AppColors.secondaryText(for: scheme))
                .fixedSize(horizontal: false, vertical: true)
            if pending {
                if chat.incoming {
                    Button("Anfrage annehmen", action: onAccept).buttonStyle(.borderedProminent)
                        .disabled(busy || accountDisabled)
                }
                Button("Kontakt blockieren", role: .destructive, action: onBlock)
                    .buttonStyle(.bordered).disabled(busy)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading).padding(16)
        .skydownPanelSurface(colorScheme: scheme, cornerRadius: 18, appearance: .quiet)
    }
}

struct DirectChatEmptyConversation: View {
    let busy: Bool
    let failed: Bool
    @Environment(\.colorScheme) private var scheme
    var body: some View {
        SkydownStatePanel(
            title: busy ? "Nachrichten werden geladen …" : failed ? "Noch keine Nachrichten sichtbar" : "Euer Gespräch beginnt hier",
            message: busy ? "Der Verlauf wird abgerufen. Bitte warte einen Moment." : failed
                ? "Prüfe den Hinweis über dem Gespräch. Eine fehlgeschlagene Aktion wird nicht automatisch wiederholt."
                : "Sag Hallo. Deine Nachricht wird erst gesendet, wenn du auf den Sendepfeil tippst.",
            colorScheme: scheme,
            systemImage: failed ? "exclamationmark.bubble" : "bubble.left.and.bubble.right",
            isLoading: busy,
            tone: failed && !busy ? .error : .neutral
        )
        .padding(.vertical, 8)
    }
}
