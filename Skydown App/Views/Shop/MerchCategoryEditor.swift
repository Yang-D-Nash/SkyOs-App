import SwiftUI
import PhotosUI

struct MerchCategoryEditor: View {
    @Environment(\.dismiss) private var dismiss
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
                    TextField("Name", text: $draft.name)
                    TextField("Slug", text: $draft.slug).textInputAutocapitalization(.never)
                    TextField("Untertitel", text: $draft.subtitle, axis: .vertical)
                    MerchAdminImage(urlString: draft.imageURL).frame(height: 180)
                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        Label(isUploadingImage ? "Bild wird hochgeladen …" : "Kategoriebild auswählen", systemImage: "photo.badge.plus")
                    }
                    .disabled(isUploadingImage || isSaving)
                    Text("Der Upload startet sofort. Die Kategorie ändert sich erst beim Speichern. Nicht gespeicherte Bilder können im Speicher verbleiben.")
                        .font(.caption).foregroundStyle(.secondary)
                    TextField("Bild-URL", text: $draft.imageURL).keyboardType(.URL)
                    Stepper("Sortierung: \(draft.sortOrder)", value: $draft.sortOrder, in: 0...10_000)
                    Text("Kleine Zahl = weiter vorne. Nutze zum Beispiel 10, 20, 30.")
                        .font(.caption).foregroundStyle(.secondary)
                    Toggle("In der App sichtbar", isOn: $draft.isVisibleInApp)
                    Text("Eine ausgeblendete Kategorie blendet auch ihre zugeordneten Pieces für Kunden aus. Das Veröffentlichen der Kategorie macht einzelne ausgeblendete oder pausierte Pieces nicht automatisch verkäuflich.")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            .navigationTitle(draft.name.isEmpty ? "Neue Kategorie" : draft.name)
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
        isSaving = true
        Task {
            do { try await onSave(draft); dismiss() }
            catch { errorMessage = error.localizedDescription; isSaving = false }
        }
    }
}
