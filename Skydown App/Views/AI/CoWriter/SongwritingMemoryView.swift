import SwiftUI

/// „Dein Gedächtnis“ (Owner 04.12.2026): was der Co-Writer über dich weiß – Stil-Profil und Bibliothek an einem Ort.
/// Du entscheidest, was drin ist; Medien werden nie gespeichert, nur Text.
struct SongwritingMemoryView: View {
    let onProfileChange: (CoWriterStyleProfile?) -> Void
    @EnvironmentObject private var authManager: AuthManager
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss
    @StateObject private var model = SongwritingMemoryViewModel()
    @State private var query = ""
    @State private var editing: MemoryEditorItem?
    @State private var editingProfile = false
    @State private var confirmClearLibrary = false
    @State private var confirmClearProfile = false

    private var visibleEntries: [CoWriterLibraryEntry] {
        let needle = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !needle.isEmpty else { return model.entries }
        return model.entries.filter {
            $0.title.lowercased().contains(needle) || $0.text.lowercased().contains(needle) ||
                $0.tags.contains { $0.contains(needle) }
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("Der Co-Writer nutzt dein Stil-Profil und sucht pro Anfrage bis zu 6 passende Einträge aus deiner Bibliothek heraus. Nur Text wird gespeichert, keine Fotos oder Aufnahmen.")
                        .font(.inter(.footnote))
                        .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                }
                profileSection
                librarySection
                if let message = model.errorMessage {
                    Section { Label(message, systemImage: "exclamationmark.circle").font(.inter(.footnote)) }
                }
            }
            .searchable(text: $query, prompt: "Bibliothek durchsuchen")
            .refreshable { await model.reload() }
            .navigationTitle("Dein Gedächtnis")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schließen", systemImage: "xmark") { dismiss() }.labelStyle(.iconOnly)
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("Eintrag hinzufügen", systemImage: "plus") { editing = .init(entry: nil) }
                        .labelStyle(.iconOnly)
                        .disabled(model.isFull || model.isSaving)
                }
            }
            .overlay { if model.isLoading && model.entries.isEmpty { ProgressView() } }
        }
        .task(id: authManager.userSession?.id) { model.bind(accountID: authManager.userSession?.id) }
        .onChange(of: model.profile) { _, profile in onProfileChange(profile) }
        .sheet(item: $editing) { item in
            SongwritingMemoryEntryEditor(model: model, existing: item.entry).skydownSheet(.form)
        }
        .sheet(isPresented: $editingProfile) {
            SongwritingProfileEditor(model: model).skydownSheet(.form)
        }
        .confirmationDialog("Ganze Bibliothek löschen?", isPresented: $confirmClearLibrary, titleVisibility: .visible) {
            Button("Alles löschen", role: .destructive) { Task { await model.clearLibrary() } }
        } message: { Text("Alle Einträge werden endgültig gelöscht. Dein Stil-Profil bleibt.") }
        .confirmationDialog("Stil-Profil löschen?", isPresented: $confirmClearProfile, titleVisibility: .visible) {
            Button("Löschen", role: .destructive) { Task { await model.clearProfile() } }
        } message: { Text("Der Co-Writer schreibt danach wieder ohne deinen Stil, bis du ihn neu lernen lässt.") }
    }

    @ViewBuilder private var profileSection: some View {
        Section {
            if let profile = model.profile {
                Text(profile.text)
                    .font(.inter(.subheadline))
                    .lineLimit(8)
                Button("Bearbeiten", systemImage: "pencil") { editingProfile = true }
                Button("Profil löschen", systemImage: "trash", role: .destructive) { confirmClearProfile = true }
            } else {
                Text("Noch kein Stil gelernt. Wähle im Co-Writer „Mein Stil“ und füge ein paar eigene Zeilen ein.")
                    .font(.inter(.footnote))
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
            }
        } header: {
            HStack {
                Text("Stil-Profil")
                Spacer()
                if let date = model.profile?.updatedAt {
                    Text(date.formatted(.relative(presentation: .named))).lineLimit(1)
                }
            }
        }
    }

    @ViewBuilder private var librarySection: some View {
        Section {
            if model.entries.isEmpty && !model.isLoading {
                Text("Noch leer. Sichere Ergebnisse mit „In meine Bibliothek“ oder füge eigene Texte, Ideen und Notizen über + hinzu.")
                    .font(.inter(.footnote))
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
            }
            ForEach(visibleEntries) { entry in
                Button { editing = .init(entry: entry) } label: {
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        Image(systemName: entry.kind.systemImage)
                            .foregroundStyle(AppColors.accent(for: colorScheme))
                            .frame(width: 22)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(entry.title.isEmpty ? entry.kind.title : entry.title)
                                .font(.inter(.subheadline).weight(.semibold)).lineLimit(1)
                            Text(entry.text).font(.inter(.footnote)).lineLimit(2)
                                .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                        }
                    }
                    .foregroundStyle(AppColors.text(for: colorScheme))
                }
                .swipeActions {
                    Button("Löschen", systemImage: "trash", role: .destructive) { Task { await model.delete(entry) } }
                }
            }
            if !model.entries.isEmpty {
                Button("Ganze Bibliothek löschen", systemImage: "trash", role: .destructive) { confirmClearLibrary = true }
                    .disabled(model.isSaving)
            }
        } header: {
            HStack {
                Text("Bibliothek")
                Spacer()
                Text(model.countLabel).monospacedDigit().lineLimit(1)
            }
        } footer: {
            if model.isFull {
                Text("Deine Bibliothek ist voll. Lösche alte Einträge oder wechsle den Tarif für mehr Platz.")
            }
        }
    }
}

private struct MemoryEditorItem: Identifiable {
    let id = UUID()
    let entry: CoWriterLibraryEntry?
}

/// Eintrag anlegen oder bearbeiten: Art, Titel, Text (höchstens 4.000 Zeichen), Tags.
private struct SongwritingMemoryEntryEditor: View {
    @ObservedObject var model: SongwritingMemoryViewModel
    let existing: CoWriterLibraryEntry?
    @Environment(\.dismiss) private var dismiss
    @State private var kind: CoWriterLibraryEntry.Kind = .text
    @State private var title = ""
    @State private var text = ""
    @State private var tags = ""

    var body: some View {
        NavigationStack {
            Form {
                Picker("Art", selection: $kind) {
                    ForEach(CoWriterLibraryEntry.Kind.allCases) { Label($0.title, systemImage: $0.systemImage).tag($0) }
                }
                TextField("Titel (optional)", text: Binding(get: { title }, set: { title = String($0.prefix(CoWriterLibraryEntry.titleMax)) }))
                Section {
                    TextField("Dein Text, deine Idee oder Notiz", text: Binding(get: { text },
                              set: { text = String($0.prefix(CoWriterLibraryEntry.textMax)) }), axis: .vertical)
                        .lineLimit(6...16)
                } footer: {
                    Text("\(text.count)/\(CoWriterLibraryEntry.textMax)").monospacedDigit()
                }
                Section {
                    TextField("Tags, mit Komma getrennt (z. B. nacht, hamburg)", text: $tags)
                        .textInputAutocapitalization(.never)
                } footer: {
                    Text("Tags helfen dem Co-Writer, den Eintrag zur passenden Anfrage zu finden.")
                }
                if let message = model.errorMessage { Text(message).font(.inter(.footnote)).foregroundStyle(.secondary) }
            }
            .navigationTitle(existing == nil ? "Neuer Eintrag" : "Eintrag")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Abbrechen") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    if model.isSaving { ProgressView() } else {
                        Button("Sichern") {
                            let parsed = tags.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
                            Task {
                                if await model.save(existing, kind: kind, title: title, text: text, tags: Array(parsed.prefix(8))) { dismiss() }
                            }
                        }
                        .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
            }
        }
        .onAppear {
            kind = existing?.kind ?? .text; title = existing?.title ?? ""; text = existing?.text ?? ""
            tags = existing?.tags.joined(separator: ", ") ?? ""
        }
    }
}

/// Stil-Profil von Hand korrigieren (höchstens 4.000 Zeichen); neue Stil-Analysen schreiben es danach fort.
private struct SongwritingProfileEditor: View {
    @ObservedObject var model: SongwritingMemoryViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var text = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Stil-Profil", text: Binding(get: { text }, set: { text = String($0.prefix(4000)) }), axis: .vertical)
                        .lineLimit(8...24)
                } footer: {
                    Text("Korrigiere, was nicht stimmt, z. B. Themen oder Tabus. Eine neue Stil-Analyse ergänzt dieses Profil, statt es zu ersetzen.")
                }
                if let message = model.errorMessage { Text(message).font(.inter(.footnote)).foregroundStyle(.secondary) }
            }
            .navigationTitle("Stil-Profil")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Abbrechen") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    if model.isSaving { ProgressView() } else {
                        Button("Sichern") { Task { if await model.saveProfile(text) { dismiss() } } }
                            .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
            }
        }
        .onAppear { text = model.profile?.text ?? "" }
    }
}
