import SwiftUI
import UIKit

struct ChatOperationsView: View {
    @StateObject private var store: ChatOperationsStore
    @State private var values: [String: String] = [:]
    @State private var note = ""
    @State private var confirmsPause = false
    @State private var confirmation: String?
    @State private var confirmedValues: [String: String] = [:]
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dismiss) private var dismiss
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
        endEditing()
        confirmation = nil
        if await store.perform("status"), let snapshot = store.snapshot {
            values = snapshot.policy.mapValues(String.init)
        }
    }

    private func endEditing() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    var body: some View {
        Form {
            SkydownWorkspaceHeader(section: "Owner · Chatbetrieb", title: "Freigabe & Tagesgrenzen",
                message: "Serverstand prüfen → Änderung begründen → ausdrücklich bestätigen. Aktionsgrenzen sind keine Kostenabrechnung.",
                colorScheme: scheme)
            if store.busy {
                SkydownStatePanel(title: "Chatbetrieb wird abgeglichen",
                    message: "Bitte nicht mehrfach speichern oder pausieren. Noch ist kein neuer Abschluss bestätigt.", colorScheme: scheme, isLoading: true)
            }
            if let error = store.error {
                Section {
                    SkydownStatePanel(title: "Aktion nicht bestätigt", message: error + "\n\nLade den Serverstand, bevor du eine Änderung wiederholst.",
                        colorScheme: scheme, tone: .error)
                }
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
                        .font(.inter(.footnote)).foregroundStyle(.secondary)
                }
                Section("Tagesgrenzen") {
                    if values != snapshot.policy.mapValues(String.init) || !note.isEmpty {
                        SkydownStatePanel(title: "Lokaler Entwurf", message: "Die Eingaben sind noch keine bestätigte Änderung. Speichern übernimmt die Grenzen erst nach Serverprüfung.",
                            colorScheme: scheme, tone: .warning)
                    } else if let confirmation, values == confirmedValues, note.isEmpty, store.error == nil, !store.busy {
                        SkydownStatePanel(title: "Serverbestätigung", message: confirmation,
                            colorScheme: scheme, tone: .success)
                    }
                    ForEach(fields, id: \.0) { key, label in
                        SkydownTextInput(title: label, text: Binding(
                            get: { values[key, default: ""] }, set: { values[key] = $0 }),
                            colorScheme: scheme, placeholder: "Nicht konfiguriert", keyboardType: .numberPad)
                    }
                    Text("Grenzen gelten ab dem nächsten serverseitigen Aufruf, mit bis zu 15 Sekunden Cacheverzögerung. Niedrigere Grenzen setzen den heutigen Verbrauch nicht zurück.")
                        .font(.inter(.footnote)).foregroundStyle(.secondary)
                }
                Section("Änderung dokumentieren") {
                    SkydownTextInput(title: "Begründung (Pflicht)", text: $note, colorScheme: scheme,
                        placeholder: "Begründung", errorMessage: note.utf16.count > 300 ? "Begründung auf maximal 300 Zeichen kürzen." : nil,
                        axis: .vertical, visibleLines: 2...6)
                    Text("\(note.utf16.count) / 300").font(.inter(.caption)).foregroundStyle(AppColors.secondaryText(for: scheme))
                    SkydownBrandActionButton(title: "Grenzen speichern", accent: AppColors.accent(for: scheme),
                        colorScheme: scheme,
                        isEnabled: policy != nil && ChatDraftEligibility.operationReason(note, busy: store.busy)) {
                        guard let policy else { return }
                        endEditing()
                        Task {
                            if await store.perform("saveLimits", policy: policy, note: note) {
                                note = ""; confirmedValues = values; confirmation = "Grenzen gespeichert. Der geladene Betriebsstand zeigt die aktuellen Werte."
                            }
                        }
                    }
                    Button("Chat pausieren", role: .destructive) { endEditing(); confirmsPause = true }
                        .disabled(!ChatDraftEligibility.operationReason(note, busy: store.busy))
                }
                Section {
                    Text("Textchat bleibt für Nutzer kostenlos. Kein KI- oder Activepieces-Lauf pro Nachricht. Tatsächliche Firebasekosten sind hier noch nicht angebunden; diese Grenzen garantieren keinen Eurodeckel.")
                    Text("Eine Erstfreischaltung ist hier bewusst nicht möglich. Moderation, Löschung und Rollout müssen separat bestätigt werden.")
                }.font(.inter(.footnote)).foregroundStyle(.secondary)
            }
            Text("Neuladen ersetzt lokal geänderte Grenzwerte. Eine Kontingentgrenze ist kein garantierter Eurodeckel.")
                .font(.inter(.footnote)).foregroundStyle(.secondary)
            Button("Serverstand neu laden") { Task { await reload() } }
        }
        .navigationTitle("Chatbetrieb")
        .scrollContentBackground(.hidden)
        .background(SkydownScreenBackground(colorScheme: scheme, world: .administration))
        .skydownNavigationChrome(colorScheme: scheme)
        .scrollDismissesKeyboard(.interactively)
        .navigationBarTitleDisplayMode(.inline)
        .disabled(store.busy)
        .task { await reload() }
        .onChange(of: store.accessRevision) { _, _ in
            values = [:]; confirmedValues = [:]; note = ""; confirmsPause = false; confirmation = nil
            dismiss()
        }
        .confirmationDialog("Neue Chataktionen pausieren?", isPresented: $confirmsPause, titleVisibility: .visible) {
            Button("Pausieren", role: .destructive) {
                Task {
                    if await store.perform("pause", note: note) {
                        note = ""; confirmedValues = values
                        confirmation = store.snapshot?.enabled == false ? "Chatpause vom Server bestätigt. Bereits laufende Aufrufe können noch abschließen." : "Serverstand aktualisiert. Prüfe die angezeigte Chatfreigabe."
                    }
                }
            }
        } message: { Text("Moderation und Kontolöschung bleiben über ihre eigenen Dienste erreichbar. Laufende Aufrufe können noch abschließen.") }
    }
}
