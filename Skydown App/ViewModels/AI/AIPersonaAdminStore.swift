import Foundation

/// Owner-Verwaltung der Personen für die Bild-KI. Jede Änderung trägt den gesehenen Stand (Revision);
/// hat sich der Eintrag inzwischen geändert, lädt die Liste neu statt zu überschreiben.
@MainActor
final class AIPersonaAdminStore: ObservableObject {
    @Published private(set) var records: [AIPersonaRecord] = []
    @Published private(set) var isLoading = false
    @Published private(set) var isSaving = false
    @Published var errorMessage: String?
    @Published var showsArchived = false

    private let service: AIPersonaServicing
    private var loadToken = UUID()

    init(service: AIPersonaServicing = FirebaseAIPersonaService()) {
        self.service = service
    }

    var visibleRecords: [AIPersonaRecord] { records.filter { showsArchived || !$0.archived } }

    func record(_ id: String) -> AIPersonaRecord? { records.first { $0.id == id } }

    func reload() async {
        let token = UUID()
        loadToken = token
        isLoading = true
        defer { if token == loadToken { isLoading = false } }
        do {
            let loaded = try await service.manage(.list)
            guard token == loadToken else { return }
            records = loaded
            errorMessage = nil
        } catch {
            guard token == loadToken else { return }
            errorMessage = error.localizedDescription
        }
    }

    @discardableResult
    func perform(_ action: AIPersonaManageAction) async -> Bool {
        guard !isSaving else { return false }
        isSaving = true
        loadToken = UUID()  // eine laufende Liste darf das Ergebnis nicht überschreiben
        defer { isSaving = false }
        do {
            records = try await service.manage(action)
            errorMessage = nil
            return true
        } catch {
            errorMessage = error.localizedDescription
            if (error as? AIPersonaError)?.reason == "persona_conflict" { await reload() }
            return false
        }
    }

    func upload(photo data: Data, to record: AIPersonaRecord, slot: AIPersonaReferenceSlot) async -> Bool {
        guard let prepared = AIPersonaImagePreparer.prepare(data) else {
            errorMessage = AIPersonaError(reason: "persona_image_invalid").localizedDescription
            return false
        }
        return await perform(.uploadReference(personaID: record.id, revision: record.revision, slot: slot,
                                              reference: prepared.reference, preview: prepared.preview))
    }
}
