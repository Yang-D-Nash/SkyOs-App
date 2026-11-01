import SwiftUI
import UIKit

struct ChatModerationView: View {
    @StateObject private var store: ChatModerationStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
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
                    SkydownWorkspaceHeader(section: "Chat · Moderation", title: "Chat-Meldungen",
                        message: "Nur ausdrücklich gemeldete Ausschnitte. Kein Zugriff auf vollständige private Chats.", colorScheme: scheme)
                        .listRowInsets(EdgeInsets()).listRowBackground(Color.clear).listRowSeparator(.hidden)
                if store.busy {
                    SkydownStatePanel(title: store.loaded ? "Bitte kurz warten" : "Meldungen werden geladen",
                        message: "Der Serverstand wird verarbeitet. Bitte nicht mehrfach bestätigen.", colorScheme: scheme, isLoading: true)
                }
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
                        SkydownStatePanel(title: "Aktion nicht bestätigt",
                            message: error + "\n\nPrüfe den Serverstand, bevor du ein Prüfergebnis erneut bestätigst.",
                            colorScheme: scheme, tone: .error)
                        Button("Erneut laden") { Task { await store.load() } }
                    }
                }
                if store.loaded && !store.busy && store.error == nil && filtered.isEmpty {
                    SkydownStatePanel(title: "Keine passenden Meldungen geladen",
                        message: "Der Filter betrifft nur geladene Einträge, nicht sämtliche privaten Chats.",
                        colorScheme: scheme, systemImage: "tray")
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
            .scrollContentBackground(.hidden)
            .background(SkydownScreenBackground(colorScheme: scheme, world: .administration))
            .skydownNavigationChrome(colorScheme: scheme)
            .navigationTitle("Chat-Meldungen")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Schließen") { dismiss() } }
            }
            .skydownSelectionFeedback(trigger: showResolved)
            .animation(reduceMotion ? nil : SkydownMotion.statusTransition, value: showResolved)
            .disabled(store.busy)
            .refreshable { await store.load() }
            .task { await store.load() }
            .onChange(of: store.accessRevision) { _, _ in showResolved = false; dismiss() }
        }
    }
}

private struct ChatReportDetailView: View {
    @ObservedObject var store: ChatModerationStore
    let reportID: String
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme
    @State private var note = ""
    @State private var decision: String?
    private func endEditing() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    var body: some View {
        Form {
            Section {
                Label("Prüfen → begründen → bestätigen", systemImage: "checklist")
                    .font(.subheadline.weight(.semibold))
                Text("Deine Begründung ist zunächst ein Entwurf. Erst das bestätigte Prüfergebnis wird übermittelt.")
                    .font(.caption).foregroundStyle(.secondary)
            }
            if store.busy {
                SkydownStatePanel(title: "Meldung wird verarbeitet", message: "Prüfergebnis noch nicht erneut bestätigen. Warte auf den Serverstand.",
                    colorScheme: scheme, isLoading: true)
            }
            if let error = store.error {
                SkydownStatePanel(title: "Aktion nicht bestätigt", message: error + "\n\nEin fehlender Abschluss ist kein Beweis, dass nichts ausgeführt wurde. Lade den Stand vor einer Wiederholung neu.",
                    colorScheme: scheme, tone: .error)
            }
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
                        }
                        .padding(12)
                        .skydownPanelSurface(colorScheme: scheme, cornerRadius: SkydownLayout.denseRadius, appearance: .quiet)
                    }
                }
                if report.status == "open" {
                    Section {
                        SkydownTextInput(title: "Begründung dokumentieren", text: $note, colorScheme: scheme,
                            placeholder: "Was wurde geprüft?", axis: .vertical, visibleLines: 3...6, showsKeyboardDone: false).disabled(store.busy)
                        Text("\(note.utf16.count) / 500 · Noch nicht gespeichert")
                            .font(.caption).foregroundStyle(note.utf16.count > 500 ? AppColors.error(for: scheme) : AppColors.secondaryText(for: scheme))
                        Group {
                            SkydownBrandActionButton(title: "Ohne Kontosperre abschließen", accent: AppColors.accent(for: scheme),
                                colorScheme: scheme) { endEditing(); decision = "dismiss" }
                            Button("Chatkonto sperren und abschließen", role: .destructive) { endEditing(); decision = "suspend" }
                        }
                        .disabled(store.busy || note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || note.utf16.count > 500)
                    } header: {
                        Text("Prüfergebnis")
                    } footer: {
                        Text("Eine Chatkontosperre verhindert neue Kontaktanfragen und Nachrichten dieses Kontos. Shop und übrige App bleiben unverändert. Entsperren benötigt derzeit Support.")
                    }
                } else {
                    Section("Abgeschlossen") {
                        SkydownStatePanel(title: report.status == "resolved" ? "Prüfergebnis gespeichert" : "Status prüfen",
                            message: report.status != "resolved" ? "Lade den Serverstand neu, bevor du ein Ergebnis annimmst."
                                : report.decision == "suspend" ? "Chatkonto gesperrt" : "Ohne Kontosperre abgeschlossen",
                            colorScheme: scheme, tone: report.status == "resolved" ? .success : .warning)
                        if let note = report.note { Text(note).textSelection(.enabled) }
                    }
                }
            }
            Button("Stand neu laden") { Task { await store.open(id: reportID) } }.disabled(store.busy)
        }
        .scrollContentBackground(.hidden)
        .background(SkydownScreenBackground(colorScheme: scheme, world: .administration))
        .scrollDismissesKeyboard(.interactively).skydownKeyboardDismissToolbar()
        .skydownNavigationChrome(colorScheme: scheme)
        .navigationTitle("Meldung prüfen")
        .navigationBarTitleDisplayMode(.inline)
        .task(id: reportID) { await store.open(id: reportID) }
        .onChange(of: store.accessRevision) { _, _ in note = ""; decision = nil; dismiss() }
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
