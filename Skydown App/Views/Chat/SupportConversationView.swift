import SwiftUI

struct SupportConversationView: View {
    let item: SupportRequestItem
    @StateObject private var store: SupportConversationStore
    @State private var draft = ""

    init(uid: String, item: SupportRequestItem) {
        self.item = item
        _store = StateObject(wrappedValue: SupportConversationStore(id: item.id,
            service: FirebaseSupportRequestService(uid: uid)))
    }

    var body: some View {
        List {
            Section("Dein Anliegen") {
                Text(item.title).font(.headline)
                Text(item.body).textSelection(.enabled)
            }
            Section {
                Text(store.status == "in_progress" ? "Support hat das Anliegen übernommen. Nachrichten werden beim Aktualisieren geladen."
                     : store.status == "closed" ? "Anfrage geschlossen. Der Verlauf bleibt hier lesbar."
                     : "Wartet auf Übernahme. Noch keine Live-Verbindung.")
                    .font(.footnote).foregroundStyle(.secondary)
                Button("Aktualisieren") { Task { await store.load() } }.disabled(store.busy)
                if let error = store.error { Text(error).foregroundStyle(.red) }
                Link("Alternativ per E-Mail", destination: URL(string: "mailto:skydownent@gmail.com")!)
            }
            if store.cursor != nil {
                Button("Ältere Nachrichten laden") { Task { await store.load(older: true) } }.disabled(store.busy)
            }
            ForEach(store.messages) { message in
                VStack(alignment: message.own ? .trailing : .leading, spacing: 5) {
                    Text(message.own ? "Du" : "Gesprächspartner").font(.caption).foregroundStyle(.secondary)
                    Text(message.text).textSelection(.enabled)
                    DirectChatMessageActions(text: message.text, sentAt: message.sentAt)
                }.frame(maxWidth: .infinity, alignment: message.own ? .trailing : .leading)
            }
        }
        .navigationTitle("Supportunterhaltung")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            if store.canSend {
                DirectChatComposer(draft: $draft, busy: store.busy, sending: store.busy) {
                    let submitted = draft
                    Task { if await store.send(text: submitted), draft == submitted { draft = "" } }
                }
            }
        }
        .overlay { if store.busy { ProgressView() } }
        .task { await store.load() }
    }
}
