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
                    Text(AppLocalized.text("ai.songwriting_memory.the_co_writer_uses", fallback: "Der Co-Writer nutzt dein Stil-Profil und sucht pro Anfrage bis zu 6 passende Einträge aus deiner Bibliothek heraus. Nur Text wird gespeichert, keine Fotos oder Aufnahmen."))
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
            .navigationTitle(AppLocalized.text("ai.songwriting_co_writer.your_memory", fallback: "Dein Gedächtnis"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(AppLocalized.text("common.close", fallback: "Schließen"), systemImage: "xmark") { dismiss() }.labelStyle(.iconOnly)
                }
                ToolbarItem(placement: .primaryAction) {
                    Button(AppLocalized.text("ai.songwriting_memory.add_entry", fallback: "Eintrag hinzufügen"), systemImage: "plus") { editing = .init(entry: nil) }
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
        .confirmationDialog(AppLocalized.text("ai.songwriting_memory.delete_entire_library", fallback: "Ganze Bibliothek löschen?"), isPresented: $confirmClearLibrary, titleVisibility: .visible) {
            Button(AppLocalized.text("ai.songwriting_memory.delete_all", fallback: "Alles löschen"), role: .destructive) { Task { await model.clearLibrary() } }
        } message: { Text(AppLocalized.text("ai.songwriting_memory.all_entries_will_be", fallback: "Alle Einträge werden endgültig gelöscht. Dein Stil-Profil bleibt.")) }
        .confirmationDialog(AppLocalized.text("ai.songwriting_memory.delete_style_profile", fallback: "Stil-Profil löschen?"), isPresented: $confirmClearProfile, titleVisibility: .visible) {
            Button(AppLocalized.text("common.delete", fallback: "Löschen"), role: .destructive) { Task { await model.clearProfile() } }
        } message: { Text(AppLocalized.text("ai.songwriting_memory.the_co_writer_will", fallback: "Der Co-Writer schreibt danach wieder ohne deinen Stil, bis du ihn neu lernen lässt.")) }
    }

    @ViewBuilder private var profileSection: some View {
        Section {
            if let profile = model.profile {
                Text(profile.text)
                    .font(.inter(.subheadline))
                    .lineLimit(8)
                Button(AppLocalized.text("common.edit", fallback: "Bearbeiten"), systemImage: "pencil") { editingProfile = true }
                Button(AppLocalized.text("ai.songwriting_memory.delete_profile", fallback: "Profil löschen"), systemImage: "trash", role: .destructive) { confirmClearProfile = true }
            } else {
                Text(AppLocalized.text("ai.songwriting_memory.no_style_learned_yet", fallback: "Noch kein Stil gelernt. Wähle im Co-Writer „Mein Stil“ und füge ein paar eigene Zeilen ein."))
                    .font(.inter(.footnote))
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
            }
        } header: {
            HStack {
                Text(AppLocalized.text("ai.songwriting_memory.style_profile", fallback: "Stil-Profil"))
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
                Text(AppLocalized.text("ai.songwriting_memory.still_empty_save_results", fallback: "Noch leer. Sichere Ergebnisse mit „In meine Bibliothek“ oder füge eigene Texte, Ideen und Notizen über + hinzu."))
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
                    Button(AppLocalized.text("common.delete", fallback: "Löschen"), systemImage: "trash", role: .destructive) { Task { await model.delete(entry) } }
                }
            }
            if !model.entries.isEmpty {
                Button(AppLocalized.text("ai.songwriting_memory.delete_entire_library_2", fallback: "Ganze Bibliothek löschen"), systemImage: "trash", role: .destructive) { confirmClearLibrary = true }
                    .disabled(model.isSaving)
            }
        } header: {
            HStack {
                Text(AppLocalized.text("ai.songwriting_memory.library", fallback: "Bibliothek"))
                Spacer()
                Text(model.countLabel).monospacedDigit().lineLimit(1)
            }
        } footer: {
            if model.isFull {
                Text(AppLocalized.text("ai.songwriting_memory.your_library_is_full", fallback: "Deine Bibliothek ist voll. Lösche alte Einträge oder wechsle den Tarif für mehr Platz."))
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
                Picker(AppLocalized.text("ai.songwriting_memory.type", fallback: "Art"), selection: $kind) {
                    ForEach(CoWriterLibraryEntry.Kind.allCases) { Label($0.title, systemImage: $0.systemImage).tag($0) }
                }
                TextField(AppLocalized.text("ai.songwriting_memory.title_optional", fallback: "Titel (optional)"), text: Binding(get: { title }, set: { title = String($0.prefix(CoWriterLibraryEntry.titleMax)) }))
                Section {
                    TextField(AppLocalized.text("ai.songwriting_memory.your_text_idea_or", fallback: "Dein Text, deine Idee oder Notiz"), text: Binding(get: { text },
                              set: { text = String($0.prefix(CoWriterLibraryEntry.textMax)) }), axis: .vertical)
                        .lineLimit(6...16)
                } footer: {
                    Text("\(text.count)/\(CoWriterLibraryEntry.textMax)").monospacedDigit()
                }
                Section {
                    TextField(AppLocalized.text("ai.songwriting_memory.tags_separated_by_commas", fallback: "Tags, mit Komma getrennt (z. B. nacht, hamburg)"), text: $tags)
                        .textInputAutocapitalization(.never)
                } footer: {
                    Text(AppLocalized.text("ai.songwriting_memory.tags_help_the_co", fallback: "Tags helfen dem Co-Writer, den Eintrag zur passenden Anfrage zu finden."))
                }
                if let message = model.errorMessage { Text(message).font(.inter(.footnote)).foregroundStyle(.secondary) }
            }
            .navigationTitle(existing == nil ? "Neuer Eintrag" : "Eintrag")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(AppLocalized.text("common.cancel", fallback: "Abbrechen")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    if model.isSaving { ProgressView() } else {
                        Button(AppLocalized.text("ai.songwriting_memory.save", fallback: "Sichern")) {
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
                    TextField(AppLocalized.text("ai.songwriting_memory.style_profile", fallback: "Stil-Profil"), text: Binding(get: { text }, set: { text = String($0.prefix(4000)) }), axis: .vertical)
                        .lineLimit(8...24)
                } footer: {
                    Text(AppLocalized.text("ai.songwriting_memory.correct_what_s_wrong", fallback: "Korrigiere, was nicht stimmt, z. B. Themen oder Tabus. Eine neue Stil-Analyse ergänzt dieses Profil, statt es zu ersetzen."))
                }
                if let message = model.errorMessage { Text(message).font(.inter(.footnote)).foregroundStyle(.secondary) }
            }
            .navigationTitle(AppLocalized.text("ai.songwriting_memory.style_profile", fallback: "Stil-Profil"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(AppLocalized.text("common.cancel", fallback: "Abbrechen")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    if model.isSaving { ProgressView() } else {
                        Button(AppLocalized.text("ai.songwriting_memory.save", fallback: "Sichern")) { Task { if await model.saveProfile(text) { dismiss() } } }
                            .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
            }
        }
        .onAppear { text = model.profile?.text ?? "" }
    }
}
