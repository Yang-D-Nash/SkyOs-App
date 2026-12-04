import Foundation
import FirebaseFunctions

// KI-Seitenleiste (Owner 04.12.2026): Projekte und eigene Assistenten. Alles liegt nur auf dem Server
// (users/{uid}/aiProjects, aiAssistants, aiWorkspace/assignments; keine Firestore-Regel) und läuft über das
// Callable `manageAiWorkspace`, das die Tarifgrenzen prüft.

struct AIWorkspaceProject: Identifiable, Equatable, Hashable {
    let id: String
    var name: String
    var instructions: String
    var icon: String
}

struct AIWorkspaceAssistant: Identifiable, Equatable, Hashable {
    let id: String
    var name: String
    var instructions: String
    var icon: String
    var starters: [String]
}

struct AIWorkspaceAssignment: Equatable {
    var projectID: String?
    var assistantID: String?
    var isEmpty: Bool { projectID == nil && assistantID == nil }
}

/// Was mit einer Chatfrage an `generateAiText` geht – der Server liest die Anweisungen selbst.
struct AIWorkspaceSelection: Equatable {
    var sessionID: UUID
    var projectID: String?
    var assistantID: String?
}

struct AIWorkspaceLimits: Equatable {
    /// nil = unbegrenzt (Owner, Crew).
    var projects: Int?
    var assistants: Int?
    static let free = AIWorkspaceLimits(projects: 3, assistants: 1)
}

struct AIWorkspaceSnapshot: Equatable {
    var projects: [AIWorkspaceProject] = []
    var assistants: [AIWorkspaceAssistant] = []
    /// Schlüssel: Chat-ID in Großbuchstaben.
    var assignments: [String: AIWorkspaceAssignment] = [:]
    var limits: AIWorkspaceLimits = .free
}

enum AIWorkspaceLimitsCatalog {
    static let instructionsMax = 4000
    static let nameMax = 60
    static let starterMax = 120
    static let startersMax = 4
    static let icons = ["sparkles", "folder", "music", "mic", "pen", "lightbulb", "megaphone", "calendar",
                        "chart", "heart", "star", "camera", "book", "rocket", "flame", "globe"]

    /// Server-Symbolname → SF Symbol.
    static func systemImage(for icon: String) -> String {
        switch icon {
        case "folder": "folder"
        case "music": "music.note"
        case "mic": "mic"
        case "pen": "pencil"
        case "lightbulb": "lightbulb"
        case "megaphone": "megaphone"
        case "calendar": "calendar"
        case "chart": "chart.line.uptrend.xyaxis"
        case "heart": "heart"
        case "star": "star"
        case "camera": "camera"
        case "book": "book"
        case "rocket": "paperplane"
        case "flame": "flame"
        case "globe": "globe"
        default: "sparkles"
        }
    }
}

enum AIWorkspaceServiceError: LocalizedError {
    case offline
    case invalidResponse
    case server(String)

    var errorDescription: String? {
        switch self {
        case .offline: AppLocalized.text("ai.workspace.offline", fallback: "Du bist offline. Projekte und Assistenten sind wieder da, sobald Internet da ist.")
        case .invalidResponse: AppLocalized.text("ai.workspace.invalid", fallback: "Der Arbeitsbereich hat keine lesbare Antwort geliefert. Bitte noch einmal.")
        case .server(let message): message
        }
    }
}

protocol AIWorkspaceServicing {
    func load() async throws -> AIWorkspaceSnapshot
    func saveProject(_ project: AIWorkspaceProject?, name: String, instructions: String, icon: String) async throws -> AIWorkspaceProject
    func deleteProject(id: String) async throws
    func saveAssistant(_ assistant: AIWorkspaceAssistant?, name: String, instructions: String, icon: String,
                       starters: [String]) async throws -> AIWorkspaceAssistant
    func deleteAssistant(id: String) async throws
    func assign(sessionID: UUID, projectID: String??, assistantID: String??) async throws
}

struct FirebaseAIWorkspaceService: AIWorkspaceServicing {
    private let functions: Functions

    init(functions: Functions = Functions.functions(region: "us-central1")) {
        self.functions = functions
    }

    func load() async throws -> AIWorkspaceSnapshot {
        let data = try await call(["action": "list"])
        var snapshot = AIWorkspaceSnapshot()
        snapshot.projects = (data["projects"] as? [[String: Any]] ?? []).compactMap(Self.project)
        snapshot.assistants = (data["assistants"] as? [[String: Any]] ?? []).compactMap(Self.assistant)
        for (key, value) in data["assignments"] as? [String: Any] ?? [:] {
            guard let value = value as? [String: Any] else { continue }
            let assignment = AIWorkspaceAssignment(projectID: Self.id(value["projectId"]), assistantID: Self.id(value["assistantId"]))
            if !assignment.isEmpty { snapshot.assignments[key.uppercased()] = assignment }
        }
        if let limits = data["limits"] as? [String: Any] {
            let unlimited = limits["unlimited"] as? Bool ?? false
            snapshot.limits = AIWorkspaceLimits(projects: unlimited ? nil : (limits["projects"] as? NSNumber)?.intValue,
                                                assistants: unlimited ? nil : (limits["assistants"] as? NSNumber)?.intValue)
        }
        return snapshot
    }

    func saveProject(_ project: AIWorkspaceProject?, name: String, instructions: String, icon: String) async throws -> AIWorkspaceProject {
        var payload: [String: Any] = ["name": name, "instructions": instructions, "icon": icon]
        if let project { payload["id"] = project.id }
        let data = try await call(["action": "saveProject", "project": payload])
        guard let saved = (data["project"] as? [String: Any]).flatMap(Self.project) else { throw AIWorkspaceServiceError.invalidResponse }
        return saved
    }

    func deleteProject(id: String) async throws {
        _ = try await call(["action": "deleteProject", "id": id])
    }

    func saveAssistant(_ assistant: AIWorkspaceAssistant?, name: String, instructions: String, icon: String,
                       starters: [String]) async throws -> AIWorkspaceAssistant {
        var payload: [String: Any] = ["name": name, "instructions": instructions, "icon": icon, "starters": starters]
        if let assistant { payload["id"] = assistant.id }
        let data = try await call(["action": "saveAssistant", "assistant": payload])
        guard let saved = (data["assistant"] as? [String: Any]).flatMap(Self.assistant) else { throw AIWorkspaceServiceError.invalidResponse }
        return saved
    }

    func deleteAssistant(id: String) async throws {
        _ = try await call(["action": "deleteAssistant", "id": id])
    }

    /// `.none` = unverändert, `.some(nil)` = entfernen.
    func assign(sessionID: UUID, projectID: String??, assistantID: String??) async throws {
        var payload: [String: Any] = ["action": "assignSession", "sessionId": sessionID.uuidString]
        if let projectID { payload["projectId"] = projectID ?? NSNull() }
        if let assistantID { payload["assistantId"] = assistantID ?? NSNull() }
        _ = try await call(payload)
    }

    private func call(_ payload: [String: Any]) async throws -> [String: Any] {
        let isOnline = await MainActor.run { NetworkStatusMonitor.shared.isOnline }
        guard isOnline else { throw AIWorkspaceServiceError.offline }
        do {
            let result = try await functions.httpsCallable("manageAiWorkspace").call(payload)
            try Task.checkCancellation()
            guard let data = result.data as? [String: Any] else { throw AIWorkspaceServiceError.invalidResponse }
            return data
        } catch let error as NSError where error.domain == FunctionsErrorDomain {
            // Grenzen, fehlende Einträge und Eingabefehler bringen eine verständliche Servermeldung mit.
            let code = FunctionsErrorCode(rawValue: error.code)
            if [.resourceExhausted, .invalidArgument, .notFound, .permissionDenied].contains(code) {
                throw AIWorkspaceServiceError.server(error.localizedDescription)
            }
            throw error
        }
    }

    private static func id(_ value: Any?) -> String? {
        guard let value = value as? String, !value.isEmpty else { return nil }
        return value
    }

    private static func project(_ value: [String: Any]) -> AIWorkspaceProject? {
        guard let id = id(value["id"]), let name = value["name"] as? String, !name.isEmpty else { return nil }
        return AIWorkspaceProject(id: id, name: name, instructions: value["instructions"] as? String ?? "",
                                  icon: value["icon"] as? String ?? "folder")
    }

    private static func assistant(_ value: [String: Any]) -> AIWorkspaceAssistant? {
        guard let id = id(value["id"]), let name = value["name"] as? String, !name.isEmpty else { return nil }
        return AIWorkspaceAssistant(id: id, name: name, instructions: value["instructions"] as? String ?? "",
                                    icon: value["icon"] as? String ?? "sparkles",
                                    starters: value["starters"] as? [String] ?? [])
    }
}
