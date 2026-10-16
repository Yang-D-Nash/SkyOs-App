import SwiftUI
import PhotosUI

struct MerchCategoryEditor: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @State private var draft: MerchandiseCategory
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var isUploadingImage = false
    @State private var isSaving = false
    @State private var errorMessage: String?
    @State private var initialSnapshot: String?
    let onSave: (MerchandiseCategory) async throws -> Void

    init(category: MerchandiseCategory, onSave: @escaping (MerchandiseCategory) async throws -> Void) {
        _draft = State(initialValue: category)
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Kategorie") {
                    SkydownTextInput(title: "Name", text: $draft.name, colorScheme: colorScheme, placeholder: "Name", showsKeyboardDone: false)
                    SkydownTextInput(title: "Slug", text: $draft.slug, colorScheme: colorScheme, placeholder: "kategorie-name", keyboardType: .asciiCapable, showsKeyboardDone: false)
                    SkydownTextInput(title: "Untertitel", text: $draft.subtitle, colorScheme: colorScheme, placeholder: "Untertitel", axis: .vertical, visibleLines: 1...4, showsKeyboardDone: false)
                    MerchAdminImage(urlString: draft.imageURL).frame(height: 180)
                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        Label(isUploadingImage ? "Bild wird hochgeladen …" : "Kategoriebild auswählen", systemImage: "photo.badge.plus")
                    }
                    .disabled(isUploadingImage || isSaving)
                    Text("Der Upload startet sofort. Die Kategorie ändert sich erst beim Speichern. Nicht gespeicherte Bilder können im Speicher verbleiben.")
                        .font(.caption).foregroundStyle(.secondary)
                    SkydownTextInput(title: "Bild-URL", text: $draft.imageURL, colorScheme: colorScheme, placeholder: "https://…", keyboardType: .URL, showsKeyboardDone: false)
                    Stepper("Sortierung: \(draft.sortOrder)", value: $draft.sortOrder, in: 0...10_000)
                    Text("Kleine Zahl = weiter vorne. Nutze zum Beispiel 10, 20, 30.")
                        .font(.caption).foregroundStyle(.secondary)
                    SkydownToggleRow(title: "In der App sichtbar", isOn: $draft.isVisibleInApp, colorScheme: colorScheme)
                    Text("Eine ausgeblendete Kategorie blendet auch ihre zugeordneten Pieces für Kunden aus. Das Veröffentlichen der Kategorie macht einzelne ausgeblendete oder pausierte Pieces nicht automatisch verkäuflich.")
                        .font(.caption).foregroundStyle(.secondary)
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
                isUploadingImage = true
                Task { @MainActor in
                    defer { isUploadingImage = false; selectedPhoto = nil }
                    do { draft.imageURL = try await MerchAdminPhotoUpload.upload(photo).absoluteString }
                    catch { errorMessage = error.localizedDescription }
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
                        .disabled(isSaving || isUploadingImage || draft.name.trimmedAdmin.isEmpty)
                }
            }
            .alert("Speichern fehlgeschlagen", isPresented: Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })) {
                Button("OK", role: .cancel) {}
            } message: { Text(errorMessage ?? "Unbekannter Fehler") }
        }
    }

    private var hasUnsavedChanges: Bool {
        initialSnapshot.map { $0 != MerchEditorSnapshot.encoded(draft) } ?? false
    }

    private func save() {
        guard !isSaving, !isUploadingImage, !draft.name.trimmedAdmin.isEmpty else { return }
        isSaving = true
        Task {
            do { try await onSave(draft); dismiss() }
            catch { errorMessage = error.localizedDescription; isSaving = false }
        }
    }
}
