import SwiftUI

struct AgentNoteDetailSheet: View {
    let colorScheme: ColorScheme
    let onSave: (String, String) async throws -> Void
    let onDelete: () async throws -> Void
    @StateObject private var store: AgentNoteDraftStore
    @State private var confirmDelete = false
    @State private var confirmDiscard = false
    @Environment(\.dismiss) private var dismiss

    init(colorScheme: ColorScheme, note: NoteItem,
         onSave: @escaping (String, String) async throws -> Void,
         onDelete: @escaping () async throws -> Void) {
        self.colorScheme = colorScheme
        self.onSave = onSave; self.onDelete = onDelete
        _store = StateObject(wrappedValue: AgentNoteDraftStore(title: note.title, content: note.content))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
                    SkydownTextInput(title: AppLocalized.text("notes.field.title", fallback: "Title"), text: $store.title, colorScheme: colorScheme, placeholder: AppLocalized.text("notes.field.title", fallback: "Title"))
                    SkydownTextEditor(title: AppLocalized.text("notes.field.content", fallback: "Content"), text: $store.content, colorScheme: colorScheme, placeholder: AppLocalized.text("notes.field.content", fallback: "Content"), minHeight: 180)
                    if let message = store.errorMessage {
                        SkydownStatusCard(title: AppLocalized.text("notes.action.failed", fallback: "Change not confirmed"), message: message, systemImage: "exclamationmark.triangle", accent: AppColors.error(for: colorScheme), colorScheme: colorScheme)
                    }
                    SkydownActionGroup {
                        SkydownBrandActionButton(title: AppLocalized.text("common.delete", fallback: "Delete"), systemImage: "trash", accent: AppColors.error(for: colorScheme), colorScheme: colorScheme, role: .muted, action: { confirmDelete = true })
                        SkydownBrandActionButton(title: AppLocalized.text("common.save", fallback: "Save"), accent: AppColors.accent(for: colorScheme), colorScheme: colorScheme, action: {
                            Task { if await store.save(using: onSave) { dismiss() } }
                        })
                    }
                }
                .padding()
                .disabled(store.isBusy)
            }
            .scrollDismissesKeyboard(.interactively)
            .skydownPremiumInputSurface()
            .navigationTitle(AppLocalized.text("notes.title", fallback: "Notes"))
            .background(SkydownScreenBackground(colorScheme: colorScheme, world: .intelligence))
            .navigationBarTitleDisplayMode(.inline)
            .skydownNavigationChrome(colorScheme: colorScheme)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(AppLocalized.text("common.done", fallback: "Done")) {
                        if store.hasChanges { confirmDiscard = true } else { dismiss() }
                    }
                    .disabled(store.isBusy)
                }
            }
            .safeAreaInset(edge: .bottom) {
                if store.isBusy { ProgressView(AppLocalized.text("notes.action.working", fallback: "Applying change…")).padding() }
            }
        }
        .interactiveDismissDisabled(store.isBusy || store.hasChanges)
        .confirmationDialog(AppLocalized.text("notes.delete.confirm", fallback: "Delete this note?"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(AppLocalized.text("common.delete", fallback: "Delete"), role: .destructive) {
                Task { if await store.delete(using: onDelete) { dismiss() } }
            }
            Button(AppLocalized.text("common.cancel", fallback: "Cancel"), role: .cancel) {}
        }
        .confirmationDialog(AppLocalized.text("notes.discard.confirm", fallback: "Discard unsaved changes?"), isPresented: $confirmDiscard, titleVisibility: .visible) {
            Button(AppLocalized.text("notes.discard.action", fallback: "Discard"), role: .destructive) { dismiss() }
            Button(AppLocalized.text("common.cancel", fallback: "Cancel"), role: .cancel) {}
        }
    }
}
