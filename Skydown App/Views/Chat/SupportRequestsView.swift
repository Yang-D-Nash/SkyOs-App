import SwiftUI

struct SupportRequestsView: View {
    @StateObject private var store: SupportRequestStore
    private let uid: String
    private let queue: Bool
    private let assigned: Bool
    @State private var composing = false
    @State private var title = ""
    @State private var details = ""
    @State private var wantsLive = false
    @State private var targetUid = ""

    init(uid: String, queue: Bool = false, assigned: Bool = false) {
        self.uid = uid; self.queue = queue; self.assigned = assigned
        _store = StateObject(wrappedValue: SupportRequestStore(service: FirebaseSupportRequestService(uid: uid), queue: queue, assigned: assigned))
    }

    var body: some View {
        List {
            Section {
                Text(queue ? "Anfragen verwalten und gezielt zuweisen. Keine Einsicht in private Nutzerchats."
                     : "Beschreibe dein Anliegen. Du kannst Live-Unterstützung anfragen; eine sofortige Antwort ist nicht garantiert.")
                Link("Alternativ per E-Mail kontaktieren", destination: URL(string: "mailto:skydownent@gmail.com")!)
            }
            if let error = store.error { Section("Nicht abgeschlossen") { Text(error).foregroundStyle(.red) } }
            if store.loaded && store.items.isEmpty { Text("Noch keine Anfragen in dieser Übersicht.").foregroundStyle(.secondary) }
            ForEach(store.items) { item in
                Section {
                    Text(item.title).font(.headline)
                    Text(item.body).textSelection(.enabled)
                    Label(item.statusLabel, systemImage: item.status == "closed" ? "checkmark.circle" : "clock")
                    if item.liveRequested { Text("Live-Unterstützung angefragt · noch keine Verbindungszusage").font(.caption) }
                    Text(item.createdAt, style: .date).font(.caption).foregroundStyle(.secondary)
                    NavigationLink {
                        SupportConversationView(uid: uid, item: item).id(uid + item.id)
                    } label: { Label("Unterhaltung öffnen", systemImage: "bubble.left.and.bubble.right") }
                    if queue && item.status != "closed" {
                        Button("Mir zuweisen") { Task { await store.change("assign", item: item, targetUid: uid) } }
                        TextField("Supportkonto-ID für gezielte Zuweisung", text: $targetUid)
                            .textInputAutocapitalization(.never).autocorrectionDisabled()
                        Button("Diesem Supportkonto zuweisen") {
                            Task { await store.change("assign", item: item, targetUid: targetUid.trimmingCharacters(in: .whitespacesAndNewlines)) }
                        }.disabled(targetUid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                    if (queue || assigned) && item.status == "assigned" {
                        Button("Bearbeitung übernehmen") { Task { await store.change("take", item: item) } }
                    }
                    if item.status != "closed" {
                        Button("Anfrage schließen") { Task { await store.change("close", item: item) } }
                    }
                }
            }
            Section {
                Text("Letzte 30 Anfragen, manuell aktualisiert. Nachrichten nach Übernahme; noch keine automatische Aktualisierung, Push- oder Wartezeitgarantie.")
                    .font(.footnote).foregroundStyle(.secondary)
                Button("Aktualisieren") { Task { await store.load() } }
            }
        }
        .navigationTitle(queue ? "Support-Eingang" : (assigned ? "Mir zugewiesen" : "Kontakt & Support"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if !queue && !assigned { ToolbarItem(placement: .primaryAction) { Button("Neue Anfrage", systemImage: "square.and.pencil") { composing = true } } }
        }
        .disabled(store.busy)
        .overlay { if store.busy { ProgressView() } }
        .task { await store.load() }
        .sheet(isPresented: $composing) {
            NavigationStack {
                Form {
                    TextField("Worum geht es?", text: $title)
                    TextField("Dein Anliegen", text: $details, axis: .vertical).lineLimit(4...10)
                    Toggle("Live-Unterstützung anfragen", isOn: $wantsLive)
                    Text("Die Anfrage wartet auf Übernahme. Bitte keine Passwörter oder Zahlungsdaten senden.")
                        .font(.footnote).foregroundStyle(.secondary)
                    if let error = store.error { Text(error).foregroundStyle(.red) }
                    Button("Anfrage senden") {
                        Task {
                            if await store.create(title: title, body: details, live: wantsLive) {
                                title = ""; details = ""; composing = false
                            }
                        }
                    }.disabled(store.busy || title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || title.count > 120 || details.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || details.count > 2000)
                }
                .navigationTitle("Support anfragen")
                .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Abbrechen") { composing = false }.disabled(store.busy) } }
            }
            .interactiveDismissDisabled(store.busy)
        }
    }
}
