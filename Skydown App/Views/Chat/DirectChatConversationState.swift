import SwiftUI

/// Relationship presentation only; actions remain server-authorized in the feature store.
struct DirectChatRelationshipCard: View {
    let chat: DirectChatSummary
    let busy: Bool
    let accountDisabled: Bool
    let onAccept: () -> Void
    let onBlock: () -> Void
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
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
            SkydownLottieAccent(kind: busy ? .pending : pending ? .guidance : .attention,
                tint: !busy && !pending ? AppColors.error(for: scheme) : AppColors.accent(for: scheme))
                .frame(width: 24, height: 24).transition(.identity).transaction { $0.animation = nil }
            Text(title).font(.headline).foregroundStyle(AppColors.text(for: scheme)).accessibilityAddTraits(.isHeader)
                .contentTransition(.opacity).animation(reduceMotion ? nil : SkydownMotion.statusTransition, value: title)
            Text(explanation).font(AppTypography.body).foregroundStyle(AppColors.secondaryText(for: scheme))
                .fixedSize(horizontal: false, vertical: true)
                .contentTransition(.opacity).animation(reduceMotion ? nil : SkydownMotion.statusTransition, value: explanation)
            if pending {
                if chat.incoming {
                    SkydownBrandActionButton(title: "Anfrage annehmen", accent: AppColors.accent(for: scheme),
                        colorScheme: scheme, isEnabled: !busy && !accountDisabled, verticalPadding: 14) {
                        guard pending, chat.incoming, !busy, !accountDisabled else { return }
                        onAccept()
                    }
                }
                SkydownBrandActionButton(title: "Kontakt blockieren", accent: AppColors.error(for: scheme),
                    colorScheme: scheme, role: .muted, isEnabled: !busy, verticalPadding: 14) {
                    guard pending, !busy else { return }
                    onBlock()
                }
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
            title: busy ? "Gespräch wird aktualisiert …" : failed ? "Noch keine Nachrichten sichtbar" : "Euer Gespräch beginnt hier",
            message: busy ? "Bitte warte auf die Rückmeldung des laufenden Vorgangs." : failed
                ? "Prüfe den Hinweis über dem Gespräch. Eine fehlgeschlagene Aktion wird nicht automatisch wiederholt."
                : "Sag Hallo. Deine Nachricht wird erst gesendet, wenn du auf den Sendepfeil tippst.",
            colorScheme: scheme,
            systemImage: failed ? "exclamationmark.bubble" : "bubble.left.and.bubble.right",
            isLoading: busy,
            tone: failed && !busy ? .error : .neutral,
            activityIndicator: busy ? indicator : nil,
            statusIndicator: busy ? nil : indicator
        )
        .padding(.vertical, 8)
    }

    private var indicator: AnyView {
        AnyView(SkydownLottieAccent(kind: busy ? .pending : failed ? .attention : .guidance,
            tint: failed && !busy ? AppColors.error(for: scheme) : AppColors.accent(for: scheme))
            .frame(width: 24, height: 24).transition(.identity).transaction { $0.animation = nil })
    }
}
