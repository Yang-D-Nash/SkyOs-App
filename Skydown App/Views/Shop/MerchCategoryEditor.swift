import SwiftUI
import PhotosUI
import UIKit

struct MerchCategoryEditor: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @State private var draft: MerchandiseCategory
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var isUploadingImage = false
    @State private var isSaving = false
    @State private var errorMessage: String?
    @State private var initialSnapshot: String?
    @State private var editorToken = UUID().uuidString
    @State private var pendingHide: MerchandiseCategory?
    private let isNew: Bool
    private let wasVisible: Bool
    let references: CategoryReferenceSummary
    let onSave: (MerchandiseCategory) async throws -> Void

    init(category: MerchandiseCategory, isNew: Bool = false, references: CategoryReferenceSummary, onSave: @escaping (MerchandiseCategory) async throws -> Void) {
        _draft = State(initialValue: category)
        self.isNew = isNew
        self.wasVisible = category.isVisibleInApp
        self.references = references
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            Form {
                SkydownCinemaHorizon(colorScheme: colorScheme, world: .shop)
                    .listRowInsets(EdgeInsets()).listRowBackground(Color.clear)
                SkydownWorkspaceHeader(section: "Shop · Kategorien", title: isNew ? "Neue Kategorie" : "Kategorie bearbeiten",
                    message: "Name, Bild und Reihenfolge gestalten deinen Katalog. Sichtbarkeit vor dem Speichern prüfen.",
                    colorScheme: colorScheme, world: .shop)
                    .listRowInsets(EdgeInsets()).listRowBackground(Color.clear)
                if hasUnsavedChanges && !isSaving && !isUploadingImage {
                    SkydownStatePanel(title: "Entwurf geändert", message: "Die Kategorie ist noch nicht gespeichert. Bereits gestartete Bilduploads sind davon getrennt.",
                        colorScheme: colorScheme, tone: .warning)
                }
                Section(AppLocalized.text("video.catalog.category", fallback: "Kategorie")) {
                    SkydownTextInput(title: "Name", text: $draft.name, colorScheme: colorScheme, placeholder: "Name", showsKeyboardDone: false)
                    SkydownTextInput(title: "Kurzkennung (Slug)", text: $draft.slug, colorScheme: colorScheme, placeholder: "kategorie-name", keyboardType: .asciiCapable, showsKeyboardDone: false)
                    SkydownTextInput(title: "Untertitel", text: $draft.subtitle, colorScheme: colorScheme, placeholder: "Untertitel", axis: .vertical, visibleLines: 1...4, showsKeyboardDone: false)
                    MerchAdminImage(urlString: draft.imageURL, imageLabel: "Kategoriebild-Entwurf").frame(height: 180)
                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        Label(isUploadingImage ? "Bild wird hochgeladen …" : "Kategoriebild auswählen", systemImage: "photo.badge.plus")
                    }
                    .disabled(isUploadingImage || isSaving)
                    Text(AppLocalized.text("shop.merch_category_editor.the_upload_starts_immediately", fallback: "Der Upload startet sofort. Die Kategorie ändert sich erst beim Speichern. Nicht gespeicherte Bilder können im Speicher verbleiben."))
                        .font(.inter(.caption)).foregroundStyle(.secondary)
                    SkydownTextInput(title: "Bild-URL", text: $draft.imageURL, colorScheme: colorScheme, placeholder: "https://…", keyboardType: .URL, showsKeyboardDone: false)
                    Stepper(AppLocalized.format("shop.merch_category_editor.sort_order", fallback: "Sortierung: %@", "\(draft.sortOrder)"), value: $draft.sortOrder, in: 0...100_000)
                    Text(AppLocalized.text("shop.merch_category_editor.smaller_number_further_up", fallback: "Kleine Zahl = weiter vorne. Nutze zum Beispiel 10, 20, 30."))
                        .font(.inter(.caption)).foregroundStyle(.secondary)
                    SkydownToggleRow(title: "In der App sichtbar", isOn: $draft.isVisibleInApp, colorScheme: colorScheme)
                    Text(references.message).font(.inter(.caption)).foregroundStyle(.secondary)
                    Text(CategoryReferenceSummary.deletionBlocked).font(.inter(.caption)).foregroundStyle(.secondary)
                    Text(AppLocalized.text("shop.merch_category_editor.a_hidden_category_also", fallback: "Eine ausgeblendete Kategorie blendet auch ihre zugeordneten Pieces für Kunden aus. Das Veröffentlichen der Kategorie macht einzelne ausgeblendete oder pausierte Pieces nicht automatisch verkäuflich."))
                        .font(.inter(.caption)).foregroundStyle(.secondary)
                }
            }
            .navigationTitle(draft.name.isEmpty ? "Neue Kategorie" : draft.name)
            .scrollContentBackground(.hidden)
            .background(SkydownScreenBackground(colorScheme: colorScheme, world: .shop))
            .skydownNavigationChrome(colorScheme: colorScheme)
            .onAppear { if initialSnapshot == nil { initialSnapshot = MerchEditorSnapshot.encoded(draft) } }
            .interactiveDismissDisabled(isSaving || isUploadingImage || hasUnsavedChanges)
            .onChange(of: selectedPhoto) { _, photo in
                guard let photo, !isUploadingImage, !isSaving else { return }
                let checkpoint = CatalogImageDraftCheckpoint(attempt: .init(id: draft.id, token: editorToken), originalURL: draft.imageURL)
                let ownerRevision = OwnerSessionContext.revision
                isUploadingImage = true
                Task { @MainActor in
                    defer { isUploadingImage = false; selectedPhoto = nil }
                    do {
                        let url = try await MerchAdminPhotoUpload.upload(photo).absoluteString
                        if !Task.isCancelled, ownerRevision == OwnerSessionContext.revision,
                           checkpoint.canApply(to: .init(id: draft.id, token: editorToken), imageURL: draft.imageURL) { draft.imageURL = url }
                    }
                    catch { if ownerRevision == OwnerSessionContext.revision { errorMessage = error.localizedDescription } }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .disabled(isSaving || isUploadingImage)
            .scrollDismissesKeyboard(.interactively)
            .skydownKeyboardDismissToolbar()
            .safeAreaInset(edge: .bottom) {
                if isSaving || isUploadingImage {
                    SkydownStatePanel(title: isSaving ? "Kategorie wird gespeichert" : "Bild wird hochgeladen",
                        message: "Bitte warte auf die Rückmeldung. Die Kategorie bleibt bis dahin geöffnet.",
                        colorScheme: colorScheme, isLoading: true)
                        .padding(.horizontal)
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    MerchEditorDiscardButton(hasChanges: hasUnsavedChanges, isBusy: isSaving || isUploadingImage) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(isSaving ? "Speichert …" : "Speichern") { save() }
                        .disabled(isSaving || isUploadingImage || !references.complete || draft.name.trimmedAdmin.isEmpty)
                }
            }
            .alert(AppLocalized.text("shop.merch_category_editor.saving_failed", fallback: "Speichern fehlgeschlagen"), isPresented: Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })) {
                Button("OK", role: .cancel) {}
            } message: { Text(errorMessage ?? "Unbekannter Fehler") }
            .confirmationDialog(AppLocalized.text("shop.merch_category_editor.hide_category_with_its", fallback: "Kategorie mit ihren Pieces ausblenden?"), isPresented: Binding(get: { pendingHide != nil }, set: { if !$0 { pendingHide = nil } }), titleVisibility: .visible) {
                Button(AppLocalized.text("shop.merch_category_editor.hide_category", fallback: "Kategorie ausblenden"), role: .destructive) {
                    guard let value = pendingHide else { return }; pendingHide = nil; persist(value)
                }
                Button(AppLocalized.text("project.draft.keep", fallback: "Weiter bearbeiten"), role: .cancel) { pendingHide = nil }
            } message: { Text(AppLocalized.text("shop.merch_category_editor.assigned_pieces_disappear_from", fallback: "Zugeordnete Pieces verschwinden aus dem Kundenshop. Produkte, Zuordnungen und Bestellungen werden nicht gelöscht. ") + references.message) }
        }
    }

    private var hasUnsavedChanges: Bool {
        initialSnapshot.map { $0 != MerchEditorSnapshot.encoded(draft) } ?? false
    }

    private func save() {
        guard !isSaving, !isUploadingImage, references.complete, !draft.name.trimmedAdmin.isEmpty else { return }
        if CategoryReferenceSummary.needsHideConfirmation(wasVisible: wasVisible, willBeVisible: draft.isVisibleInApp) { pendingHide = draft }
        else { persist(draft) }
    }

    private func persist(_ value: MerchandiseCategory) {
        guard !isSaving, !isUploadingImage, references.complete,
              MerchEditorSnapshot.encoded(value) == MerchEditorSnapshot.encoded(draft) else { return }
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        isSaving = true
        Task {
            do { try await onSave(value); dismiss() }
            catch { errorMessage = error.localizedDescription; isSaving = false }
        }
    }
}
