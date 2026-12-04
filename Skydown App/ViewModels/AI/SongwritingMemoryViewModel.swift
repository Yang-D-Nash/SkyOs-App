import Foundation

/// „Dein Gedächtnis“ im Co-Writer: Stil-Profil (sichtbar, bearbeitbar) und Bibliothek (eigene Texte, Ideen, Notizen).
/// An das Konto gebunden; Antworten eines vorherigen Kontos werden verworfen.
@MainActor
final class SongwritingMemoryViewModel: ObservableObject {
    @Published private(set) var entries: [CoWriterLibraryEntry] = []
    @Published private(set) var limit: Int?
    @Published private(set) var profile: CoWriterStyleProfile?
    @Published private(set) var isLoading = false
    @Published private(set) var isSaving = false
    @Published var errorMessage: String?

    private let service: SongwritingCoWriterServicing
    private var accountID: String?
    private var token = UUID()

    init(service: SongwritingCoWriterServicing = FirebaseSongwritingCoWriterService()) {
        self.service = service
    }

    var isFull: Bool { limit.map { entries.count >= $0 } ?? false }
    var countLabel: String { limit.map { "\(entries.count) von \($0)" } ?? "\(entries.count)" }

    func bind(accountID: String?) {
        guard accountID != self.accountID else { return }
        self.accountID = accountID
        token = UUID()
        entries = []; limit = nil; profile = nil; errorMessage = nil
        guard accountID != nil else { return }
        Task { await reload() }
    }

    func reload() async {
        let current = token
        isLoading = true
        defer { if current == token { isLoading = false } }
        do {
            async let library = service.loadLibrary()
            async let loadedProfile = service.loadProfile()
            let (snapshot, profile) = try await (library, loadedProfile)
            guard current == token else { return }
            entries = snapshot.entries; limit = snapshot.limit; self.profile = profile
        } catch {
            guard current == token else { return }
            errorMessage = SongwritingCoWriterViewModel.libraryMessage(for: error)
        }
    }

    @discardableResult
    func save(_ existing: CoWriterLibraryEntry?, kind: CoWriterLibraryEntry.Kind, title: String, text: String,
              tags: [String]) async -> Bool {
        await perform {
            let saved = try await self.service.saveLibraryEntry(id: existing?.id, kind: kind, title: title, text: text, tags: tags)
            return {
                self.entries.removeAll { $0.id == saved.id }
                self.entries.insert(saved, at: 0)
            }
        }
    }

    func delete(_ entry: CoWriterLibraryEntry) async {
        _ = await perform {
            try await self.service.deleteLibraryEntry(id: entry.id)
            return { self.entries.removeAll { $0.id == entry.id } }
        }
    }

    func clearLibrary() async {
        _ = await perform {
            try await self.service.clearLibrary()
            return { self.entries = [] }
        }
    }

    @discardableResult
    func saveProfile(_ text: String) async -> Bool {
        await perform {
            let saved = try await self.service.saveProfile(text)
            return { self.profile = saved }
        }
    }

    func clearProfile() async {
        _ = await perform {
            try await self.service.clearProfile()
            return { self.profile = nil }
        }
    }

    /// `work` liefert die Zustandsänderung; sie wird nur übernommen, wenn das Konto noch dasselbe ist.
    private func perform(_ work: @escaping () async throws -> () -> Void) async -> Bool {
        guard !isSaving else { return false }
        let current = token
        isSaving = true
        errorMessage = nil
        defer { if current == token { isSaving = false } }
        do {
            let apply = try await work()
            guard current == token else { return false }
            apply()
            return true
        } catch {
            guard current == token else { return false }
            errorMessage = SongwritingCoWriterViewModel.libraryMessage(for: error)
            return false
        }
    }
}
