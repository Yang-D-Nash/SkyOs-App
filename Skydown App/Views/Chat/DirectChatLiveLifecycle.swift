import SwiftUI

/// Only foreground views hold subscriptions. No background polling or fabricated online state.
struct DirectChatLiveLifecycle: ViewModifier {
    @ObservedObject var store: DirectChatStore
    var chat: DirectChatSummary?
    @Environment(\.scenePhase) private var scenePhase
    @State private var visible = false

    private func connect() {
        guard visible, scenePhase == .active else { return }
        store.startLive(chat: chat)
    }

    func body(content: Content) -> some View {
        content
            .safeAreaInset(edge: .top, spacing: 0) {
                if store.profile != nil && store.profile?.disabled != true {
                HStack(spacing: 8) {
                    Image(systemName: store.liveConnected ? "bolt.horizontal.circle.fill" : "arrow.triangle.2.circlepath")
                    Text(store.liveError ?? (store.liveConnected ? "Live verbunden" : "Verbindung wird hergestellt …"))
                        .font(.caption).fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    if store.liveError != nil {
                        Button("Verbinden") { connect() }.font(.caption)
                            .frame(minHeight: 44)
                    }
                }
                .foregroundStyle(.secondary).padding(.horizontal).padding(.vertical, 4)
                .background(.regularMaterial)
                }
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
