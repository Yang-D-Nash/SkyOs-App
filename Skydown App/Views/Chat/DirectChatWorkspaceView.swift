import SwiftUI

/// Uses the app-owned RAM workspace only for the exact current account and login generation.
struct DirectChatWorkspaceView: View {
    @ObservedObject var workspace: DirectChatWorkspace
    let uid: String
    let epoch: UUID
    var isOwner = false
    var canSupport = false
    var initialChat: DirectChatSummary?
    @EnvironmentObject private var authManager: AuthManager
    @Environment(\.colorScheme) private var scheme

    private var accountMatches: Bool {
        authManager.userSession?.id == uid && authManager.currentSessionIdentity == epoch
    }
    private var contextKey: String { "\(uid)|\(epoch.uuidString)" }

    var body: some View {
        Group {
            if accountMatches, let store = workspace.store(uid: uid, epoch: epoch) {
                DirectChatView(uid: uid, store: store, isOwner: isOwner,
                    canSupport: canSupport, initialChat: initialChat)
                    .id(contextKey)
            } else {
                NavigationStack {
                    if accountMatches {
                        DirectChatConnectionStatus(loading: true).padding()
                            .navigationTitle(AppLocalized.text("ai.sessions.list_title", fallback: "Chats"))
                    } else {
                        ContentUnavailableView(AppLocalized.text("chat.direct_chat_workspace.please_sign_in_again", fallback: "Bitte erneut anmelden"), systemImage: "person.crop.circle",
                            description: Text(AppLocalized.text("chat.direct_chat_workspace.this_chat_area_belongs", fallback: "Dieser Chatbereich gehört zu einer anderen Anmeldung.")))
                    }
                }
            }
        }
        // Opaque sheet: the translucent system sheet must not let the screen behind flash through
        // while a conversation zooms open or closes.
        .presentationBackground(AppColors.primaryBackground(for: scheme))
        .task(id: "\(contextKey)|\(workspace.accountRevision)") {
            guard accountMatches, !Task.isCancelled else { return }
            workspace.prepare(uid: uid, epoch: epoch)
        }
    }
}
