import SwiftUI

struct SupportConversationView: View {
    let item: SupportRequestItem
    let world: SkydownAtmosphereWorld
    @StateObject private var store: SupportConversationStore
    @State private var draft = ""
    @State private var sending = false
    @State private var pendingLeave: ChatWorkspaceLeaveRequest?
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dismiss) private var dismiss
    private var context: ChatWorkspaceContext { .init(id: item.id, accessRevision: store.accountRevision) }
    private func leave() {
        switch ChatWorkspaceLeaveRequest.outcome(draft: draft, busy: sending) {
        case .blocked: return
        case .leave: dismiss()
        case .confirmDiscard: pendingLeave = .init(context: context, draft: draft)
        }
    }

    init(uid: String, item: SupportRequestItem, world: SkydownAtmosphereWorld = .connection) {
        self.item = item
        self.world = world
        _store = StateObject(wrappedValue: SupportConversationStore(id: item.id,
            service: FirebaseSupportRequestService(uid: uid)))
    }

    var body: some View {
        List {
            SupportConversationSummary(title: item.title, details: item.body, status: store.status)
                .id(item.id)
                .listRowBackground(Color.clear).listRowInsets(EdgeInsets())
            Section {
                Button(AppLocalized.text("home.dailyops.refresh", fallback: "Aktualisieren")) { Task { await store.load() } }.disabled(store.busy)
                if store.busy || store.error != nil {
                    SupportOperationFeedback(busy: store.busy, error: store.error, colorScheme: scheme,
                        busyTitle: sending ? AppLocalized.text("support.states.sending", fallback: "Sending message") : AppLocalized.text("support.states.loading_thread", fallback: "Loading conversation"),
                        busyMessage: AppLocalized.text("support.states.wait_thread", fallback: "Please wait. An immediate reply is not guaranteed."),
                        recoveryMessage: AppLocalized.text("support.states.refresh_thread", fallback: "Refresh the conversation before retrying. Do not resend a confirmed message."))
                }
                Link(AppLocalized.text("chat.support_conversation.alternatively_by_email", fallback: "Alternativ per E-Mail"), destination: URL(string: "mailto:skydownent@gmail.com")!)
            }
            if !store.busy && store.error == nil && store.messages.isEmpty && store.status == "in_progress" {
                SkydownStatePanel(title: AppLocalized.text("support.states.empty_thread", fallback: "No messages yet"), message: AppLocalized.text("support.states.accepted", fallback: "Support has taken the request. This does not mean an agent is online."), colorScheme: scheme, systemImage: "bubble.left.and.bubble.right")
            }
            if store.cursor != nil {
                Button(AppLocalized.text("ai.history.older_messages", fallback: "Ältere Nachrichten laden")) { Task { await store.load(older: true) } }.disabled(store.busy)
            }
            ForEach(store.messages) { message in
                DirectChatMessageBubble(message: message, peerName: AppLocalized.text("support.states.peer", fallback: "Support"), startsDay: false)
                    .listRowBackground(Color.clear).listRowSeparator(.hidden)
            }
        }
        .scrollContentBackground(.hidden)
        .background(SkydownScreenBackground(colorScheme: scheme, world: world))
        .skydownNavigationChrome(colorScheme: scheme)
        .navigationTitle(AppLocalized.text("support.experience.conversation", fallback: "Support conversation"))
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .interactiveDismissDisabled(sending || !draft.isEmpty)
        .toolbar { ToolbarItem(placement: .cancellationAction) { Button(AppLocalized.text("videohub.viewer.back", fallback: "Zurück"), action: leave).disabled(sending) } }
        .scrollDismissesKeyboard(.interactively)
        .background(ChatWorkspaceDiscardConfirmation(pending: $pendingLeave, busy: sending,
            canDiscard: { $0.canDiscard(context: context, draft: draft, busy: sending) },
            onDiscard: { draft = ""; dismiss() }))
        .safeAreaInset(edge: .bottom) {
            if store.canSend {
                DirectChatComposer(draft: $draft, busy: store.busy, sending: sending) {
                    let submitted = draft
                    sending = true
                    Task {
                        defer { sending = false }
                        if await store.send(text: submitted), draft == submitted { draft = "" }
                    }
                }
            }
        }
        .task { await store.load() }
        .onChange(of: store.accountRevision) { _, _ in draft = ""; sending = false; pendingLeave = nil; dismiss() }
    }
}
