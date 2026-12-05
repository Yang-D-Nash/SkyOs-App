import FirebaseFunctions
import Foundation
import PhotosUI
import SwiftUI

/// Zustand des Rap-Co-Writers. Antworten sind an Konto und Anfrage gebunden: kommt eine alte Antwort nach
/// einem Kontowechsel oder einer neueren Anfrage zurück, wird sie verworfen.
@MainActor
final class SongwritingCoWriterViewModel: ObservableObject {
    enum Phase: Equatable { case idle, preparing, working, failed(String) }

    @Published var mode: CoWriterMode = .rhymes
    @Published var input = ""
    @Published var notes = ""
    @Published var bpm = 90
    @Published var bars = 16
    @Published var useProfile = true
    /// Passende Einträge aus „Dein Gedächtnis“ mitgeben (Server wählt höchstens 6 aus).
    @Published var useLibrary = true
    @Published private(set) var media: [CoWriterMedia] = []
    @Published private(set) var phase: Phase = .idle
    @Published private(set) var result: CoWriterResult?
    /// Letzter vom Server gebuchter Stand; vor der ersten Anfrage unbekannt (dann keine Zahl).
    @Published private(set) var lastUsage: CoWriterUsage?
    @Published private(set) var profile: CoWriterStyleProfile?
    @Published private(set) var attachmentNotice: String?
    enum LibrarySaveState: Equatable { case idle, saving, saved, failed(String) }
    /// „In meine Bibliothek“ am aktuellen Ergebnis.
    @Published private(set) var librarySave: LibrarySaveState = .idle

    static let maxImages = 4
    static let maxAudio = 2
    static let maxMediaBytes = 6_200_000

    private let service: SongwritingCoWriterServicing
    private var accountID: String?
    private var requestToken = UUID()
    private var work: Task<Void, Never>?

    init(service: SongwritingCoWriterServicing = FirebaseSongwritingCoWriterService()) {
        self.service = service
    }

    var isBusy: Bool { phase == .preparing || phase == .working }

    var canSend: Bool {
        guard !isBusy else { return false }
        let hasText = !input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let hasNotes = !notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        switch mode {
        case .image: return media.contains { $0.kind == .image }
        case .material: return hasNotes || !media.isEmpty
        case .style: return input.trimmingCharacters(in: .whitespacesAndNewlines).count >= 80 || hasNotes
        default: return hasText || hasNotes || !media.isEmpty
        }
    }

    /// Credits dieser Anfrage; spiegelt `coWriterCreditCost` in functions/src/songwriting/cowriter-handler.js.
    /// Verbindlich bucht der Server.
    var creditCost: Int {
        let heavyModes: Set<CoWriterMode> = [.style, .material, .image]
        let hasNotes = !notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        return heavyModes.contains(mode) || hasNotes || !media.isEmpty ? 10 : 5
    }

    /// Kosten und Rest in einer Zeile, z. B. „Kostet 5 Credits · 120 von 150 Credits heute“.
    var creditLine: String {
        let cost = AIUsageQuota.costLabel(creditCost)
        guard let usage = lastUsage else { return cost }
        let rest = AIUsageQuota.summary(remaining: usage.remaining, limit: usage.limit, unit: usage.unit,
                                        period: usage.period, legacyWord: AppLocalized.text("ai.membership.available", fallback: "available"))
        return "\(cost) · \(rest)"
    }

    private var mediaBytes: Int { media.reduce(0) { $0 + $1.data.count } }

    func bind(accountID: String?) {
        guard accountID != self.accountID else { return }
        self.accountID = accountID
        work?.cancel()
        requestToken = UUID()
        result = nil
        lastUsage = nil
        profile = nil
        media = []
        phase = .idle
        guard accountID != nil else { return }
        let token = requestToken
        Task { [weak self, service] in
            let loaded = try? await service.loadProfile()
            guard let self, token == self.requestToken else { return }
            self.profile = loaded
        }
    }

    func send() {
        guard canSend else { return }
        let token = UUID()
        requestToken = token
        phase = .working
        let request = (mode, input, notes, media, bpm, bars, useProfile, useLibrary)
        work = Task { [weak self, service] in
            do {
                let result = try await service.generate(mode: request.0, input: request.1, notes: request.2,
                                                        media: request.3, bpm: request.4, bars: request.5,
                                                        useProfile: request.6, useLibrary: request.7)
                guard let self, token == self.requestToken else { return }
                self.result = result
                if let usage = result.usage { self.lastUsage = usage }
                self.librarySave = .idle
                if let profile = result.profile { self.profile = profile }
                self.phase = .idle
            } catch is CancellationError {
                guard let self, token == self.requestToken else { return }
                self.phase = .idle
            } catch {
                guard let self, token == self.requestToken else { return }
                self.phase = .failed(Self.message(for: error))
            }
        }
    }

    /// Ergebnis als Eintrag in „Dein Gedächtnis“ sichern (Server prüft die Tarifgrenze).
    func saveResultToLibrary() {
        guard let result, librarySave != .saving, librarySave != .saved else { return }
        let kind: CoWriterLibraryEntry.Kind = switch result.mode {
        case .image: .scene
        case .material: .idea
        default: .text
        }
        let topic = input.trimmingCharacters(in: .whitespacesAndNewlines)
        let title = topic.isEmpty ? result.mode.title : "\(result.mode.title): \(topic.prefix(50))"
        let text = result.lines.map { $0.trimmingCharacters(in: .whitespaces) == "—" ? "" : $0 }
            .joined(separator: "\n").prefix(CoWriterLibraryEntry.textMax)
        let token = requestToken
        librarySave = .saving
        Task { [weak self, service] in
            do {
                _ = try await service.saveLibraryEntry(id: nil, kind: kind, title: String(title.prefix(CoWriterLibraryEntry.titleMax)),
                                                       text: String(text), tags: result.tags)
                guard let self, token == self.requestToken else { return }
                self.librarySave = .saved
            } catch {
                guard let self, token == self.requestToken else { return }
                self.librarySave = .failed(Self.libraryMessage(for: error))
            }
        }
    }

    /// Bibliotheksfehler: Tarifgrenze und Eingabefehler bringen eine verständliche Servermeldung mit.
    static func libraryMessage(for error: Error) -> String {
        let nsError = error as NSError
        if nsError.domain == FunctionsErrorDomain, let code = FunctionsErrorCode(rawValue: nsError.code),
           [.resourceExhausted, .invalidArgument, .notFound].contains(code) {
            return nsError.localizedDescription
        }
        return message(for: error)
    }

    func cancel() {
        work?.cancel()
        requestToken = UUID()
        phase = .idle
    }

    /// Vom Gedächtnis-Blatt geändertes oder gelöschtes Profil übernehmen.
    func applyProfile(_ profile: CoWriterStyleProfile?) {
        self.profile = profile
    }

    func clearProfile() {
        let token = requestToken
        Task { [weak self, service] in
            do {
                try await service.clearProfile()
                guard let self, token == self.requestToken else { return }
                self.profile = nil
            } catch {
                guard let self, token == self.requestToken else { return }
                self.phase = .failed(Self.message(for: error))
            }
        }
    }

    func remove(_ item: CoWriterMedia) {
        media.removeAll { $0.id == item.id }
    }

    func addPhotos(_ items: [PhotosPickerItem]) {
        attach {
            var added: [CoWriterMedia] = []
            for (index, item) in items.enumerated() {
                if item.supportedContentTypes.contains(where: { $0.conforms(to: .movie) }),
                   let movie = try await item.loadTransferable(type: CoWriterPickedMovie.self) {
                    defer { try? FileManager.default.removeItem(at: movie.url) }
                    added += try await SongwritingMaterialPreparer.video(at: movie.url, label: "Video \(index + 1)")
                } else if let data = try await item.loadTransferable(type: Data.self) {
                    added.append(try await SongwritingMaterialPreparer.image(from: data, label: "Foto \(index + 1)"))
                }
            }
            return added
        }
    }

    func addAudio(_ url: URL) {
        attach {
            let scoped = url.startAccessingSecurityScopedResource()
            defer { if scoped { url.stopAccessingSecurityScopedResource() } }
            return [try await SongwritingMaterialPreparer.audio(at: url, label: url.deletingPathExtension().lastPathComponent)]
        }
    }

    private func attach(_ load: @escaping () async throws -> [CoWriterMedia]) {
        guard !isBusy else { return }
        phase = .preparing
        attachmentNotice = nil
        let token = requestToken
        Task { [weak self] in
            do {
                let added = try await load()
                guard let self, token == self.requestToken else { return }
                self.accept(added)
                self.phase = .idle
            } catch {
                guard let self, token == self.requestToken else { return }
                self.phase = .idle
                self.attachmentNotice = error.localizedDescription
            }
        }
    }

    /// Hält die Server-Grenzen schon in der App ein (4 Bilder, 2 Tonspuren, ~6 MB) und sagt, was wegfiel.
    private func accept(_ added: [CoWriterMedia]) {
        var skipped = 0
        for item in added {
            let sameKind = media.filter { $0.kind == item.kind }.count
            let limit = item.kind == .image ? Self.maxImages : Self.maxAudio
            if sameKind >= limit || mediaBytes + item.data.count > Self.maxMediaBytes {
                skipped += 1
            } else {
                media.append(item)
            }
        }
        if skipped > 0 {
            attachmentNotice = "\(skipped) Anhang\(skipped == 1 ? "" : "e") passte\(skipped == 1 ? "" : "n") nicht mehr – höchstens 4 Bilder und 2 Tonspuren."
        }
    }

    static func message(for error: Error) -> String {
        if let error = error as? CoWriterServiceError { return error.errorDescription ?? "" }
        let nsError = error as NSError
        if nsError.domain == FunctionsErrorDomain,
           let code = FunctionsErrorCode(rawValue: nsError.code) {
            switch code {
            case .invalidArgument, .failedPrecondition:
                return nsError.localizedDescription
            case .resourceExhausted:
                return "Dein KI-Kontingent ist für heute aufgebraucht."
            default:
                break
            }
        }
        if let key = AICallableErrorMessage.localizationKey(for: error) {
            return AppLocalized.text(key, fallback: "Der Co-Writer ist gerade nicht erreichbar. Bitte gleich noch einmal.")
        }
        return "Der Co-Writer ist gerade nicht erreichbar. Bitte gleich noch einmal."
    }
}
