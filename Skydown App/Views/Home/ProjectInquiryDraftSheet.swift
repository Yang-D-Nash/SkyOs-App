import SwiftUI

/// Local briefing editor with explicit user-controlled sharing; no server send action.
@MainActor
struct ProjectInquiryDraftSheet: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var authManager: AuthManager
    @State private var draft = ProjectInquiryDraft()
    @State private var savedDraft: ProjectInquiryDraft?
    @State private var store: ProjectInquiryDraftStore?
    @State private var ownerUID: String?
    @State private var loaded = false
    @State private var locked = false
    @State private var hasReceipt = false
    @State private var failed = false
    @State private var saved = false
    @State private var confirmClose = false
    @State private var confirmDelete = false
    @State private var hasStoredDraft = false

    private var withinLimits: Bool {
        [(draft.description, 2500), (draft.scope, 500), (draft.preferredTiming, 160),
         (draft.budgetNote, 160), (draft.name, 120), (draft.email, 254)]
            .allSatisfy { $0.0.trimmingCharacters(in: .whitespacesAndNewlines).utf16.count <= $0.1 }
    }

    private var changed: Bool { loaded && savedDraft != draft }
    private func copy(_ key: String, _ fallback: String) -> String {
        AppLocalized.text("project.draft.\(key)", fallback: fallback)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text(copy("notice", "Prepare your project brief. Saving keeps it on this device; nothing is sent and no booking is made."))
                        .font(AppTypography.bodyCaption)
                    if failed {
                        Text(copy("error", "The local draft could not be loaded or saved. Nothing was sent. Existing data has not been reset."))
                            .foregroundStyle(.red)
                    }
                    if locked {
                        Text(hasReceipt
                             ? copy("received", "A confirmed receipt is stored. This brief cannot be edited here.")
                             : copy("pending", "An earlier submission is unconfirmed. Its contents remain locked to prevent conflicting submissions."))
                    }
                }
                Section(copy("project", "Your project")) {
                    Picker(copy("service", "Service"), selection: $draft.service) {
                        ForEach(ProjectInquiryServiceKind.allCases, id: \.self) { service in
                            Text(serviceTitle(service)).tag(service)
                        }
                    }
                    draftField("description", "Idea and desired result", value: $draft.description, limit: 2500, minLines: 4)
                    draftField("scope", "Format and scope (optional)", value: $draft.scope, limit: 500)
                    draftField("timing", "Preferred timing (optional, not a booking)", value: $draft.preferredTiming, limit: 160)
                    draftField("budget", "Budget and currency (optional)", value: $draft.budgetNote, limit: 160)
                    Text(copy("limits", "Limits: brief 2,500; scope 500; timing/budget 160 each; name 120; email 254. Emoji may count as two units."))
                        .font(AppTypography.bodyCaption).foregroundStyle(.secondary)
                    if !withinLimits {
                        Text(copy("too_long", "Please shorten the fields exceeding their limits. No text is cut automatically."))
                            .foregroundStyle(.red)
                    }
                }
                .disabled(!loaded || locked)
                Section(copy("contact", "Contact details")) {
                    draftField("name", "Name", value: $draft.name, limit: 120)
                    draftField("email", "Email", value: $draft.email, limit: 254)
                }
                .disabled(!loaded || locked)
                ProjectInquiryHandoffSection(
                    draft: draft, serviceTitle: serviceTitle(draft.service),
                    canShare: loaded && !locked && withinLimits && !draft.description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                        && ownerUID == authManager.userSession?.id
                )
                Section {
                    Button(copy("save", "Save on this device")) { save() }
                        .disabled(!loaded || locked || !changed || !withinLimits)
                        .frame(minHeight: 44)
                        .accessibilityIdentifier("project.draft.save")
                    if saved && !changed {
                        Text(copy("saved", "Saved on this device. Not sent."))
                            .foregroundStyle(.secondary)
                    }
                    if hasStoredDraft && !locked {
                        Button(copy("delete", "Delete local draft"), role: .destructive) { confirmDelete = true }
                            .frame(minHeight: 44)
                            .accessibilityIdentifier("project.draft.delete")
                    }
                }
            }
            .navigationTitle(copy("title", "Prepare a project"))
            .scrollContentBackground(.hidden)
            .background(SkydownScreenBackground(colorScheme: colorScheme))
            .skydownNavigationChrome(colorScheme: colorScheme)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(copy("close", "Close")) {
                        if changed { confirmClose = true } else { dismiss() }
                    }
                }
            }
            .confirmationDialog(copy("discard", "Discard unsaved changes?"), isPresented: $confirmClose, titleVisibility: .visible) {
                Button(copy("discard_action", "Discard changes"), role: .destructive) { dismiss() }
                Button(copy("keep", "Keep editing"), role: .cancel) {}
            }
            .interactiveDismissDisabled(changed)
            .alert(copy("delete_confirm", "Delete the saved draft and unsaved changes on this device? This cannot be undone."), isPresented: $confirmDelete) {
                Button(copy("delete", "Delete local draft"), role: .destructive) { deleteDraft() }
                Button(copy("keep", "Keep editing"), role: .cancel) {}
            }
            .task { restore() }
            .onChange(of: authManager.userSession?.id) { _, _ in dismiss() }
        }
    }

    private func draftField(_ key: String, _ fallback: String, value: Binding<String>, limit: Int, minLines: Int = 1) -> some View {
        let count = value.wrappedValue.trimmingCharacters(in: .whitespacesAndNewlines).utf16.count
        let tooLong = count > limit
        return VStack(alignment: .leading, spacing: 6) {
            TextField(copy(key, fallback), text: value, axis: .vertical)
                .lineLimit(minLines...max(minLines, 10))
                .keyboardType(key == "email" ? .emailAddress : .default)
                .textContentType(key == "email" ? .emailAddress : key == "name" ? .name : nil)
                .textInputAutocapitalization(key == "email" ? .never : .sentences)
                .autocorrectionDisabled(key == "email")
                .accessibilityIdentifier("project.draft.field.\(key)")
            Text(String(format: copy("field_count", "%d of %d text units"), count, limit))
                .font(.inter(.caption)).foregroundStyle(tooLong ? Color.red : Color.secondary)
            if tooLong {
                Text(copy("field_too_long", "This field exceeds its limit. Please shorten it; no text is removed automatically."))
                    .font(.inter(.caption)).foregroundStyle(.red)
            }
        }
    }

    private func serviceTitle(_ service: ProjectInquiryServiceKind) -> String {
        switch service {
        case .video: return copy("service.video", "Video production")
        case .recording: return "Recording"
        case .mixing: return "Mixing"
        case .mastering: return "Mastering"
        case .appDevelopment: return copy("service.app", "App development")
        case .aiProject: return copy("service.ai", "AI project")
        case .undecided: return copy("service.undecided", "Not decided yet")
        }
    }

    private func restore() {
        guard !loaded, store == nil else { return }
        ownerUID = authManager.userSession?.id
        do {
            let journal = try ProjectInquiryDraftStore()
            if let stored = try journal.load(ownerUID: ownerUID) {
                draft = stored.draft
                locked = stored.frozen
                hasReceipt = stored.receipt != nil
                hasStoredDraft = true
            }
            savedDraft = draft
            store = journal
            loaded = true
        } catch { failed = true }
    }

    private func save() {
        guard loaded, !locked, ownerUID == authManager.userSession?.id, let store else { return }
        do {
            try store.saveEditing(draft, ownerUID: ownerUID)
            savedDraft = draft
            failed = false
            saved = true
            hasStoredDraft = true
        } catch { failed = true; saved = false }
    }

    private func deleteDraft() {
        guard loaded, !locked, ownerUID == authManager.userSession?.id, let store else { return }
        do {
            try store.clearResolvedOrEditing(ownerUID: ownerUID)
            draft = ProjectInquiryDraft()
            savedDraft = draft
            hasStoredDraft = false
            saved = false
            failed = false
        } catch { failed = true }
    }
}
