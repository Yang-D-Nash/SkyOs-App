import SwiftUI

struct DirectChatConversationView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var store: DirectChatStore
    let original: DirectChatSummary
    var onInfo: (() -> Void)? = nil
    @State private var reportReason = ""
    @State private var reporting = false
    @State private var confirmingBlock = false
    @State private var followingLatest = true
    @State private var selectedSearchID: String?
    @State private var timelinePosition = DirectChatTimelinePosition()
    /// Opening stays visually calm: no loading panel for the first moment while cached messages arrive.
    @State private var settled = false

    private var chat: DirectChatSummary { store.chats.first { $0.id == original.id } ?? original }
    private var isSelected: Bool { store.selectedID == original.id }
    private var scopedMessages: [DirectChatMessage] { isSelected ? store.messages : [] }
    private var draft: String { store.drafts[original.id, default: ""] }
    private var draftBinding: Binding<String> {
        Binding(get: { store.drafts[original.id, default: ""] },
                set: { store.updateDraft(chatID: original.id, text: $0) })
    }

    var body: some View {
        ScrollViewReader { scroll in
        List {
            if let error = store.error {
                DirectChatNotice(message: error).listRowBackground(Color.clear).listRowSeparator(.hidden)
            }
            if chat.status != "active" {
                DirectChatRelationshipCard(chat: chat, busy: store.busy, accountDisabled: store.profile?.disabled == true,
                    onAccept: { Task {
                        if await store.act("accept", chat: chat), let accepted = store.chats.first(where: { $0.id == chat.id }) {
                            await store.open(accepted)
                        }
                    } }, onBlock: { confirmingBlock = true }).listRowBackground(Color.clear).listRowSeparator(.hidden)
            } else {
                if isSelected && store.messageCursor != nil {
                    Button(AppLocalized.text("ai.history.older_messages", fallback: "Ältere Nachrichten laden")) { Task { await store.open(chat, older: true) } }
                        .disabled(store.busy).listRowBackground(Color.clear)
                }
                if !scopedMessages.isEmpty && store.busy && !store.sending {
                    DirectChatHistoryActivity().listRowBackground(Color.clear).listRowSeparator(.hidden)
                }
                ForEach(Array(scopedMessages.enumerated()), id: \.element.id) { index, message in
                    DirectChatMessageBubble(message: message, peerName: chat.peer.name,
                        startsDay: index == 0 || !Calendar.current.isDate(scopedMessages[index - 1].sentAt, inSameDayAs: message.sentAt), highlighted: selectedSearchID == message.id,
                        joinsPrevious: DirectChatBubbleGrouping.joins(index > 0 ? scopedMessages[index - 1] : nil, message),
                        joinsNext: DirectChatBubbleGrouping.joins(message, index + 1 < scopedMessages.count ? scopedMessages[index + 1] : nil))
                    .listRowInsets(EdgeInsets(top: 1, leading: 14, bottom: 1, trailing: 14))
                    .listRowBackground(Color.clear).listRowSeparator(.hidden)
                    .id(message.id)
                }
                if scopedMessages.isEmpty && (settled || store.liveConnected || store.liveError != nil || store.error != nil) {
                    DirectChatEmptyConversation(busy: !isSelected || store.busy || (!store.liveConnected && store.liveError == nil),
                        failed: store.error != nil || store.liveError != nil).listRowBackground(Color.clear).listRowSeparator(.hidden)
                }
                Color.clear.frame(height: 1).id("chat.bottom")
                    .listRowBackground(Color.clear).listRowSeparator(.hidden)
                    .onAppear { followingLatest = true; timelinePosition.reachedLatest() }
                    .onDisappear { followingLatest = false }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(SkydownScreenBackground(colorScheme: scheme, world: .connection)).skydownNavigationChrome(colorScheme: scheme)
        .containerBackground(AppColors.primaryBackground(for: scheme), for: .navigation)
        .scrollDismissesKeyboard(.interactively)
        .defaultScrollAnchor(.bottom)
        .overlay(alignment: .bottomTrailing) {
            if (!followingLatest || selectedSearchID != nil) && !scopedMessages.isEmpty {
                Button {
                    selectedSearchID = nil; timelinePosition.reachedLatest()
                    withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { scroll.scrollTo("chat.bottom", anchor: .bottom) }
                } label: { Label(timelinePosition.hasNewMessages ? "Neue Nachrichten" : "Neueste Nachrichten", systemImage: "arrow.down") }
                .font(.caption.weight(.semibold)).padding(12)
                .skydownGlass(in: Capsule()).padding()
            }
        }
        .onChange(of: scopedMessages.last?.id) { previous, _ in
            guard timelinePosition.update(scopedMessages, followingLatest: followingLatest, sending: store.sending, searching: selectedSearchID != nil) else { return }
            // The first page lands at the bottom without a visible scroll jump; later messages glide in.
            withAnimation(reduceMotion || previous == nil ? nil : .easeOut(duration: 0.2)) { scroll.scrollTo("chat.bottom", anchor: .bottom) }
        }
        .navigationTitle(chat.peer.name)
        .navigationBarTitleDisplayMode(.inline)
        .refreshable { await store.refreshMessages(chat) }
        .task(id: chat.id) {
            settled = false
            async let opening: Void = store.open(chat)
            try? await Task.sleep(for: .milliseconds(600)); settled = true
            await opening
        }
        .modifier(DirectChatLiveLifecycle(store: store, chat: chat))
        .modifier(DirectChatMessageSearch(messages: scopedMessages, enabled: isSelected && chat.status == "active", scroll: scroll, selectedID: $selectedSearchID))
        .safeAreaInset(edge: .bottom) {
            if chat.status == "active" && store.profile?.disabled != true {
                let pending = store.unconfirmedText(chatID: chat.id)
                DirectChatComposer(draft: draftBinding, busy: store.busy || !isSelected,
                    sending: store.sendingChatID == chat.id,
                    unconfirmedText: pending, onRetry: {
                        guard let pending else { return }
                        Task { await store.send(chat: chat, text: pending) }
                    }) {
                    let text = draft
                    Task { await store.send(chat: chat, text: text) }
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .principal) {
                HStack(spacing: 8) {
                    Text(String(chat.peer.name.prefix(1)).uppercased()).font(.subheadline.weight(.semibold))
                        .foregroundStyle(scheme == .dark ? Color.black : Color.white)
                        .frame(width: 32, height: 32)
                        .background(LinearGradient(colors: [AppColors.accent(for: scheme), AppColors.accentMystic(for: scheme)],
                            startPoint: .topLeading, endPoint: .bottomTrailing), in: Circle())
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(chat.peer.name).font(.headline).lineLimit(1)
                        Text("@\(chat.peer.handle)").font(.caption).foregroundStyle(.secondary).lineLimit(1)
                    }
                }.accessibilityElement(children: .combine)
            }
            ToolbarItem(placement: .primaryAction) {
                Menu(AppLocalized.text("chat.direct_chat_conversation.chat_actions", fallback: "Chataktionen"), systemImage: "ellipsis.circle") {
                    Button(AppLocalized.text("home.dailyops.refresh", fallback: "Aktualisieren"), systemImage: "arrow.clockwise") { Task { await store.refreshMessages(chat) } }
                    if let onInfo { Button(AppLocalized.text("chat.direct_chat_conversation.chat_info_help", fallback: "Chat-Info & Hilfe"), systemImage: "info.circle", action: onInfo) }
                    Divider()
                    Button(AppLocalized.text("chat.direct_chat_conversation.block", fallback: "Blockieren"), systemImage: "hand.raised", role: .destructive) { confirmingBlock = true }
                    Button(AppLocalized.text("chat.direct_chat_conversation.report_and_block", fallback: "Melden und blockieren"), systemImage: "flag", role: .destructive) { reporting = true }
                }.disabled(store.busy)
            }
        }
        .confirmationDialog(AppLocalized.text("chat.direct_chat_conversation.block_contact", fallback: "Kontakt blockieren?"), isPresented: $confirmingBlock, titleVisibility: .visible) {
            Button(AppLocalized.text("chat.direct_chat_conversation.block", fallback: "Blockieren"), role: .destructive) { Task { _ = await store.act("block", chat: chat) } }
        } message: { Text(AppLocalized.text("chat.direct_chat_conversation.further_messages_will_be", fallback: "Weitere Nachrichten werden gesperrt. Entsperren ist derzeit noch nicht verfügbar.")) }
        .alert(AppLocalized.text("chat.direct_chat_conversation.report_and_block", fallback: "Melden und blockieren"), isPresented: $reporting) {
            TextField(AppLocalized.text("chat.direct_chat_conversation.reason_for_report", fallback: "Grund der Meldung"), text: $reportReason)
            Button(AppLocalized.text("chat.direct_chat_conversation.send_report", fallback: "Meldung senden"), role: .destructive) {
                Task { _ = await store.act("report", chat: chat, reason: reportReason) }
            }.disabled(store.busy || reportReason.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || reportReason.utf16.count > 500)
            Button(AppLocalized.text("common.cancel", fallback: "Abbrechen"), role: .cancel) {}
        } message: {
            Text(AppLocalized.text("chat.direct_chat_conversation.your_reason_and_up", fallback: "Dein Grund und bis zu fünf letzte Nachrichten werden zur Prüfung übermittelt. Der Kontakt wird blockiert."))
        }
        }
    }
}
