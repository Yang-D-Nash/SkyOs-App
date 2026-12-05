import SwiftUI
import UIKit

/// This form only edits the parent's draft; the parent owns idempotency and confirmed completion.
struct SupportRequestDraftForm: View {
    @Binding var title: String
    @Binding var details: String
    @Binding var wantsLive: Bool
    let busy: Bool
    let error: String?
    let onSend: () -> Void
    let onClose: () -> Void
    @Environment(\.colorScheme) private var scheme
    private var valid: Bool {
        ChatDraftEligibility.support(title: title, details: details, busy: busy)
    }
    private var titleIssue: String? {
        title.utf16.count > 120 ? "Kürze den Betreff auf höchstens 120 Zeichen." : nil
    }
    private var detailsIssue: String? {
        details.utf16.count > 2000 ? "Kürze dein Anliegen auf höchstens 2000 Zeichen." : nil
    }
    private var completionHint: String {
        if title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return "Ergänze einen kurzen Betreff, damit wir deine Anfrage zuordnen können."
        }
        if let titleIssue { return titleIssue }
        if details.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return "Beschreibe dein Anliegen, damit wir dir helfen können."
        }
        return detailsIssue ?? "Prüfe deine Angaben. Erst Anfrage senden übermittelt sie."
    }
    var body: some View {
        NavigationStack {
            Form {
                SkydownWorldSectionHeader(colorScheme: scheme, section: AppLocalized.text("support.app_support_request_sheet.support", fallback: "Support"), title: AppLocalized.text("chat.support_request_draft_form.request_support", fallback: "Support anfragen"),
                    message: "Beschreibe kurz, wobei du Hilfe brauchst. Bitte keine Passwörter oder Zahlungsdaten senden.",
                    world: .connection, role: .workspace) { EmptyView() }
                    .listRowInsets(EdgeInsets()).listRowBackground(Color.clear)
                Section(AppLocalized.text("chat.support_request_draft_form.your_request", fallback: "Dein Anliegen")) {
                    SkydownTextInput(title: "Worum geht es? (Pflichtfeld)", text: $title, colorScheme: scheme, placeholder: "Kurzer Betreff", errorMessage: titleIssue, showsKeyboardDone: false)
                    Text("\(title.utf16.count) / 120").font(.inter(.caption)).foregroundStyle(title.utf16.count > 120 ? AppColors.error(for: scheme) : AppColors.secondaryText(for: scheme))
                    SkydownTextInput(title: "Dein Anliegen (Pflichtfeld)", text: $details, colorScheme: scheme, placeholder: "Was ist passiert?", errorMessage: detailsIssue, axis: .vertical, visibleLines: 4...10, showsKeyboardDone: false)
                    Text("\(details.utf16.count) / 2000").font(.inter(.caption)).foregroundStyle(details.utf16.count > 2000 ? AppColors.error(for: scheme) : AppColors.secondaryText(for: scheme))
                    Toggle(AppLocalized.text("chat.support_request_draft_form.request_live_support", fallback: "Live-Unterstützung anfragen"), isOn: $wantsLive)
                    Text(AppLocalized.text("chat.support_request_draft_form.the_request_is_waiting", fallback: "Die Anfrage wartet auf Übernahme. Eine sofortige Antwort ist nicht garantiert.")).font(.inter(.caption)).foregroundStyle(.secondary)
                }
                if busy || error != nil {
                    SupportOperationFeedback(busy: busy, error: error, colorScheme: scheme,
                        busyTitle: "Anfrage wird verarbeitet", busyMessage: "Bitte nicht mehrfach senden. Noch ist kein Eingang bestätigt.",
                        failureTitle: "Anfrage nicht bestätigt",
                        recoveryMessage: "Deine Eingaben bleiben erhalten. Prüfe zuerst die Übersicht, bevor du erneut sendest.")
                }
                if !busy {
                    Text(completionHint).font(.inter(.footnote)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                SkydownBrandActionButton(title: "Anfrage senden", systemImage: "arrow.up", accent: AppColors.accent(for: scheme),
                    colorScheme: scheme, isEnabled: valid, isLoading: busy) {
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    onSend()
                }
                Text(AppLocalized.text("chat.support_request_draft_form.when_you_close_your", fallback: "Beim Schließen bleiben deine Eingaben in dieser Übersicht erhalten."))
                    .font(.inter(.caption)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .disabled(busy).scrollContentBackground(.hidden)
            .background(SkydownScreenBackground(colorScheme: scheme, world: .connection))
            .scrollDismissesKeyboard(.interactively).skydownKeyboardDismissToolbar()
            .navigationTitle(AppLocalized.text("chat.support_request_draft_form.request_support", fallback: "Support anfragen")).navigationBarTitleDisplayMode(.inline)
            .skydownNavigationChrome(colorScheme: scheme)
            .toolbar { ToolbarItem(placement: .cancellationAction) {
                Button(AppLocalized.text("common.close", fallback: "Schließen")) {
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    onClose()
                }.disabled(busy)
            } }
        }
        .skydownSheetChrome()
        .interactiveDismissDisabled(busy)
    }
}
