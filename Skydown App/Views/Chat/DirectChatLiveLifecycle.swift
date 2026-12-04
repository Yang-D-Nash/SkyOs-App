import SwiftUI

/// Only foreground views hold subscriptions. No background polling or fabricated online state.
struct DirectChatLiveLifecycle: ViewModifier {
    @ObservedObject var store: DirectChatStore
    var chat: DirectChatSummary?
    @Environment(\.scenePhase) private var scenePhase
    @State private var visible = false
    /// A quick reconnect (cached rows first, server confirmation a moment later) must not flash a status bar.
    @State private var slowConnect = false

    private var showsStatus: Bool {
        guard visible, scenePhase == .active, store.profile != nil, store.profile?.disabled != true,
              store.liveError != nil || (!store.liveConnected && slowConnect) else { return false }
        if let chat {
            return store.selectedID == chat.id && (store.liveError != nil || !store.messages.isEmpty)
        }
        // The initial inbox already has one connection row in its content.
        return store.inboxLoaded
    }

    private func connect() {
        guard visible, scenePhase == .active else { return }
        store.startLive(chat: chat)
    }

    func body(content: Content) -> some View {
        content
            .safeAreaInset(edge: .top, spacing: 0) {
                if showsStatus {
                    DirectChatLiveStatus(connected: store.liveConnected, error: store.liveError, onReconnect: connect)
                }
            }
            .task(id: store.liveConnected) {
                slowConnect = false
                guard !store.liveConnected else { return }
                try? await Task.sleep(for: .milliseconds(1500))
                if !Task.isCancelled { slowConnect = true }
            }
            .onAppear { visible = true; connect() }
            .onDisappear { visible = false; store.stopLive(ifChatID: chat?.id) }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { connect() } else { store.stopLive(ifChatID: chat?.id) }
            }
            .onChange(of: store.ready) { _, ready in if ready { connect() } }
            .onChange(of: store.selectedID) { _, _ in if chat != nil { connect() } }
            .onChange(of: store.profile?.handle) { _, _ in connect() }
            .onChange(of: chat?.status) { _, _ in connect() }
    }
}
