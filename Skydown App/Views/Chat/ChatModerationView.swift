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
                    SkydownCinemaHorizon(colorScheme: scheme, world: .administration)
                        .listRowInsets(EdgeInsets()).listRowBackground(Color.clear).listRowSeparator(.hidden)
                    SkydownWorkspaceHeader(section: "Chat · Moderation", title: AppLocalized.text("chat.chat_moderation.chat_reports", fallback: "Chat-Meldungen"),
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
                        Label(AppLocalized.text("support.inbox.queue", fallback: "Support-Eingang"), systemImage: "tray")
                    }
                    NavigationLink {
                        ChatOperationsView(uid: uid)
                    } label: {
                        Label(AppLocalized.text("chat.chat_moderation.chat_operations_daily_limits", fallback: "Chatbetrieb & Tageslimits"), systemImage: "slider.horizontal.3")
                    }
                }
                Section {
                    Label(AppLocalized.text("chat.chat_moderation.only_explicitly_reported_excerpts", fallback: "Nur ausdrücklich gemeldete Ausschnitte"), systemImage: "hand.raised")
                        .font(.inter(.footnote)).foregroundStyle(.secondary)
                    Picker(AppLocalized.text("chat.chat_moderation.reports", fallback: "Meldungen"), selection: $showResolved) {
                        Text(AppLocalized.text("chat.chat_moderation.to_review", fallback: "Zu prüfen")).tag(false)
                        Text(AppLocalized.text("chat.chat_moderation.processed", fallback: "Bearbeitet")).tag(true)
                    }.pickerStyle(.segmented)
                } footer: { Text(AppLocalized.text("chat.chat_moderation.filters_apply_to_loaded", fallback: "Filter beziehen sich auf geladene Meldungen. Kein Zugriff auf vollständige private Chats.")) }
                if let error = store.error {
                    Section {
                        SkydownStatePanel(title: store.resolutionConfirmed ? "Prüfergebnis gespeichert" : "Aktion nicht bestätigt",
                            message: store.resolutionConfirmed ? "Die Entscheidung wurde bestätigt. Die Übersicht konnte noch nicht aktualisiert werden. Lade sie erneut; bestätige die Entscheidung nicht nochmals."
                                : error + "\n\nPrüfe den Serverstand, bevor du ein Prüfergebnis erneut bestätigst.",
                            colorScheme: scheme, tone: store.resolutionConfirmed ? .warning : .error)
                        Button(AppLocalized.text("shop.error.reload", fallback: "Erneut laden")) { Task { await store.load() } }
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
                        ChatModerationReportCard(reason: report.reason, status: report.status, date: report.createdAt)
                    }
                    .listRowBackground(Color.clear).listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 0))
                }
                if store.cursor != nil {
                    Button(AppLocalized.text("chat.chat_moderation.load_more_reports", fallback: "Weitere Meldungen laden")) { Task { await store.load(more: true) } }
                }
            }
            .scrollContentBackground(.hidden)
            .background(SkydownScreenBackground(colorScheme: scheme, world: .administration))
            .skydownNavigationChrome(colorScheme: scheme)
            .navigationTitle(AppLocalized.text("chat.chat_moderation.chat_reports", fallback: "Chat-Meldungen"))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(AppLocalized.text("common.close", fallback: "Schließen")) { dismiss() } }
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
    @State private var decision: ChatModerationDecision?
    @State private var pendingLeave: ChatWorkspaceLeaveRequest?
    private var context: ChatWorkspaceContext { .init(id: reportID, accessRevision: store.accessRevision) }
    private func leave() {
        endEditing()
        switch ChatWorkspaceLeaveRequest.outcome(draft: note, busy: store.busy) {
        case .blocked: return
        case .leave: dismiss()
        case .confirmDiscard: pendingLeave = .init(context: context, draft: note)
        }
    }
    private func prepare(_ value: String, report: ChatReport) {
        endEditing()
        decision = ChatModerationDecision.prepare(context: context, revision: report.revision,
            status: report.status, decision: value, note: note, busy: store.busy)
    }
    private func endEditing() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    var body: some View {
        Form {
            SkydownWorkspaceHeader(section: "Chat · Moderation", title: AppLocalized.text("chat.chat_moderation_report_card.review_report", fallback: "Meldung prüfen"),
                message: "Nur der eingereichte Ausschnitt ist sichtbar. Eine Sperre betrifft den Chat, nicht Shop oder übrige App.", colorScheme: scheme)
                .listRowInsets(EdgeInsets()).listRowBackground(Color.clear)
            Section {
                Label(AppLocalized.text("chat.chat_moderation.review_justify_confirm", fallback: "Prüfen → begründen → bestätigen"), systemImage: "checklist")
                    .font(.inter(.subheadline).weight(.semibold))
                Text(AppLocalized.text("chat.chat_moderation.your_justification_is_a", fallback: "Deine Begründung ist zunächst ein Entwurf. Erst das bestätigte Prüfergebnis wird übermittelt."))
                    .font(.inter(.caption)).foregroundStyle(.secondary)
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
                Section(AppLocalized.text("chat.chat_moderation.report", fallback: "Meldung")) {
                    Text(report.reason).textSelection(.enabled)
                    Text(report.createdAt, style: .date).foregroundStyle(.secondary)
                }
                Section(AppLocalized.text("chat.chat_moderation.submitted_excerpt_up_to", fallback: "Übermittelter Ausschnitt · maximal 5 Nachrichten")) {
                    if report.excerpt.isEmpty { Text(AppLocalized.text("chat.chat_moderation.no_messages_submitted", fallback: "Keine Nachrichten übermittelt.")).foregroundStyle(.secondary) }
                    ForEach(report.excerpt) { message in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(message.fromReportedContact ? "Gemeldeter Kontakt" : "Meldende Person")
                                .font(.inter(.caption).weight(.semibold)).foregroundStyle(.secondary)
                            Text(message.text).textSelection(.enabled)
                            Text(message.sentAt, style: .time).font(.inter(.caption2)).foregroundStyle(.secondary)
                        }
                        .padding(12)
                        .skydownPanelSurface(colorScheme: scheme, cornerRadius: SkydownLayout.denseRadius, appearance: .quiet)
                    }
                }
                if report.status == "open" {
                    Section {
                        SkydownTextInput(title: "Begründung dokumentieren", text: $note, colorScheme: scheme,
                            placeholder: "Was wurde geprüft?", axis: .vertical, visibleLines: 3...6, showsKeyboardDone: false).disabled(store.busy)
                        Text(AppLocalized.format("chat.chat_moderation.500_not_saved_yet", fallback: "%@ / 500 · Noch nicht gespeichert", "\(note.utf16.count)"))
                            .font(.inter(.caption)).foregroundStyle(note.utf16.count > 500 ? AppColors.error(for: scheme) : AppColors.secondaryText(for: scheme))
                        Group {
                            SkydownBrandActionButton(title: "Ohne Kontosperre abschließen", accent: AppColors.accent(for: scheme),
                                colorScheme: scheme) { prepare("dismiss", report: report) }
                            Button(AppLocalized.text("chat.chat_moderation.block_chat_account_and", fallback: "Chatkonto sperren und abschließen"), role: .destructive) { prepare("suspend", report: report) }
                                .frame(minHeight: SkydownActionTokens.minimumTarget)
                        }
                        .disabled(store.busy || note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || note.utf16.count > 500)
                    } header: {
                        Text(AppLocalized.text("chat.chat_moderation.review_result", fallback: "Prüfergebnis"))
                    } footer: {
                        Text(AppLocalized.text("chat.chat_moderation.a_chat_account_block", fallback: "Eine Chatkontosperre verhindert neue Kontaktanfragen und Nachrichten dieses Kontos. Shop und übrige App bleiben unverändert. Entsperren benötigt derzeit Support."))
                    }
                } else {
                    Section(report.status == "resolved" ? "Abgeschlossen" : "Serverstatus prüfen") {
                        SkydownStatePanel(title: report.status == "resolved" ? "Prüfergebnis gespeichert" : "Status prüfen",
                            message: report.status != "resolved" ? "Lade den Serverstand neu, bevor du ein Ergebnis annimmst."
                                : report.decision == "suspend" ? "Chatkonto gesperrt" : "Ohne Kontosperre abgeschlossen",
                            colorScheme: scheme, tone: report.status == "resolved" ? .success : .warning)
                        if let note = report.note { Text(note).textSelection(.enabled) }
                    }
                }
            }
            Button(AppLocalized.text("chat.chat_moderation.reload_status", fallback: "Stand neu laden")) { Task { await store.open(id: reportID) } }.disabled(store.busy)
        }
        .scrollContentBackground(.hidden)
        .background(SkydownScreenBackground(colorScheme: scheme, world: .administration))
        .scrollDismissesKeyboard(.interactively).skydownKeyboardDismissToolbar()
        .skydownNavigationChrome(colorScheme: scheme)
        .navigationTitle(AppLocalized.text("chat.chat_moderation_report_card.review_report", fallback: "Meldung prüfen"))
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .interactiveDismissDisabled(store.busy || !note.isEmpty)
        .toolbar { ToolbarItem(placement: .cancellationAction) { Button(AppLocalized.text("videohub.viewer.back", fallback: "Zurück"), action: leave).disabled(store.busy) } }
        .task(id: reportID) { await store.open(id: reportID) }
        .onChange(of: store.accessRevision) { _, _ in note = ""; decision = nil; pendingLeave = nil; dismiss() }
        .confirmationDialog(AppLocalized.text("chat.chat_moderation.save_review_result", fallback: "Prüfergebnis speichern?"), isPresented: Binding(
            get: { decision != nil }, set: { if !$0 { decision = nil } }
        ), titleVisibility: .visible) {
            if let pending = decision {
                Button(pending.decision == "suspend" ? "Chatkonto sperren" : "Abschließen",
                       role: pending.decision == "suspend" ? .destructive : nil) {
                    let submitted = decision
                    decision = nil
                    guard let submitted, let report = store.detail,
                          submitted.isCurrent(context: context, revision: report.revision, status: report.status, note: note, busy: store.busy),
                          report.id == reportID else { return }
                    Task { if await store.resolve(report: report, decision: submitted.decision, note: submitted.note) { note = ""; dismiss() } }
                }
                .disabled(store.busy)
            }
            Button(AppLocalized.text("common.cancel", fallback: "Abbrechen"), role: .cancel) { decision = nil }
        }
        .background(ChatWorkspaceDiscardConfirmation(pending: $pendingLeave, busy: store.busy,
            canDiscard: { $0.canDiscard(context: context, draft: note, busy: store.busy) },
            onDiscard: { note = ""; dismiss() }))
    }
}
