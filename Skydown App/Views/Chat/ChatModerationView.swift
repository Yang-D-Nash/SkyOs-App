import SwiftUI

struct ChatModerationView: View {
    @StateObject private var store: ChatModerationStore
    @Environment(\.dismiss) private var dismiss
    @State private var showResolved = false
    private let uid: String

    init(uid: String) {
        self.uid = uid
        _store = StateObject(wrappedValue: ChatModerationStore(service: FirebaseChatModerationService(uid: uid)))
    }

    private var filtered: [ChatReport] { store.reports.filter { ($0.status == "resolved") == showResolved } }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink {
                        SupportRequestsView(uid: uid, queue: true)
                    } label: {
                        Label("Support-Eingang", systemImage: "tray")
                    }
                    NavigationLink {
                        ChatOperationsView(uid: uid)
                    } label: {
                        Label("Chatbetrieb & Tageslimits", systemImage: "slider.horizontal.3")
                    }
                }
                Section {
                    Label("Nur ausdrücklich gemeldete Ausschnitte", systemImage: "hand.raised")
                        .font(.footnote).foregroundStyle(.secondary)
                    Picker("Meldungen", selection: $showResolved) {
                        Text("Offen").tag(false)
                        Text("Bearbeitet").tag(true)
                    }.pickerStyle(.segmented)
                } footer: { Text("Filter beziehen sich auf geladene Meldungen. Kein Zugriff auf vollständige private Chats.") }
                if let error = store.error {
                    Section {
                        Text(error).foregroundStyle(.red)
                        Button("Erneut laden") { Task { await store.load() } }
                    }
                }
                if store.loaded && filtered.isEmpty {
                    Text("Keine passenden Meldungen in den geladenen Einträgen.").foregroundStyle(.secondary)
                }
                ForEach(filtered) { report in
                    NavigationLink {
                        ChatReportDetailView(store: store, reportID: report.id)
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(report.reason).font(.headline).lineLimit(3)
                            Text(report.createdAt, style: .date).font(.caption).foregroundStyle(.secondary)
                        }.padding(.vertical, 4)
                    }
                }
                if store.cursor != nil {
                    Button("Weitere Meldungen laden") { Task { await store.load(more: true) } }
                }
            }
            .navigationTitle("Chat-Meldungen")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Schließen") { dismiss() } }
            }
            .overlay { if store.busy { ProgressView().padding().background(.regularMaterial, in: Capsule()) } }
            .disabled(store.busy)
            .refreshable { await store.load() }
            .task { await store.load() }
        }
    }
}

private struct ChatReportDetailView: View {
    @ObservedObject var store: ChatModerationStore
    let reportID: String
    @Environment(\.dismiss) private var dismiss
    @State private var note = ""
    @State private var decision: String?

    var body: some View {
        Form {
            if let error = store.error { Text(error).foregroundStyle(.red) }
            if let report = store.detail, report.id == reportID {
                Section("Meldung") {
                    Text(report.reason).textSelection(.enabled)
                    Text(report.createdAt, style: .date).foregroundStyle(.secondary)
                }
                Section("Übermittelter Ausschnitt · maximal 5 Nachrichten") {
                    if report.excerpt.isEmpty { Text("Keine Nachrichten übermittelt.").foregroundStyle(.secondary) }
                    ForEach(report.excerpt) { message in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(message.fromReportedContact ? "Gemeldeter Kontakt" : "Meldende Person")
                                .font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                            Text(message.text).textSelection(.enabled)
                            Text(message.sentAt, style: .time).font(.caption2).foregroundStyle(.secondary)
                        }.padding(.vertical, 4)
                    }
                }
                if report.status == "open" {
                    Section {
                        TextField("Begründung dokumentieren", text: $note, axis: .vertical).lineLimit(3...6)
                        Group {
                            Button("Ohne Kontosperre abschließen") { decision = "dismiss" }
                            Button("Chatkonto sperren und abschließen", role: .destructive) { decision = "suspend" }
                        }
                        .disabled(store.busy || note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || note.count > 500)
                    } header: {
                        Text("Prüfergebnis")
                    } footer: {
                        Text("Eine Chatkontosperre verhindert neue Kontaktanfragen und Nachrichten dieses Kontos. Shop und übrige App bleiben unverändert. Entsperren benötigt derzeit Support.")
                    }
                } else {
                    Section("Abgeschlossen") {
                        Text(report.decision == "suspend" ? "Chatkonto gesperrt" : "Ohne Kontosperre abgeschlossen")
                        if let note = report.note { Text(note).textSelection(.enabled) }
                    }
                }
            }
            Button("Stand neu laden") { Task { await store.open(id: reportID) } }.disabled(store.busy)
        }
        .navigationTitle("Meldung prüfen")
        .navigationBarTitleDisplayMode(.inline)
        .task(id: reportID) { await store.open(id: reportID) }
        .confirmationDialog("Prüfergebnis speichern?", isPresented: Binding(
            get: { decision != nil }, set: { if !$0 { decision = nil } }
        ), titleVisibility: .visible) {
            if let decision, let report = store.detail, report.id == reportID {
                Button(decision == "suspend" ? "Chatkonto sperren" : "Abschließen",
                       role: decision == "suspend" ? .destructive : nil) {
                    Task { if await store.resolve(report: report, decision: decision, note: note) { dismiss() } }
                }
            }
            Button("Abbrechen", role: .cancel) { decision = nil }
        }
    }
}
