import SwiftUI

/// Native, text-first messenger surface. No fabricated chats, read receipts or online indicators.
struct DirectChatView: View {
    @StateObject private var store: DirectChatStore
    @Environment(\.dismiss) private var dismiss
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

    init(uid: String, isOwner: Bool = false, canSupport: Bool = false) {
        self.uid = uid
        self.isOwner = isOwner
        self.canSupport = isOwner || canSupport
        _store = StateObject(wrappedValue: DirectChatStore(service: FirebaseDirectChatService(uid: uid)))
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
                Section {
                    Button { showingFAQ = true } label: {
                        Label("FAQ-Helfer · sofortige App-Hilfe", systemImage: "questionmark.circle")
                    }
                    NavigationLink {
                        SupportRequestsView(uid: uid)
                    } label: {
                        Label("Kontakt & Support", systemImage: "questionmark.bubble")
                    }
                    if canSupport {
                        NavigationLink {
                            SupportRequestsView(uid: uid, assigned: true)
                        } label: { Label("Support-Arbeitsplatz", systemImage: "tray.and.arrow.down") }
                    }
                }
                if let error = store.error {
                    Section {
                        Label(error, systemImage: "exclamationmark.bubble")
                            .foregroundStyle(.secondary)
                        Button("Erneut versuchen") { Task { await store.load() } }
                    }
                }
                if !store.ready {
                    Section {
                        ContentUnavailableView(store.error == nil ? "Deine Gespräche" : "Chat momentan nicht erreichbar",
                                               systemImage: "bubble.left.and.bubble.right",
                                               description: Text(store.error == nil
                                                ? "Persönlicher Austausch. Du entscheidest, welche Anfragen du annimmst."
                                                : "Du musst kein neues Profil erstellen. Versuche es später erneut."))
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
                    if filtered.isEmpty {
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
                        Text("Nachrichten werden hier beim Öffnen oder Aktualisieren geladen. Push und Lesebestätigungen sind noch nicht verfügbar.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                }
            }
            .searchable(text: $search, prompt: "Geladene Chats durchsuchen")
            .navigationTitle("Chats")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schließen", systemImage: "xmark") { dismiss() }
                        .labelStyle(.iconOnly).frame(minWidth: 44, minHeight: 44)
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("Neuer Chat", systemImage: "square.and.pencil") { composing = true }
                        .labelStyle(.iconOnly).frame(minWidth: 44, minHeight: 44)
                        .disabled(store.profile == nil || store.profile?.disabled == true)
                }
                if isOwner {
                    ToolbarItem(placement: .primaryAction) {
                        Button("Chat-Meldungen", systemImage: "flag") { moderating = true }
                            .labelStyle(.iconOnly).frame(minWidth: 44, minHeight: 44)
                    }
                }
            }
            .refreshable { await store.load() }
            .overlay { if store.busy { ProgressView().padding().background(.regularMaterial, in: Capsule()) } }
            .disabled(store.busy)
            .task { await store.load() }
            .sheet(isPresented: $moderating) { ChatModerationView(uid: uid).id(uid) }
            .sheet(isPresented: $showingFAQ) { AppFAQView() }
            .sheet(isPresented: $composing) {
                NavigationStack {
                    Form {
                        TextField("Exakter Chatname", text: $recipient)
                            .textInputAutocapitalization(.never).autocorrectionDisabled()
                        Text("Der Kontakt muss deine Anfrage annehmen, bevor Nachrichten möglich sind.")
                        if let error = store.error { Text(error).foregroundStyle(.red) }
                        Button("Anfrage senden") {
                            Task {
                                if await store.request(handle: recipient) { recipient = ""; composing = false }
                            }
                        }.disabled(store.busy || recipient.count < 4)
                    }
                    .navigationTitle("Neuer Chat")
                    .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Abbrechen") { composing = false } } }
                }
                .presentationDetents([.medium, .large])
            }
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
                        HStack(spacing: 12) {
                            Image(systemName: chat.status == "blocked" ? "hand.raised.fill" : "bubble.left.and.bubble.right.fill")
                                .font(.title3).frame(width: 44, height: 44)
                                .background(.quaternary, in: RoundedRectangle(cornerRadius: 14))
                                .accessibilityHidden(true)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(chat.peer.name).font(.headline)
                                Text("@\(chat.peer.handle)").font(.subheadline).foregroundStyle(.secondary)
                            }
                        }.padding(.vertical, 4)
                    }
                }
            }
        }
    }
}

private struct DirectChatConversationView: View {
    @ObservedObject var store: DirectChatStore
    let original: DirectChatSummary
    @State private var draft = ""
    @State private var reportReason = ""
    @State private var reporting = false
    @State private var confirmingBlock = false

    private var chat: DirectChatSummary { store.chats.first { $0.id == original.id } ?? original }

    var body: some View {
        List {
            if let error = store.error { Text(error).foregroundStyle(.red) }
            if chat.status == "pending" {
                Section {
                    Text(chat.incoming ? "Möchtest du mit dieser Person schreiben?" : "Deine Anfrage wartet auf Annahme.")
                    if chat.incoming {
                        Button("Anfrage annehmen") { Task { _ = await store.act("accept", chat: chat); await store.open(chat) } }
                            .disabled(store.busy || store.profile?.disabled == true)
                    }
                    Button("Kontakt blockieren", role: .destructive) { confirmingBlock = true }
                }
            } else if chat.status == "blocked" {
                Label("Dieser Kontakt ist blockiert. Nachrichten sind gesperrt.", systemImage: "hand.raised")
            } else {
                if store.messageCursor != nil {
                    Button("Ältere Nachrichten laden") { Task { await store.open(chat, older: true) } }
                }
                ForEach(store.messages) { message in
                    HStack {
                        if message.own { Spacer(minLength: 32) }
                        VStack(alignment: .leading, spacing: 6) {
                            Text(message.text).textSelection(.enabled)
                            Text(message.sentAt, style: .time).font(.caption2).foregroundStyle(.secondary)
                        }
                        .padding(12)
                        .background(message.own ? Color.accentColor.opacity(0.15) : Color.secondary.opacity(0.1),
                                    in: RoundedRectangle(cornerRadius: 18))
                        if !message.own { Spacer(minLength: 32) }
                    }
                    .listRowSeparator(.hidden)
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("\(message.own ? "Du" : chat.peer.name): \(message.text)")
                }
                if store.messages.isEmpty && !store.busy { Text("Sag Hallo. Eure Unterhaltung beginnt hier.").foregroundStyle(.secondary) }
            }
        }
        .listStyle(.plain)
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle(chat.peer.name)
        .navigationBarTitleDisplayMode(.inline)
        .refreshable { await store.open(chat) }
        .task(id: chat.id) { await store.open(chat) }
        .safeAreaInset(edge: .bottom) {
            if chat.status == "active" && store.profile?.disabled != true {
                DirectChatComposer(draft: $draft, busy: store.busy) {
                    let text = draft
                    Task { if await store.send(chat: chat, text: text), draft == text { draft = "" } }
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu("Chataktionen", systemImage: "ellipsis.circle") {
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
