import Foundation

public struct AIWorkspaceProject: Identifiable, Hashable, Sendable {
    public let id: String
    public var name: String
    public var instructions: String
    public var icon: String

    public init(id: String, name: String, instructions: String = "", icon: String = "folder") {
        self.id = id
        self.name = name
        self.instructions = instructions
        self.icon = icon
    }
}

public struct AIWorkspaceAssistant: Identifiable, Hashable, Sendable {
    public let id: String
    public var name: String
    public var instructions: String
    public var icon: String
    public var starters: [String]

    public init(id: String, name: String, instructions: String = "", icon: String = "sparkles",
                starters: [String] = []) {
        self.id = id
        self.name = name
        self.instructions = instructions
        self.icon = icon
        self.starters = starters
    }
}

public struct AIWorkspaceAssignment: Equatable, Sendable {
    public var projectID: String?
    public var assistantID: String?
    public var isEmpty: Bool { projectID == nil && assistantID == nil }

    public init(projectID: String? = nil, assistantID: String? = nil) {
        self.projectID = projectID
        self.assistantID = assistantID
    }
}

/// A chat sends references only. The server resolves the instructions for the signed-in account.
public struct AIWorkspaceSelection: Equatable, Sendable {
    public var sessionID: UUID
    public var projectID: String?
    public var assistantID: String?

    public init(sessionID: UUID, projectID: String? = nil, assistantID: String? = nil) {
        self.sessionID = sessionID
        self.projectID = projectID
        self.assistantID = assistantID
    }
}

/// Display limits for workspace creation. A nil limit is unlimited; the server authorizes writes.
public struct AIWorkspaceLimits: Equatable, Sendable {
    public var projects: Int?
    public var assistants: Int?
    public static let free = AIWorkspaceLimits(projects: 3, assistants: 1)

    public init(projects: Int? = nil, assistants: Int? = nil) {
        self.projects = projects
        self.assistants = assistants
    }
}

public enum AIWorkspaceLimitsCatalog {
    public static let instructionsMax = 4000
    public static let nameMax = 60
    public static let starterMax = 120
    public static let startersMax = 4
    public static let icons = ["sparkles", "folder", "music", "mic", "pen", "lightbulb", "megaphone", "calendar",
                               "chart", "heart", "star", "camera", "book", "rocket", "flame", "globe"]
}

public protocol AIWorkspaceServicing {
    func load() async throws -> AIWorkspaceSnapshot
    func saveProject(_ project: AIWorkspaceProject?, name: String, instructions: String, icon: String) async throws -> AIWorkspaceProject
    func deleteProject(id: String) async throws
    func saveAssistant(_ assistant: AIWorkspaceAssistant?, name: String, instructions: String, icon: String,
                       starters: [String]) async throws -> AIWorkspaceAssistant
    func deleteAssistant(id: String) async throws
    /// Outer nil preserves the field; .some(nil) removes it.
    func assign(sessionID: UUID, projectID: String??, assistantID: String??) async throws
}
