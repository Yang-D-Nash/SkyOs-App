import Foundation
import FirebaseFunctions

/// Rap-Co-Writer (Owner 04.12.2026). Server: `songwritingCoWriter` → FreeLLMAPI. Die App schickt Modus,
/// Eingabe und aufbereitetes Material; Stil-Profil liegt nur auf dem Server.
enum CoWriterMode: String, CaseIterable, Identifiable {
    case rhymes = "REIME"
    case hook = "HOOK"
    case verse = "STROPHE"
    case punch = "PUNCH"
    case check = "CHECK"
    case image = "BILD"
    case material = "MATERIAL_AUSWERTEN"
    case style = "STIL_ANALYSE"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .rhymes: "Reime"
        case .hook: "Hook"
        case .verse: "Strophe"
        case .punch: "Punch"
        case .check: "Check"
        case .image: "Bild"
        case .material: "Material"
        case .style: "Mein Stil"
        }
    }

    var systemImage: String {
        switch self {
        case .rhymes: "textformat.abc"
        case .hook: "repeat"
        case .verse: "text.alignleft"
        case .punch: "bolt.fill"
        case .check: "checkmark.seal"
        case .image: "photo"
        case .material: "tray.full"
        case .style: "person.text.rectangle"
        }
    }

    var placeholder: String {
        switch self {
        case .rhymes: "Ein Wort, z. B. „Nacht“"
        case .hook: "Thema und Stimmung der Hook"
        case .verse: "Worum geht die Strophe?"
        case .punch: "Die Zeile, die härter werden soll"
        case .check: "Füge deinen Text ein"
        case .image: "Optional: Was soll das Bild erzählen?"
        case .material: "Optional: Worauf soll ich achten?"
        case .style: "Füge ein paar eigene Zeilen ein"
        }
    }

    var hint: String {
        switch self {
        case .rhymes: "20 Reime, von einsilbig bis mehrsilbig."
        case .hook: "3 Varianten à 4 Zeilen."
        case .verse: "Reimsilben in [Klammern], Bars und BPM werden eingehalten."
        case .punch: "5 härtere oder cleverere Versionen."
        case .check: "Ehrliches Feedback mit Verbesserung pro Zeile."
        case .image: "Szene aus Foto oder Video, dazu 8 Zeilen."
        case .material: "Themen, Bilder und 5–10 Zeilen aus Notizen, Memos, Fotos oder Videos."
        case .style: "Lernt deinen Stil – danach schreibe ich in deinem Ton."
        }
    }

    var usesBeat: Bool { self == .verse || self == .hook }
    var needsVisual: Bool { self == .image }
}

struct CoWriterMedia: Identifiable, Equatable {
    enum Kind: Equatable { case image, audio }
    enum Source: String { case file, video }
    let id = UUID()
    let kind: Kind
    let source: Source
    let data: Data
    let mimeType: String
    let label: String
}

struct CoWriterStyleProfile: Equatable {
    let text: String
    let updatedAt: Date?
}

struct CoWriterResult: Equatable {
    let mode: CoWriterMode
    let lines: [String]
    let tags: [String]
    let notes: String
    let missingMaterial: [String]
    let usedProfile: Bool
    let profile: CoWriterStyleProfile?
    /// Titel der Bibliothekseinträge, die der Server für diese Anfrage mitgegeben hat.
    var usedLibrary: [String] = []
    /// Kontostand nach dieser Anfrage, wie ihn der Server gebucht hat; nil, wenn er fehlt.
    var usage: CoWriterUsage?
}

/// Rest-Credits nach einer Co-Writer-Anfrage (Server: `usage` in `songwritingCoWriter`).
struct CoWriterUsage: Equatable {
    let remaining: Int
    let limit: Int
    let unit: String
    let period: String

    static func parse(_ value: Any?) -> CoWriterUsage? {
        guard let usage = value as? [String: Any],
              let remaining = (usage["remainingForKind"] as? NSNumber)?.intValue,
              let limit = (usage["limitForKind"] as? NSNumber)?.intValue,
              remaining >= 0, limit >= 0 else { return nil }
        return CoWriterUsage(remaining: remaining, limit: limit,
                             unit: (usage["usageUnit"] as? String) ?? "requests",
                             period: (usage["creditPeriod"] as? String) ?? "day")
    }
}

/// Eintrag der Co-Writer-Bibliothek „Dein Gedächtnis“ (nur Text; Medien werden nie gespeichert).
struct CoWriterLibraryEntry: Identifiable, Equatable, Hashable {
    enum Kind: String, CaseIterable, Identifiable {
        case text, idea, note, transcript, scene
        var id: String { rawValue }
        var title: String {
            switch self {
            case .text: "Eigener Text"
            case .idea: "Idee"
            case .note: "Notiz"
            case .transcript: "Transkript"
            case .scene: "Szene"
            }
        }
        var systemImage: String {
            switch self {
            case .text: "text.quote"
            case .idea: "lightbulb"
            case .note: "note.text"
            case .transcript: "waveform"
            case .scene: "photo"
            }
        }
    }

    let id: String
    var kind: Kind
    var title: String
    var text: String
    var tags: [String]
    var updatedAt: Date?

    static let textMax = 4000
    static let titleMax = 80
}

struct CoWriterLibrarySnapshot: Equatable {
    var entries: [CoWriterLibraryEntry]
    /// nil = unbegrenzt (Owner, Crew).
    var limit: Int?
}

enum CoWriterServiceError: LocalizedError {
    case offline
    case invalidResponse

    var errorDescription: String? {
        switch self {
        case .offline: "Du bist offline. Der Co-Writer ist wieder da, sobald Internet da ist."
        case .invalidResponse: "Der Co-Writer hat keine lesbare Antwort geliefert. Bitte noch einmal."
        }
    }
}

protocol SongwritingCoWriterServicing {
    func generate(mode: CoWriterMode, input: String, notes: String, media: [CoWriterMedia],
                  bpm: Int?, bars: Int?, useProfile: Bool, useLibrary: Bool) async throws -> CoWriterResult
    func loadProfile() async throws -> CoWriterStyleProfile?
    func clearProfile() async throws
    func saveProfile(_ text: String) async throws -> CoWriterStyleProfile?
    func loadLibrary() async throws -> CoWriterLibrarySnapshot
    func saveLibraryEntry(id: String?, kind: CoWriterLibraryEntry.Kind, title: String, text: String,
                          tags: [String]) async throws -> CoWriterLibraryEntry
    func deleteLibraryEntry(id: String) async throws
    func clearLibrary() async throws
}

struct FirebaseSongwritingCoWriterService: SongwritingCoWriterServicing {
    private let functions: Functions

    init(functions: Functions = Functions.functions(region: "us-central1")) {
        self.functions = functions
    }

    func generate(mode: CoWriterMode, input: String, notes: String, media: [CoWriterMedia],
                  bpm: Int?, bars: Int?, useProfile: Bool, useLibrary: Bool) async throws -> CoWriterResult {
        func encoded(_ kind: CoWriterMedia.Kind) -> [[String: Any]] {
            media.filter { $0.kind == kind }.map {
                ["data": $0.data.base64EncodedString(), "mimeType": $0.mimeType, "source": $0.source.rawValue]
            }
        }
        var payload: [String: Any] = [
            "action": "generate", "mode": mode.rawValue, "input": input, "useProfile": useProfile, "useLibrary": useLibrary,
            "requestId": UUID().uuidString, "appLanguage": AppLocalized.languageCode,
            "material": ["notes": notes, "images": encoded(.image), "audio": encoded(.audio)]
        ]
        if mode.usesBeat, let bpm { payload["bpm"] = bpm }
        if mode.usesBeat, let bars { payload["bars"] = bars }
        let data = try await call(payload)
        guard let lines = data["ergebnis"] as? [String] else { throw CoWriterServiceError.invalidResponse }
        return CoWriterResult(
            mode: CoWriterMode(rawValue: data["modus"] as? String ?? "") ?? mode,
            lines: lines,
            tags: data["tags"] as? [String] ?? [],
            notes: (data["hinweise"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines),
            missingMaterial: data["missingMaterial"] as? [String] ?? [],
            usedProfile: data["usedProfile"] as? Bool ?? false,
            profile: Self.profile(data["profile"]),
            usedLibrary: (data["usedLibrary"] as? [[String: Any]] ?? []).compactMap { $0["title"] as? String },
            usage: CoWriterUsage.parse(data["usage"])
        )
    }

    func saveProfile(_ text: String) async throws -> CoWriterStyleProfile? {
        Self.profile(try await call(["action": "save_profile", "text": text])["profile"])
    }

    func loadLibrary() async throws -> CoWriterLibrarySnapshot {
        let data = try await call(["action": "library_list"])
        return CoWriterLibrarySnapshot(entries: (data["entries"] as? [[String: Any]] ?? []).compactMap(Self.entry),
                                       limit: (data["limit"] as? NSNumber)?.intValue)
    }

    func saveLibraryEntry(id: String?, kind: CoWriterLibraryEntry.Kind, title: String, text: String,
                          tags: [String]) async throws -> CoWriterLibraryEntry {
        var entry: [String: Any] = ["type": kind.rawValue, "title": title, "text": text, "tags": tags]
        if let id { entry["id"] = id }
        guard let saved = (try await call(["action": "library_save", "entry": entry])["entry"] as? [String: Any])
            .flatMap(Self.entry) else { throw CoWriterServiceError.invalidResponse }
        return saved
    }

    func deleteLibraryEntry(id: String) async throws {
        _ = try await call(["action": "library_delete", "id": id])
    }

    func clearLibrary() async throws {
        _ = try await call(["action": "library_clear"])
    }

    private static func entry(_ value: [String: Any]) -> CoWriterLibraryEntry? {
        guard let id = value["id"] as? String, let text = value["text"] as? String, !text.isEmpty else { return nil }
        let millis = (value["updatedAt"] as? NSNumber)?.doubleValue ?? 0
        return CoWriterLibraryEntry(id: id, kind: CoWriterLibraryEntry.Kind(rawValue: value["type"] as? String ?? "") ?? .text,
                                    title: value["title"] as? String ?? "", text: text,
                                    tags: value["tags"] as? [String] ?? [],
                                    updatedAt: millis > 0 ? Date(timeIntervalSince1970: millis / 1000) : nil)
    }

    func loadProfile() async throws -> CoWriterStyleProfile? {
        Self.profile(try await call(["action": "profile"])["profile"])
    }

    func clearProfile() async throws {
        _ = try await call(["action": "clear_profile"])
    }

    private func call(_ payload: [String: Any]) async throws -> [String: Any] {
        let isOnline = await MainActor.run { NetworkStatusMonitor.shared.isOnline }
        guard isOnline else { throw CoWriterServiceError.offline }
        let callable = functions.httpsCallable("songwritingCoWriter")
        // Transkription + Bildanalyse + Text brauchen länger als das 70-s-Standardlimit.
        callable.timeoutInterval = 180
        let result = try await callable.call(payload)
        try Task.checkCancellation()
        guard let data = result.data as? [String: Any] else { throw CoWriterServiceError.invalidResponse }
        return data
    }

    private static func profile(_ value: Any?) -> CoWriterStyleProfile? {
        guard let value = value as? [String: Any],
              let text = (value["text"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines),
              !text.isEmpty else { return nil }
        let date = (value["updatedAt"] as? String).flatMap { ISO8601DateFormatter.coWriter.date(from: $0) }
        return CoWriterStyleProfile(text: text, updatedAt: date)
    }
}

private extension ISO8601DateFormatter {
    static let coWriter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()
}
