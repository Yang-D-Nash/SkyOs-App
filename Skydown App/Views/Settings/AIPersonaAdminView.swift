import PhotosUI
import SwiftUI

/// Owner: Einstieg in die Personen-Auswahl der Bild-KI (unter „KI-Laufzeit“).
struct AIPersonaAdminEntryCard: View {
    let colorScheme: ColorScheme
    @State private var isPresented = false

    var body: some View {
        Button { isPresented = true } label: {
            HStack(spacing: SkydownLayout.stackSpacingMicro) {
                Image(systemName: "person.crop.square.badge.camera").font(.subheadline.weight(.bold))
                    .foregroundStyle(AppColors.accentMystic(for: colorScheme)).accessibilityHidden(true)
                Text(AppLocalized.text("settings.ai_persona.entry", fallback: "Personen für Bild-KI"))
                    .font(.inter(.subheadline).weight(.semibold)).foregroundStyle(AppColors.text(for: colorScheme))
                    .lineLimit(1)
                Spacer(minLength: 8)
                Image(systemName: "chevron.right").font(.caption.weight(.bold))
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme)).accessibilityHidden(true)
            }
            .padding(.horizontal, 12).frame(minHeight: 44)
            .skydownPanelSurface(colorScheme: colorScheme, accent: AppColors.accentMystic(for: colorScheme),
                                 cornerRadius: SkydownLayout.compactRadius, appearance: .quiet)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("settings.ai_persona.entry")
        .sheet(isPresented: $isPresented) { AIPersonaAdminView().skydownSheet(.form) }
    }
}

/// Owner-Verwaltung: Anzeigename, Namensvarianten, Artist-Profil, Projektcredit, Referenzbild und Freigabe.
struct AIPersonaAdminView: View {
    @StateObject private var store = AIPersonaAdminStore()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                if let error = store.errorMessage {
                    Section { Text(error).font(.inter(.footnote)).foregroundStyle(.red) }
                }
                Section {
                    ForEach(store.visibleRecords) { record in
                        NavigationLink {
                            AIPersonaEditorView(store: store, recordID: record.id)
                        } label: { AIPersonaAdminRow(record: record) }
                    }
                    if store.records.isEmpty && !store.isLoading {
                        Text(AppLocalized.text("settings.ai_persona.empty", fallback: "Noch keine Personen. Übernimm die Vorlage oder lege eine Person an."))
                            .font(.inter(.footnote)).foregroundStyle(.secondary)
                    }
                } footer: {
                    Text(AppLocalized.text("settings.ai_persona.footer", fallback: "Credits, Links und Bildkandidaten sind keine Freigabe. Auswählbar ist eine Person erst mit Frontalfoto und Status „Freigegeben“."))
                }
                Section {
                    Toggle(AppLocalized.text("settings.ai_persona.show_archived", fallback: "Archivierte zeigen"),
                           isOn: $store.showsArchived)
                    Button {
                        Task { await store.perform(.seedDrafts) }
                    } label: {
                        Label(AppLocalized.text("settings.ai_persona.seed", fallback: "Vorlage übernehmen"),
                              systemImage: "tray.and.arrow.down")
                    }
                    .disabled(store.isSaving)
                } footer: {
                    Text(AppLocalized.text("settings.ai_persona.seed_footer", fallback: "Legt fehlende Personen aus der Sichtung als Entwurf an. Nichts wird überschrieben oder freigegeben."))
                }
            }
            .overlay { if store.isLoading && store.records.isEmpty { ProgressView() } }
            .navigationTitle(AppLocalized.text("settings.ai_persona.title", fallback: "Personen"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(AppLocalized.text("common.close", fallback: "Schließen")) { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    NavigationLink {
                        AIPersonaEditorView(store: store, recordID: nil)
                    } label: {
                        Image(systemName: "plus")
                    }
                    .help(AppLocalized.text("settings.ai_persona.add", fallback: "Person anlegen"))
                    .accessibilityLabel(AppLocalized.text("settings.ai_persona.add", fallback: "Person anlegen"))
                }
            }
            .refreshable { await store.reload() }
            .task { await store.reload() }
        }
    }
}

private struct AIPersonaAdminRow: View {
    let record: AIPersonaRecord
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        HStack(spacing: 12) {
            AIPersonaAvatar(previewData: record.previewData, name: record.displayName, size: 40,
                            accent: AppColors.accentMystic(for: colorScheme))
            VStack(alignment: .leading, spacing: 2) {
                Text(record.displayName).font(.inter(.body).weight(.semibold)).lineLimit(1)
                Text(record.archived ? AppLocalized.text("settings.ai_persona.archived", fallback: "Archiviert") : record.status.title)
                    .font(.inter(.caption)).foregroundStyle(statusColor).lineLimit(1)
            }
            Spacer(minLength: 8)
            if record.artistID != nil {
                Image(systemName: "music.mic").foregroundStyle(.secondary)
                    .help(AppLocalized.text("settings.ai_persona.has_artist", fallback: "Mit Artist-Profil"))
                    .accessibilityLabel(AppLocalized.text("settings.ai_persona.has_artist", fallback: "Mit Artist-Profil"))
            }
            Image(systemName: record.hasReference ? "photo.fill" : "photo.badge.exclamationmark")
                .foregroundStyle(record.hasReference ? Color.secondary : Color.orange)
                .help(record.hasReference ? AppLocalized.text("settings.ai_persona.has_reference", fallback: "Referenzbild hinterlegt")
                                          : AppLocalized.text("settings.ai_persona.no_reference", fallback: "Kein Referenzbild"))
                .accessibilityLabel(record.hasReference ? AppLocalized.text("settings.ai_persona.has_reference", fallback: "Referenzbild hinterlegt")
                                                        : AppLocalized.text("settings.ai_persona.no_reference", fallback: "Kein Referenzbild"))
        }
        .accessibilityElement(children: .combine)
    }

    private var statusColor: Color {
        if record.archived { return .secondary }
        switch record.status {
        case .approved: return AppColors.success(for: colorScheme)
        case .blocked: return .red
        case .draft: return .secondary
        }
    }
}

/// Bearbeiten oder Anlegen (recordID nil). App-Profil, Projektcredit und Bildfreigabe stehen getrennt.
private struct AIPersonaEditorView: View {
    @ObservedObject var store: AIPersonaAdminStore
    let recordID: String?
    @ObservedObject private var artistPages = ArtistPagesStore.shared
    @Environment(\.dismiss) private var dismiss
    @State private var draft = AIPersonaDraft()
    @State private var aliasesText = ""
    @State private var loadedRevision: Int?
    @State private var photoItem: PhotosPickerItem?
    @State private var pickerSlot: AIPersonaReferenceSlot?
    @State private var showsPhotoPicker = false
    @State private var confirmsArchive = false

    private var record: AIPersonaRecord? { recordID.flatMap(store.record) }
    private var isNew: Bool { recordID == nil }
    private var linkablePages: [ArtistPage] {
        artistPages.pages.filter { !$0.isPlaceholder }
            .sorted { $0.artistName.localizedCaseInsensitiveCompare($1.artistName) == .orderedAscending }
    }

    var body: some View {
        Form {
            Section(AppLocalized.text("settings.ai_persona.section.name", fallback: "Name")) {
                TextField(AppLocalized.text("settings.ai_persona.display_name", fallback: "Anzeigename"), text: $draft.displayName)
                TextField(AppLocalized.text("settings.ai_persona.aliases", fallback: "Namensvarianten, mit Komma"), text: $aliasesText)
                    .textInputAutocapitalization(.never)
            }
            Section {
                Picker(AppLocalized.text("settings.ai_persona.artist_profile", fallback: "Artist-Profil"), selection: $draft.artistID) {
                    Text(AppLocalized.text("settings.ai_persona.no_artist", fallback: "Ohne Profil")).tag(String?.none)
                    ForEach(linkablePages) { page in
                        Text("\(page.artistName) · \(page.brand.displayTitle)").tag(Optional(page.id))
                    }
                }
            } header: {
                Text(AppLocalized.text("settings.ai_persona.section.profile", fallback: "App-Profil"))
            } footer: {
                Text(isNew ? AppLocalized.text("settings.ai_persona.id_hint_new", fallback: "Mit Profil übernimmt die Person die Katalog-ID, sonst bekommt sie eine eigene feste ID.")
                           : (recordID.map { AppLocalized.format("settings.ai_persona.id_hint", fallback: "Feste ID: %@", $0) } ?? ""))
            }
            Section(AppLocalized.text("settings.ai_persona.section.credit", fallback: "Projektcredit")) {
                Picker(AppLocalized.text("settings.ai_persona.role", fallback: "Rolle"), selection: $draft.role) {
                    ForEach(AIPersonaRole.allCases) { Text($0.title).tag($0) }
                }
                TextField(AppLocalized.text("settings.ai_persona.credit_note", fallback: "Projektbezug"), text: $draft.creditNote)
            }
            Section {
                Picker(AppLocalized.text("settings.ai_persona.kind", fallback: "Bildart"), selection: $draft.referenceKind) {
                    ForEach(AIPersonaReferenceKind.allCases) { Text($0.title).tag($0) }
                }
                Picker(AppLocalized.text("settings.ai_persona.audience", fallback: "Sichtbar für"), selection: $draft.audience) {
                    ForEach(AIPersonaAudience.allCases) { Text($0.title).tag($0) }
                }
                if let record {
                    statusRow(record)
                }
            } header: {
                Text(AppLocalized.text("settings.ai_persona.section.approval", fallback: "Bildfreigabe"))
            } footer: {
                Text(isNew ? AppLocalized.text("settings.ai_persona.save_first", fallback: "Erst speichern, dann Referenzbild hochladen und freigeben.")
                           : AppLocalized.text("settings.ai_persona.reference_footer", fallback: "Das Referenzbild bleibt privat auf dem Server. Ein neues Bild setzt die Freigabe zurück. „Mit Maske“: Die Bild-KI zeigt die Person immer mit Maske und nie ein Gesicht."))
            }
            if let record {
                Section {
                    referenceRow(record)
                    ForEach(AIPersonaReferenceSlot.allCases.filter { $0 != .front }) { slot in
                        slotRow(record, slot: slot)
                    }
                } header: {
                    Text(AppLocalized.text("settings.ai_persona.section.photos", fallback: "Referenzfotos"))
                } footer: {
                    Text(AppLocalized.text("settings.ai_persona.photos_footer", fallback: "Mehr Winkel = bessere Gesichtstreue. Ideal: 3–5 aktuelle, scharfe, helle Fotos ohne Sonnenbrille, Filter oder verdeckendes Cap. Alle Fotos kommen als ein Referenzblatt an die Bild-KI."))
                }
            }
            Section {
                TextField(AppLocalized.text("settings.ai_persona.traits", fallback: "z. B. kurzer Vollbart, Fade, Tattoo am Hals"),
                          text: $draft.traits, axis: .vertical)
                    .lineLimit(2...4)
            } header: {
                Text(AppLocalized.text("settings.ai_persona.section.traits", fallback: "Merkmale"))
            } footer: {
                Text(AppLocalized.text("settings.ai_persona.traits_footer", fallback: "Wird bei jedem Bild dieser Person in den Auftrag an die Bild-KI übernommen. Nur sichtbare, bestätigte Merkmale."))
            }
            Section(AppLocalized.text("settings.ai_persona.section.note", fallback: "Notiz")) {
                TextField(AppLocalized.text("settings.ai_persona.owner_note", fallback: "Interne Notiz"), text: $draft.ownerNote, axis: .vertical)
                    .lineLimit(2...5)
            }
            if let error = store.errorMessage {
                Section { Text(error).font(.inter(.footnote)).foregroundStyle(.red) }
            }
            if let record, !record.archived {
                Section {
                    Button(AppLocalized.text("settings.ai_persona.archive", fallback: "Archivieren"), role: .destructive) {
                        confirmsArchive = true
                    }
                }
            }
        }
        .navigationTitle(isNew ? AppLocalized.text("settings.ai_persona.add", fallback: "Person anlegen") : draft.displayName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button(AppLocalized.text("common.save", fallback: "Speichern")) { Task { await save() } }
                    .disabled(draft.displayName.trimmingCharacters(in: .whitespaces).isEmpty || store.isSaving)
            }
        }
        .confirmationDialog(AppLocalized.text("settings.ai_persona.archive_confirm", fallback: "Person archivieren? Sie ist dann für Bilder gesperrt."),
                            isPresented: $confirmsArchive, titleVisibility: .visible) {
            Button(AppLocalized.text("settings.ai_persona.archive", fallback: "Archivieren"), role: .destructive) {
                guard let record else { return }
                Task { if await store.perform(.archive(personaID: record.id, revision: record.revision)) { dismiss() } }
            }
        }
        .onAppear(perform: syncDraft)
        .onChange(of: record?.revision) { _, _ in syncDraft() }
        .photosPicker(isPresented: $showsPhotoPicker, selection: $photoItem, matching: .images)
        .onChange(of: photoItem) { _, item in
            guard let item, let record, let slot = pickerSlot else { return }
            Task {
                defer { photoItem = nil; pickerSlot = nil }
                guard let data = try? await item.loadTransferable(type: Data.self) else {
                    store.errorMessage = AIPersonaError(reason: "persona_image_invalid").localizedDescription
                    return
                }
                _ = await store.upload(photo: data, to: record, slot: slot)
            }
        }
    }

    @ViewBuilder
    private func referenceRow(_ record: AIPersonaRecord) -> some View {
        HStack(spacing: 12) {
            AIPersonaAvatar(previewData: record.previewData, name: record.displayName, size: 56,
                            accent: AppColors.accentMystic(for: .dark))
            VStack(alignment: .leading, spacing: 8) {
                Text(AIPersonaReferenceSlot.front.title).font(.inter(.subheadline).weight(.semibold))
                Button { pickPhoto(for: .front) } label: {
                    Label(record.hasReference ? AppLocalized.text("settings.ai_persona.replace_photo", fallback: "Foto ersetzen")
                                              : AppLocalized.text("settings.ai_persona.pick_photo", fallback: "Foto wählen"),
                          systemImage: "photo.badge.plus")
                }
                .disabled(store.isSaving || record.archived || isDirty)
                if record.hasReference {
                    Button(role: .destructive) {
                        Task { await store.perform(.clearReference(personaID: record.id, revision: record.revision, slot: .front)) }
                    } label: {
                        Label(AppLocalized.text("settings.ai_persona.remove_photo", fallback: "Foto entfernen"), systemImage: "trash")
                    }
                    .disabled(store.isSaving || isDirty)
                }
            }
        }
        .buttonStyle(.borderless)
    }

    /// Zusatzwinkel: nur Status und Aktionen (die Fotos selbst bleiben privat auf dem Server).
    @ViewBuilder
    private func slotRow(_ record: AIPersonaRecord, slot: AIPersonaReferenceSlot) -> some View {
        let isSet = record.referenceSlots.contains(slot)
        HStack(spacing: 12) {
            Image(systemName: isSet ? "checkmark.circle.fill" : "circle.dashed")
                .foregroundStyle(isSet ? AppColors.success(for: .dark) : Color.secondary)
                .accessibilityHidden(true)
            Text(slot.title).lineLimit(1)
            Spacer(minLength: 8)
            Button { pickPhoto(for: slot) } label: {
                Image(systemName: isSet ? "arrow.triangle.2.circlepath" : "photo.badge.plus")
            }
            .accessibilityLabel(isSet ? AppLocalized.text("settings.ai_persona.replace_photo", fallback: "Foto ersetzen")
                                      : AppLocalized.text("settings.ai_persona.pick_photo", fallback: "Foto wählen"))
            .disabled(store.isSaving || record.archived || isDirty || !record.hasReference)
            if isSet {
                Button(role: .destructive) {
                    Task { await store.perform(.clearReference(personaID: record.id, revision: record.revision, slot: slot)) }
                } label: { Image(systemName: "trash") }
                .accessibilityLabel(AppLocalized.text("settings.ai_persona.remove_photo", fallback: "Foto entfernen"))
                .disabled(store.isSaving || isDirty)
            }
        }
        .buttonStyle(.borderless)
    }

    private func pickPhoto(for slot: AIPersonaReferenceSlot) {
        pickerSlot = slot
        showsPhotoPicker = true
    }

    @ViewBuilder
    private func statusRow(_ record: AIPersonaRecord) -> some View {
        LabeledContent(AppLocalized.text("settings.ai_persona.status", fallback: "Status"), value: record.status.title)
        if let blocker = record.approvalBlocker, !record.archived {
            Text(AIPersonaError.message(for: blocker)).font(.inter(.caption)).foregroundStyle(.orange)
        }
        HStack(spacing: 8) {
            ForEach(AIPersonaStatus.allCases.filter { $0 != record.status }) { status in
                Button(status.title) {
                    Task { await store.perform(.setStatus(personaID: record.id, revision: record.revision, status: status)) }
                }
                .buttonStyle(.bordered)
                .lineLimit(1)
                .disabled(store.isSaving || record.archived || isDirty || (status == .approved && record.approvalBlocker != nil))
            }
        }
        if isDirty {
            Text(AppLocalized.text("settings.ai_persona.save_before_status", fallback: "Erst speichern, dann Foto oder Status ändern."))
                .font(.inter(.caption)).foregroundStyle(.secondary)
        }
    }

    /// Übernimmt den gespeicherten Stand. Gespeichert wird immer gegen die hier geladene Revision.
    private func syncDraft() {
        guard let record, loadedRevision != record.revision else { return }
        loadedRevision = record.revision
        draft = AIPersonaDraft(record: record)
        aliasesText = record.aliases.joined(separator: ", ")
    }

    private var parsedAliases: [String] {
        aliasesText.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
    }

    /// Ungespeicherte Eingaben: Bild und Status erst nach dem Speichern ändern, damit nichts verloren geht.
    private var isDirty: Bool {
        guard let record else { return false }
        var current = draft
        current.aliases = parsedAliases
        return current != AIPersonaDraft(record: record)
    }

    private func save() async {
        draft.aliases = parsedAliases
        if await store.perform(.upsert(draft)), isNew { dismiss() }
    }
}
