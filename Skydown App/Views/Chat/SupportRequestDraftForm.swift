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
        title.utf16.count > 120 ? AppLocalized.text("support.experience.subject_limit", fallback: "Shorten the subject to 120 characters or fewer.") : nil
    }
    private var detailsIssue: String? {
        details.utf16.count > 2000 ? AppLocalized.text("support.experience.details_limit", fallback: "Shorten your message to 2,000 characters or fewer.") : nil
    }
    private var completionHint: String {
        if title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return AppLocalized.text("support.experience.subject_required", fallback: "Enter a short subject.")
        }
        if let titleIssue { return titleIssue }
        if details.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return AppLocalized.text("support.experience.details_required", fallback: "Describe your issue so we can help.")
        }
        return detailsIssue ?? AppLocalized.text("support.experience.review", fallback: "Review your details. They are only sent when you choose “Send request”.")
    }
    var body: some View {
        NavigationStack {
            Form {
                SkydownWorldSectionHeader(colorScheme: scheme, section: AppLocalized.text("support.app_support_request_sheet.support", fallback: "Support"), title: AppLocalized.text("chat.support_request_draft_form.request_support", fallback: "Support anfragen"),
                    message: AppLocalized.text("support.experience.intro", fallback: "Briefly describe what you need help with. Do not send passwords or payment details."),
                    world: .connection, role: .workspace) { EmptyView() }
                    .listRowInsets(EdgeInsets()).listRowBackground(Color.clear)
                Section(AppLocalized.text("chat.support_request_draft_form.your_request", fallback: "Dein Anliegen")) {
                    SkydownTextInput(title: AppLocalized.text("support.experience.subject", fallback: "Subject (required)"), text: $title, colorScheme: scheme, placeholder: AppLocalized.text("support.experience.subject_placeholder", fallback: "Short subject"), errorMessage: titleIssue, showsKeyboardDone: false)
                    Text("\(title.utf16.count) / 120").font(.inter(.caption)).foregroundStyle(title.utf16.count > 120 ? AppColors.error(for: scheme) : AppColors.secondaryText(for: scheme))
                    SkydownTextInput(title: AppLocalized.text("support.experience.details", fallback: "Your issue (required)"), text: $details, colorScheme: scheme, placeholder: AppLocalized.text("support.experience.details_placeholder", fallback: "What happened?"), errorMessage: detailsIssue, axis: .vertical, visibleLines: 4...10, showsKeyboardDone: false)
                    Text("\(details.utf16.count) / 2000").font(.inter(.caption)).foregroundStyle(details.utf16.count > 2000 ? AppColors.error(for: scheme) : AppColors.secondaryText(for: scheme))
                    Toggle(AppLocalized.text("chat.support_request_draft_form.request_live_support", fallback: "Live-Unterstützung anfragen"), isOn: $wantsLive)
                    Text(AppLocalized.text("chat.support_request_draft_form.the_request_is_waiting", fallback: "Die Anfrage wartet auf Übernahme. Eine sofortige Antwort ist nicht garantiert.")).font(.inter(.caption)).foregroundStyle(.secondary)
                }
                if busy || error != nil {
                    SupportOperationFeedback(busy: busy, error: error, colorScheme: scheme,
                        busyTitle: AppLocalized.text("support.experience.processing", fallback: "Processing request"), busyMessage: AppLocalized.text("support.experience.wait", fallback: "Do not resend the request. Receipt has not been confirmed yet."),
                        failureTitle: AppLocalized.text("support.experience.unconfirmed", fallback: "Request not confirmed"),
                        recoveryMessage: AppLocalized.text("support.experience.recovery", fallback: "Your draft is kept. Refresh the request list before sending again."))
                }
                if !busy {
                    Text(completionHint).font(.inter(.footnote)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                SkydownBrandActionButton(title: AppLocalized.text("support.experience.send", fallback: "Send request"), systemImage: "arrow.up", accent: AppColors.accent(for: scheme),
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
