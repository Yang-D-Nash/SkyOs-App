import SwiftUI

/// Native, text-first messenger surface. No fabricated chats, read receipts or online indicators.
struct DirectChatView: View {
    @StateObject private var store: DirectChatStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme
    @State private var name = ""
    @State private var handle = ""
    @State private var recipient = ""
    @State private var search = ""
    @State private var composing = false
    @State private var moderating = false
    @State private var showingFAQ = false
    private let uid: String
    private let isOwner: Bool
    private let canSupport: Bool
    private let initialChat: DirectChatSummary?
    @State private var openingInitial = false
    @State private var consumedInitial = false

    init(uid: String, isOwner: Bool = false, canSupport: Bool = false, initialChat: DirectChatSummary? = nil) {
        self.uid = uid
        self.isOwner = isOwner
        self.canSupport = isOwner || canSupport
        self.initialChat = initialChat
        _store = StateObject(wrappedValue: DirectChatStore(service: FirebaseDirectChatService(uid: uid),
            liveService: FirebaseDirectChatLiveService(uid: uid)))
    }

    private var filtered: [DirectChatSummary] {
        store.chats.filter {
            search.isEmpty || $0.peer.name.localizedCaseInsensitiveContains(search) ||
                $0.peer.handle.localizedCaseInsensitiveContains(search)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                DirectChatInboxHeader(canCompose: !store.busy && store.profile != nil && store.profile?.disabled != true, compact: true,
                    onCompose: { store.prepareRequest(); composing = true })
                    .listRowInsets(EdgeInsets()).listRowBackground(Color.clear).listRowSeparator(.hidden)
                Section { DirectChatSupportLinks(uid: uid, canSupport: canSupport, onFAQ: { showingFAQ = true }) }
                if let error = store.error {
                    Section {
                        Label(error, systemImage: "exclamationmark.bubble")
                            .foregroundStyle(.secondary)
                        Button("Erneut versuchen") { Task { if store.ready && store.profile != nil { await store.refreshInbox() } else { await store.load() } } }
                    }
                }
                if !store.ready {
                    Section {
                        DirectChatConnectionStatus(loading: store.error == nil)
                    }
                } else if store.profile == nil {
                    Section("Dein Chatprofil") {
                        TextField("Anzeigename", text: $name)
                            .textContentType(.nickname)
                        TextField("Chatname, z. B. skydown_22", text: $handle)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                        Text("Dein Chatname ist zum Teilen bestimmt. Er ist hier zunächst nicht änderbar. Deine E-Mail und Telefonnummer werden nicht angezeigt.")
                            .font(.footnote).foregroundStyle(.secondary)
                        Button("Chatprofil erstellen") {
                            Task { await store.setup(handle: handle, name: name) }
                        }
                        .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || handle.count < 4)
                    }
                } else {
                    if let profile = store.profile {
                        if profile.disabled {
                            Label("Dein Chatkonto ist gesperrt. Bitte kontaktiere den Support.", systemImage: "hand.raised")
                                .foregroundStyle(.secondary)
                        }
                        Section {
                            ShareLink(item: profile.handle) {
                                Label("@\(profile.handle)", systemImage: "square.and.arrow.up")
                            }
                        } footer: {
                            Text("Teile deinen exakten Chatnamen. Kein öffentliches Nutzerverzeichnis.")
                        }
                    }
                    if !store.inboxLoaded && store.profile?.disabled != true {
                        DirectChatConnectionStatus(loading: store.inboxLoading, detail: store.liveError,
                            onRetry: { Task { await store.refreshInbox() } })
                    }
                    if store.inboxLoaded && filtered.isEmpty {
                        ContentUnavailableView(search.isEmpty ? "Noch keine Gespräche" : "Kein Treffer",
                                               systemImage: "bubble.left.and.bubble.right",
                                               description: Text(search.isEmpty ? "Starte mit einem Chatnamen. Neue Kontakte erscheinen zuerst als Anfrage." : "Die Suche durchsucht die bereits geladenen Chats."))
                    }
                    chatSection("Anfragen", items: filtered.filter { $0.status == "pending" && $0.incoming })
                    chatSection("Gespräche", items: filtered.filter { $0.status == "active" })
                    chatSection("Gesendete Anfragen", items: filtered.filter { $0.status == "pending" && !$0.incoming })
                    chatSection("Blockiert", items: filtered.filter { $0.status == "blocked" })
                    if store.inboxCursor != nil {
                        Button("Weitere Chats laden") { Task { await store.moreChats() } }
                    }
                    Section {
                        Label("Cloud-Chat · nicht Ende-zu-Ende-verschlüsselt", systemImage: "info.circle")
                            .font(.footnote).foregroundStyle(.secondary)
                        Text("Live-Aktualisierung bei geöffneter Ansicht. Push und Lesebestätigungen sind noch nicht verfügbar.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                }
            }
            .searchable(text: $search, prompt: "Geladene Chats durchsuchen")
            .scrollContentBackground(.hidden)
            .background(SkydownScreenBackground(colorScheme: scheme, world: .connection))
            .navigationTitle("Chats").skydownNavigationChrome(colorScheme: scheme)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schließen", systemImage: "xmark") { dismiss() }
                        .labelStyle(.iconOnly).frame(minWidth: 44, minHeight: 44)
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("Neuer Chat", systemImage: "square.and.pencil") { store.prepareRequest(); composing = true }
                        .labelStyle(.iconOnly).frame(minWidth: 44, minHeight: 44)
                        .disabled(store.busy || store.profile == nil || store.profile?.disabled == true)
                }
                if isOwner {
                    ToolbarItem(placement: .primaryAction) {
                        Button("Chat-Meldungen", systemImage: "flag") { moderating = true }
                            .labelStyle(.iconOnly).frame(minWidth: 44, minHeight: 44)
                    }
                }
            }
            .refreshable { if store.ready && store.profile != nil { await store.refreshInbox() } else { await store.load() } }
            .task { await store.load(); if initialChat != nil && !consumedInitial { consumedInitial = true; openingInitial = true } }
            .navigationDestination(isPresented: $openingInitial) {
                if let initialChat { DirectChatConversationView(store: store, original: initialChat) }
            }
            .modifier(DirectChatLiveLifecycle(store: store))
            .sheet(isPresented: $moderating) { ChatModerationView(uid: uid).id(uid) }
            .sheet(isPresented: $showingFAQ) { AppFAQView() }
            .sheet(isPresented: $composing) {
                DirectChatRequestSheet(recipient: $recipient, ownHandle: store.profile?.handle, busy: store.busy, error: store.error,
                    onSend: { Task { if await store.request(handle: recipient) { recipient = ""; composing = false } } },
                    onClose: { composing = false })
            }
        }
        .id(store.accountRevision)
        .onChange(of: isOwner) { _, owner in if !owner { moderating = false } }
        .onChange(of: store.accountRevision) { _, _ in
            name = ""; handle = ""; recipient = ""; search = ""
            composing = false; moderating = false; showingFAQ = false
            openingInitial = false; consumedInitial = true
        }
    }

    @ViewBuilder
    private func chatSection(_ title: String, items: [DirectChatSummary]) -> some View {
        if !items.isEmpty {
            Section(title) {
                ForEach(items) { chat in
                    NavigationLink {
                        DirectChatConversationView(store: store, original: chat)
                    } label: {
                        DirectChatInboxRow(chat: chat, hasDraft: !(store.drafts[chat.id] ?? "").isEmpty)
                    }
                }
            }
        }
    }
}

struct DirectChatConversationView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var store: DirectChatStore
    let original: DirectChatSummary
    @State private var reportReason = ""
    @State private var reporting = false
    @State private var confirmingBlock = false
    @State private var followingLatest = true
    @State private var selectedSearchID: String?
    @State private var timelinePosition = DirectChatTimelinePosition()

    private var chat: DirectChatSummary { store.chats.first { $0.id == original.id } ?? original }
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
                if store.messageCursor != nil {
                    Button("Ältere Nachrichten laden") { Task { await store.open(chat, older: true) } }
                        .disabled(store.busy).listRowBackground(Color.clear)
                }
                ForEach(Array(store.messages.enumerated()), id: \.element.id) { index, message in
                    DirectChatMessageBubble(message: message, peerName: chat.peer.name,
                        startsDay: index == 0 || !Calendar.current.isDate(store.messages[index - 1].sentAt, inSameDayAs: message.sentAt), highlighted: selectedSearchID == message.id)
                    .listRowBackground(Color.clear).listRowSeparator(.hidden)
                    .id(message.id)
                }
                if store.messages.isEmpty {
                    DirectChatEmptyConversation(busy: store.busy || (!store.liveConnected && store.liveError == nil),
                        failed: store.error != nil || store.liveError != nil).listRowBackground(Color.clear).listRowSeparator(.hidden)
                } else if store.busy && !store.sending {
                    ProgressView("Aktualisieren …").listRowBackground(Color.clear).listRowSeparator(.hidden)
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
        .scrollDismissesKeyboard(.interactively)
        .defaultScrollAnchor(.bottom)
        .overlay(alignment: .bottomTrailing) {
            if (!followingLatest || selectedSearchID != nil) && !store.messages.isEmpty {
                Button {
                    selectedSearchID = nil; timelinePosition.reachedLatest()
                    withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { scroll.scrollTo("chat.bottom", anchor: .bottom) }
                } label: { Label(timelinePosition.hasNewMessages ? "Neue Nachrichten" : "Neueste Nachrichten", systemImage: "arrow.down") }
                .font(.caption.weight(.semibold)).padding(12)
                .background(.regularMaterial, in: Capsule()).padding()
            }
        }
        .onChange(of: store.messages.last?.id) { _, _ in
            guard timelinePosition.update(store.messages, followingLatest: followingLatest, sending: store.sending, searching: selectedSearchID != nil) else { return }
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { scroll.scrollTo("chat.bottom", anchor: .bottom) }
        }
        .navigationTitle(chat.peer.name)
        .navigationBarTitleDisplayMode(.inline)
        .refreshable { await store.open(chat) }
        .task(id: chat.id) { await store.open(chat) }
        .modifier(DirectChatLiveLifecycle(store: store, chat: chat))
        .modifier(DirectChatMessageSearch(messages: store.messages, enabled: chat.status == "active", scroll: scroll, selectedID: $selectedSearchID))
        .safeAreaInset(edge: .bottom) {
            if chat.status == "active" && store.profile?.disabled != true {
                DirectChatComposer(draft: draftBinding, busy: store.busy, sending: store.sending) {
                    let text = draft
                    Task { if await store.send(chat: chat, text: text) { store.clearDraft(chatID: original.id, ifMatching: text) } }
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .principal) {
                VStack(spacing: 2) {
                    Text(chat.peer.name).font(.headline).lineLimit(1)
                    Text("@\(chat.peer.handle)").font(.caption).foregroundStyle(.secondary).lineLimit(1)
                }.accessibilityElement(children: .combine)
            }
            ToolbarItem(placement: .primaryAction) {
                Menu("Chataktionen", systemImage: "ellipsis.circle") {
                    Button("Aktualisieren", systemImage: "arrow.clockwise") { Task { await store.open(chat) } }
                    Divider()
                    Button("Blockieren", systemImage: "hand.raised", role: .destructive) { confirmingBlock = true }
                    Button("Melden und blockieren", systemImage: "flag", role: .destructive) { reporting = true }
                }.disabled(store.busy)
            }
        }
        .confirmationDialog("Kontakt blockieren?", isPresented: $confirmingBlock, titleVisibility: .visible) {
            Button("Blockieren", role: .destructive) { Task { _ = await store.act("block", chat: chat) } }
        } message: { Text("Weitere Nachrichten werden gesperrt. Entsperren ist derzeit noch nicht verfügbar.") }
        .alert("Melden und blockieren", isPresented: $reporting) {
            TextField("Grund der Meldung", text: $reportReason)
            Button("Meldung senden", role: .destructive) {
                Task { _ = await store.act("report", chat: chat, reason: reportReason) }
            }.disabled(reportReason.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || reportReason.count > 500)
            Button("Abbrechen", role: .cancel) {}
        } message: {
            Text("Dein Grund und bis zu fünf letzte Nachrichten werden zur Prüfung übermittelt. Der Kontakt wird blockiert.")
        }
        }
    }
}
