import SwiftUI

/// Searches and slices only the supplied loaded window. Paging never fetches or reloads data.
struct AIConversationSessionBrowser: View {
    let contextKey: String
    let sessions: [AIScriptHistorySessionSummary]
    let activeSessionID: UUID?
    let isBusy: Bool
    let accent: Color
    let colorScheme: ColorScheme
    let onSelectSession: (UUID) -> Void
    /// Einzelnen Chat löschen (per Gedrückthalten); nil blendet die Aktion aus.
    var onDeleteSession: ((AIScriptHistorySessionSummary) -> Void)? = nil
    @State private var state = AIConversationSessionWindowState(contextKey: "")

    private var scoped: AIConversationSessionWindowState { state.scoped(to: contextKey) }
    /// Leere Chats (Standardtitel, nie eine Nachricht) erscheinen nicht im Verlauf – außer dem gerade offenen.
    private var listed: [AIScriptHistorySessionSummary] {
        sessions.filter { $0.id == activeSessionID || !($0.title == AIScriptHistoryStore.defaultSessionTitle
            && $0.preview.isEmpty && $0.promptCount == 0) }
    }
    private var window: AIConversationSessionWindow {
        .init(items: listed.map { .init(id: $0.id.uuidString, title: $0.title) },
              query: scoped.query, requestedPage: scoped.page)
    }
    private var visibleSessions: [AIScriptHistorySessionSummary] {
        let ids = Set(window.visibleIDs)
        return listed.filter { ids.contains($0.id.uuidString) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Eine Suchzeile statt Überschrift + Feldtitel + Platzhalter (Owner 04.12.); erst ab mehreren Chats.
            if listed.count > 4 {
                HStack(spacing: SkydownLayout.stackSpacingPill) {
                    Image(systemName: "magnifyingglass").foregroundStyle(AppColors.secondaryText(for: colorScheme))
                        .accessibilityHidden(true)
                    TextField(AppLocalized.text("ai.sessions.search", fallback: "Find a chat"),
                              text: Binding(get: { scoped.query }, set: { state = scoped.searching($0) }))
                        .submitLabel(.search).autocorrectionDisabled()
                }
                .padding(.horizontal, 14).frame(minHeight: SkydownLayout.minimumTouchTarget)
                .background(AppColors.secondaryBackground(for: colorScheme).opacity(0.6), in: Capsule())
                .padding(.bottom, SkydownLayout.stackSpacingPill)
            }
            if window.pageCount > 1 {
                SkydownPageControls(page: Binding(get: { window.currentPage }, set: { state = scoped.moving(to: $0) }),
                    pageCount: window.pageCount).disabled(isBusy)
            }
            if window.resultCount == 0 {
                SkydownStatePanel(title: AppLocalized.text("ai.sessions.list_title", fallback: "Chats"),
                    message: sessions.isEmpty
                        ? AppLocalized.text("ai.sessions.loaded_empty", fallback: "No chats in the loaded history.")
                        : AppLocalized.text("ai.sessions.no_match", fallback: "No matching chats. Try another title."),
                    colorScheme: colorScheme, systemImage: "bubble.left.and.bubble.right",
                    statusIndicator: AnyView(SkydownLottieAccent(kind: .guidance, tint: accent)
                        .frame(width: 24, height: 24).transaction { $0.animation = nil }))
                    .id(contextKey + (sessions.isEmpty ? ".empty" : ".no-match"))
            } else {
                ForEach(visibleSessions) { session in
                    Button { onSelectSession(session.id) } label: {
                        AIConversationSessionRow(session: session, isSelected: session.id == activeSessionID,
                            accent: accent, colorScheme: colorScheme)
                    }
                    .buttonStyle(.plain).disabled(isBusy)
                    .contextMenu {
                        if let onDeleteSession, !isBusy {
                            Button(AppLocalized.text("ai.sessions.delete", fallback: "Delete"), systemImage: "trash",
                                   role: .destructive) { onDeleteSession(session) }
                        }
                    }
                    .accessibilityValue(session.id == activeSessionID
                        ? AppLocalized.text("ai.sessions.active_chat", fallback: "Active chat") : "")
                }
            }
        }
        .onChange(of: contextKey) { _, _ in state = state.scoped(to: contextKey) }
        .onChange(of: sessions) { _, _ in state = scoped.clamped(to: window) }
    }
}
