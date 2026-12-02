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
        case .working: return AppLocalized.text("chat.inbox.working", fallback: "Your action is in progress")
        case .unavailable: return AppLocalized.text("chat.inbox.unavailable", fallback: "Chats are not ready yet")
        case .noResults: return AppLocalized.text("chat.inbox.no_results", fallback: "No matching chats")
        case .empty: return AppLocalized.text("chat.inbox.empty", fallback: "Your conversations start here")
        }
    }
    private var message: String {
        switch mode {
        case .working: return AppLocalized.text("chat.inbox.working_body", fallback: "Please wait for confirmation before trying again.")
        case .unavailable: return AppLocalized.text("chat.inbox.unavailable_body", fallback: "The chat list is not fully available. Check the notice above for details and next steps.")
        case .noResults: return AppLocalized.text("chat.inbox.search_body", fallback: "Search covers loaded chats only. Try another name or clear the search.") + moreMessage
        case .empty: return AppLocalized.text("chat.inbox.empty_body", fallback: "Enter an exact chat name to send a request. You can chat once it is accepted.") + moreMessage
        }
    }
    private var moreMessage: String {
        hasMore ? " " + AppLocalized.text("chat.inbox.more_body", fallback: "More chats can be loaded below.") : ""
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
            actionTitle: mode.canClearSearch ? AppLocalized.text("chat.inbox.clear_search", fallback: "Clear search")
                : mode.canCompose(allowed: canCompose) ? AppLocalized.text("chat.inbox.start", fallback: "Start a conversation") : nil,
            action: mode.canClearSearch ? onClearSearch : mode.canCompose(allowed: canCompose) ? onCompose : nil,
            tone: mode == .unavailable ? .error : .neutral,
            activityIndicator: mode == .working ? indicator : nil,
            statusIndicator: mode == .working ? nil : indicator)
            .id(mode)
    }
}
