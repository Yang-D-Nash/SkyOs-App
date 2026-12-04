import SwiftUI

/// Shared, explicit paging controls; no network or mutation logic in presentation.
struct AIHistoryLoadingControls: View {
    @ObservedObject var history: AIConversationHistoryWindow
    let colorScheme: ColorScheme
    let isBusy: Bool
    var thread = false

    var body: some View {
        let reading = thread ? history.isLoadingThread : history.isLoading
        VStack(alignment: .leading, spacing: 8) {
            if !thread {
                if history.isCached {
                    Text(AppLocalized.text("ai.history.cached", fallback: "Showing local history. More pages need a connection."))
                        .font(.inter(.caption))
                        .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                }
            }
            if !reading, let error = thread ? history.threadError : history.errorMessage {
                SkydownStatePanel(title: "Verlauf konnte nicht geladen werden",
                    message: error + "\n\nDer Wiederholungsbutton lädt nur den Verlauf, keine neue KI-Antwort.",
                    colorScheme: colorScheme, systemImage: "exclamationmark.bubble", tone: .error,
                    statusIndicator: AnyView(SkydownLottieAccent(kind: .attention, tint: AppColors.error(for: colorScheme))
                        .frame(width: 24, height: 24).transaction { $0.animation = nil }))
            }
            if reading {
                SkydownStatePanel(title: thread ? "Ältere Nachrichten werden geladen" : "Chats werden geladen",
                    message: "Hier wird nur dein Verlauf abgerufen. Es wird keine neue KI-Antwort angefordert.",
                    colorScheme: colorScheme, systemImage: "clock", isLoading: true,
                    activityIndicator: AnyView(SkydownLottieAccent(kind: .pending, tint: AppColors.accent(for: colorScheme))
                        .frame(width: 28, height: 20).transaction { $0.animation = nil }))
            } else if (thread ? history.threadError : history.errorMessage) != nil {
                Button {
                    if thread { Task { await history.loadOlderMessages() } }
                    else { Task { await history.retry() } }
                } label: {
                    Label(AppLocalized.text("ai.history.retry", fallback: "Try again"), systemImage: "arrow.clockwise")
                        .font(.inter(.subheadline).weight(.semibold))
                        .frame(minHeight: SkydownLayout.minimumTouchTarget)
                }.disabled(isBusy)
            } else if thread ? history.canLoadOlderMessages : history.canLoadMore {
                Button {
                    Task {
                        if thread { await history.loadOlderMessages() }
                        else { await history.loadMore() }
                    }
                } label: {
                    Label(AppLocalized.text(thread ? "ai.history.older_messages" : "ai.history.more_chats",
                                            fallback: thread ? "Load older messages" : "Load more history"),
                          systemImage: "clock.arrow.circlepath")
                        .font(.inter(.subheadline).weight(.semibold))
                }
                .frame(minHeight: SkydownLayout.minimumTouchTarget)
                .disabled(isBusy)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
