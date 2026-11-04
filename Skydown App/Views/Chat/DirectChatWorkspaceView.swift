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
                            .navigationTitle("Chats")
                    } else {
                        ContentUnavailableView("Bitte erneut anmelden", systemImage: "person.crop.circle",
                            description: Text("Dieser Chatbereich gehört zu einer anderen Anmeldung."))
                    }
                }
            }
        }
        .task(id: "\(contextKey)|\(workspace.accountRevision)") {
            guard accountMatches, !Task.isCancelled else { return }
            workspace.prepare(uid: uid, epoch: epoch)
        }
    }
}
