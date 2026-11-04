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
    @State private var state = AIConversationSessionWindowState(contextKey: "")

    private var scoped: AIConversationSessionWindowState { state.scoped(to: contextKey) }
    private var window: AIConversationSessionWindow {
        .init(items: sessions.map { .init(id: $0.id.uuidString, title: $0.title) },
              query: scoped.query, requestedPage: scoped.page)
    }
    private var visibleSessions: [AIScriptHistorySessionSummary] {
        let ids = Set(window.visibleIDs)
        return sessions.filter { ids.contains($0.id.uuidString) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
            Text(AppLocalized.text("ai.sessions.list_title", fallback: "Chats"))
                .font(AppTypography.cardTitle).foregroundStyle(accent).accessibilityAddTraits(.isHeader)
            SkydownTextInput(title: AppLocalized.text("ai.sessions.search", fallback: "Find a chat"),
                text: Binding(get: { scoped.query }, set: { state = scoped.searching($0) }),
                colorScheme: colorScheme, placeholder: AppLocalized.text("ai.sessions.search", fallback: "Find a chat"))
                .submitLabel(.search)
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
                    .buttonStyle(SkydownTactileButtonStyle()).disabled(isBusy)
                    .accessibilityValue(session.id == activeSessionID
                        ? AppLocalized.text("ai.sessions.active_chat", fallback: "Active chat") : "")
                }
            }
        }
        .onChange(of: contextKey) { _, _ in state = state.scoped(to: contextKey) }
        .onChange(of: sessions) { _, _ in state = scoped.clamped(to: window) }
    }
}
