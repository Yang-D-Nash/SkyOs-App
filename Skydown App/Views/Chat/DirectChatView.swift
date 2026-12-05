import SwiftUI

/// Native, text-first messenger surface. No fabricated chats, read receipts or online indicators.
struct DirectChatView: View {
    @ObservedObject private var store: DirectChatStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme
    @State private var name = ""
    @State private var handle = ""
    @State private var recipient = ""
    @State private var search = ""
    @State private var composing = false
    @State private var showingInfo = false
    private let uid: String
    private let isOwner: Bool
    private let canSupport: Bool
    private let initialChat: DirectChatSummary?
    @State private var openingInitial = false
    @State private var consumedInitial = false

    init(uid: String, store: DirectChatStore, isOwner: Bool = false, canSupport: Bool = false, initialChat: DirectChatSummary? = nil) {
        self.uid = uid
        self.isOwner = isOwner
        self.canSupport = isOwner || canSupport
        self.initialChat = initialChat
        self.store = store
    }

    private var filtered: [DirectChatSummary] {
        let term = search.trimmingCharacters(in: .whitespacesAndNewlines)
        return store.chats.filter {
            term.isEmpty || $0.peer.name.localizedCaseInsensitiveContains(term) ||
                $0.peer.handle.localizedCaseInsensitiveContains(term)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                if let error = store.error {
                    Section {
                        DirectChatNotice(message: error, loadFailure: !store.ready)
                            .listRowBackground(Color.clear).listRowSeparator(.hidden)
                        SkydownBrandActionButton(title: AppLocalized.text("ai.history.retry", fallback: "Erneut versuchen"), systemImage: "arrow.clockwise",
                            accent: AppColors.accent(for: scheme), colorScheme: scheme, role: .muted,
                            isEnabled: !store.busy, expandToFullWidth: false) {
                            Task { if store.ready && store.profile != nil { await store.refreshInbox() } else { await store.load() } }
                        }
                        .listRowBackground(Color.clear).listRowSeparator(.hidden)
                    }
                }
                // A confirmed realtime inbox implies an allowed account (rules), so rows may precede the profile.
                if !store.ready && !store.inboxLoaded {
                    if store.error == nil { DirectChatInboxSkeleton() }
                } else if store.ready && store.profile == nil {
                    Section(AppLocalized.text("chat.direct_chat.your_chat_profile", fallback: "Dein Chatprofil")) {
                        TextField(AppLocalized.text("chat.direct_chat.display_name", fallback: "Anzeigename"), text: $name)
                            .textContentType(.nickname)
                        TextField(AppLocalized.text("chat.direct_chat.chat_name_e_g", fallback: "Chatname, z. B. skydown_22"), text: $handle)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                        Text(AppLocalized.text("chat.direct_chat.your_chat_name_is", fallback: "Dein Chatname ist zum Teilen bestimmt. Er ist hier zunächst nicht änderbar. Deine E-Mail und Telefonnummer werden nicht angezeigt."))
                            .font(.footnote).foregroundStyle(.secondary)
                        Button(AppLocalized.text("chat.direct_chat.create_chat_profile", fallback: "Chatprofil erstellen")) {
                            Task { await store.setup(handle: handle, name: name) }
                        }
                        .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || handle.count < 4)
                    }
                } else {
                    if let profile = store.profile {
                        if profile.disabled {
                            Label(AppLocalized.text("chat.direct_chat.your_chat_account_is", fallback: "Dein Chatkonto ist gesperrt. Bitte kontaktiere den Support."), systemImage: "hand.raised")
                                .foregroundStyle(.secondary)
                        }
                    }
                    if !store.inboxLoaded && store.profile?.disabled != true && store.liveError == nil {
                        DirectChatInboxSkeleton()
                    } else if !store.inboxLoaded && store.profile?.disabled != true {
                        DirectChatConnectionStatus(loading: store.liveError == nil, detail: store.liveError,
                            onRetry: { Task { await store.refreshInbox() } })
                            .listRowBackground(Color.clear).listRowSeparator(.hidden)
                    }
                    if store.inboxLoaded && filtered.isEmpty {
                        DirectChatInboxEmptyState(mode: .resolve(busy: store.busy,
                            failed: store.error != nil || store.profile?.disabled == true,
                            searching: !search.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty),
                            hasMore: store.inboxCursor != nil, canCompose: store.profile?.disabled != true,
                            onClearSearch: { search = "" }, onCompose: { store.prepareRequest(); composing = true })
                            .listRowBackground(Color.clear).listRowSeparator(.hidden)
                    }
                    chatSection("Gespräche", items: filtered.filter { $0.status == "active" })
                    chatSection("Anfragen", items: filtered.filter { $0.status == "pending" && $0.incoming })
                    chatSection("Gesendete Anfragen", items: filtered.filter { $0.status == "pending" && !$0.incoming })
                    chatSection("Blockiert", items: filtered.filter { $0.status == "blocked" })
                    if store.inboxCursor != nil {
                        Button(AppLocalized.text("chat.direct_chat.load_more_chats", fallback: "Weitere Chats laden")) { Task { await store.moreChats() } }
                    }
                }
            }
            .listStyle(.plain)
            .searchable(text: $search, prompt: "Chats durchsuchen")
            .scrollContentBackground(.hidden)
            .background(SkydownScreenBackground(colorScheme: scheme, world: .connection))
            .containerBackground(AppColors.primaryBackground(for: scheme), for: .navigation)
            .navigationTitle(AppLocalized.text("ai.sessions.list_title", fallback: "Chats")).skydownNavigationChrome(colorScheme: scheme)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(AppLocalized.text("common.close", fallback: "Schließen"), systemImage: "xmark") { dismiss() }
                        .labelStyle(.iconOnly).frame(minWidth: 44, minHeight: 44)
                }
                ToolbarItem(placement: .primaryAction) {
                    Button(AppLocalized.text("ai.sessions.new", fallback: "Neuer Chat"), systemImage: "square.and.pencil") { store.prepareRequest(); composing = true }
                        .labelStyle(.iconOnly).frame(minWidth: 44, minHeight: 44)
                        .disabled(store.busy || store.profile == nil || store.profile?.disabled == true)
                }
                ToolbarItem(placement: .primaryAction) {
                    Button(AppLocalized.text("chat.direct_chat_conversation.chat_info_help", fallback: "Chat-Info & Hilfe"), systemImage: "info.circle") { showingInfo = true }
                        .labelStyle(.iconOnly).frame(minWidth: 44, minHeight: 44)
                }
            }
            .refreshable { if store.ready && store.profile != nil { await store.refreshInbox() } else { await store.load() } }
            .task {
                let revision = store.accountRevision
                await store.loadIfNeeded()
                guard !Task.isCancelled, revision == store.accountRevision else { return }
                if initialChat != nil && !consumedInitial { consumedInitial = true; openingInitial = true }
            }
            .navigationDestination(isPresented: $openingInitial) {
                if let initialChat { DirectChatConversationView(store: store, original: initialChat, onInfo: { showingInfo = true }) }
            }
            .modifier(DirectChatLiveLifecycle(store: store))
            .sheet(isPresented: $showingInfo) {
                DirectChatInfoSheet(uid: uid, store: store, isOwner: isOwner, canSupport: canSupport)
            }
            .sheet(isPresented: $composing) {
                DirectChatRequestSheet(recipient: $recipient, ownHandle: store.profile?.handle, busy: store.busy, error: store.error,
                    onSend: { Task { if await store.request(handle: recipient) { recipient = ""; composing = false } } },
                    onClose: { composing = false })
            }
        }
        .id(store.accountRevision)
        .onChange(of: isOwner) { _, owner in if !owner { showingInfo = false } }
        .onChange(of: store.accountRevision) { _, _ in
            name = ""; handle = ""; recipient = ""; search = ""
            composing = false; showingInfo = false
            openingInitial = false; consumedInitial = true
        }
    }

    @ViewBuilder
    private func chatSection(_ title: String, items: [DirectChatSummary]) -> some View {
        if !items.isEmpty {
            Section(title) {
                ForEach(items) { chat in
                    NavigationLink {
                        // Standard push: a zoom inside the Chats sheet let the Home screen behind flash through.
                        DirectChatConversationView(store: store, original: chat, onInfo: { showingInfo = true })
                    } label: {
                        DirectChatInboxRow(chat: chat, hasDraft: !(store.drafts[chat.id] ?? "").isEmpty)
                    }
                    .buttonStyle(SkydownTactileButtonStyle())
                    .listRowBackground(Color.clear)
                }
            }
        }
    }
}
