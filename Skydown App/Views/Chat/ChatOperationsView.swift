import SwiftUI

struct ChatOperationsView: View {
    @StateObject private var store: ChatOperationsStore
    @State private var values: [String: String] = [:]
    @State private var note = ""
    @State private var confirmsPause = false
    private let fields: [(String, String)] = [
        ("dailyActions", "Appweit: Aktionen pro Tag"),
        ("dailySendAttempts", "Appweit: Sendeversuche pro Tag"),
        ("perUserDailyActions", "Pro Konto: Aktionen pro Tag"),
        ("perUserDailySendAttempts", "Pro Konto: Sendeversuche pro Tag")
    ]

    init(uid: String) {
        _store = StateObject(wrappedValue: ChatOperationsStore(service: FirebaseChatOperationsService(uid: uid)))
    }

    private var policy: [String: Int]? {
        var result: [String: Int] = [:]
        for (key, _) in fields {
            let text = values[key, default: ""].trimmingCharacters(in: .whitespacesAndNewlines)
            guard !text.isEmpty, text.allSatisfy(\.isNumber), let value = Int(text), value > 0 else { return nil }
            result[key] = value
        }
        return result
    }

    private func reload() async {
        if await store.perform("status"), let snapshot = store.snapshot {
            values = snapshot.policy.mapValues(String.init)
        }
    }

    var body: some View {
        Form {
            if let error = store.error {
                Section("Nicht gespeichert / nicht geladen") { Text(error).foregroundStyle(.red) }
            }
            if let snapshot = store.snapshot {
                Section("Betriebsstand") {
                    LabeledContent("Chatfreigabe", value: snapshot.enabled ? "Aktiviert" : "Pausiert / nicht freigegeben")
                    LabeledContent("Moderation bereit", value: snapshot.moderationReady ? "Ja" : "Nein")
                    LabeledContent("Löschung bereit", value: snapshot.deletionReady ? "Ja" : "Nein")
                    if snapshot.lockdown { Label("Übergeordnete Schreibsperre aktiv", systemImage: "lock") }
                    Text(snapshot.observedAt, style: .time).foregroundStyle(.secondary)
                }
                Section("Verbrauch · \(snapshot.day) UTC") {
                    LabeledContent("Zugelassene Aktionen", value: snapshot.actions.map(String.init) ?? "Unbekannt")
                    LabeledContent("Sendeversuche", value: snapshot.sendAttempts.map(String.init) ?? "Unbekannt")
                    Text("Aktionszahlen, keine Kostenabrechnung. Sicherheitsaktionen und abgewiesene Aufrufe sind hier nicht enthalten.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
                Section("Tagesgrenzen") {
                    ForEach(fields, id: \.0) { key, label in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(label).font(.subheadline)
                            TextField("Nicht konfiguriert", text: Binding(
                                get: { values[key, default: ""] }, set: { values[key] = $0 }))
                                .keyboardType(.numberPad)
                        }
                    }
                    Text("Grenzen gelten ab dem nächsten serverseitigen Aufruf, mit bis zu 15 Sekunden Cacheverzögerung. Niedrigere Grenzen setzen den heutigen Verbrauch nicht zurück.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
                Section("Änderung dokumentieren") {
                    TextField("Begründung (Pflicht)", text: $note, axis: .vertical)
                    Button("Grenzen speichern") {
                        guard let policy else { return }
                        Task { if await store.perform("saveLimits", policy: policy, note: note) { note = "" } }
                    }.disabled(policy == nil || note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || note.count > 300)
                    Button("Chat pausieren", role: .destructive) { confirmsPause = true }
                        .disabled(note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || note.count > 300)
                }
                Section {
                    Text("Textchat bleibt für Nutzer kostenlos. Kein KI- oder Activepieces-Lauf pro Nachricht. Tatsächliche Firebasekosten sind hier noch nicht angebunden; diese Grenzen garantieren keinen Eurodeckel.")
                    Text("Eine Erstfreischaltung ist hier bewusst nicht möglich. Moderation, Löschung und Rollout müssen separat bestätigt werden.")
                }.font(.footnote).foregroundStyle(.secondary)
            }
            Button("Serverstand neu laden") { Task { await reload() } }
        }
        .navigationTitle("Chatbetrieb")
        .navigationBarTitleDisplayMode(.inline)
        .disabled(store.busy)
        .overlay { if store.busy { ProgressView() } }
        .task { await reload() }
        .confirmationDialog("Neue Chataktionen pausieren?", isPresented: $confirmsPause, titleVisibility: .visible) {
            Button("Pausieren", role: .destructive) {
                Task { if await store.perform("pause", note: note) { note = "" } }
            }
        } message: { Text("Moderation und Kontolöschung bleiben über ihre eigenen Dienste erreichbar. Laufende Aufrufe können noch abschließen.") }
    }
}
