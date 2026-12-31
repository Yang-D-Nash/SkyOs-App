import Foundation

/// One account's workspace. The caller owns account changes and asynchronous lifetimes.
public struct AIWorkspaceSnapshot: Equatable, Sendable {
    public var projects: [AIWorkspaceProject]
    public var assistants: [AIWorkspaceAssistant]
    /// Session UUIDs are uppercase. Project and assistant IDs remain case-sensitive.
    public var assignments: [String: AIWorkspaceAssignment]
    public var limits: AIWorkspaceLimits

    public init(projects: [AIWorkspaceProject] = [], assistants: [AIWorkspaceAssistant] = [],
                assignments: [String: AIWorkspaceAssignment] = [:], limits: AIWorkspaceLimits = .free) {
        self.projects = projects
        self.assistants = assistants
        self.assignments = assignments
        self.limits = limits
    }

    public var canCreateProject: Bool { limits.projects.map { projects.count < $0 } ?? true }
    public var canCreateAssistant: Bool { limits.assistants.map { assistants.count < $0 } ?? true }

    public func assignment(for sessionID: UUID?) -> AIWorkspaceAssignment? {
        guard let sessionID else { return nil }
        return assignments[sessionID.uuidString.uppercased()]
    }

    public func project(for sessionID: UUID?) -> AIWorkspaceProject? {
        guard let id = assignment(for: sessionID)?.projectID else { return nil }
        return projects.first { $0.id == id }
    }

    public func assistant(for sessionID: UUID?) -> AIWorkspaceAssistant? {
        guard let id = assignment(for: sessionID)?.assistantID else { return nil }
        return assistants.first { $0.id == id }
    }

    /// Do not forward references to projects or assistants missing from this workspace.
    public func selection(for sessionID: UUID) -> AIWorkspaceSelection? {
        let project = project(for: sessionID), assistant = assistant(for: sessionID)
        guard project != nil || assistant != nil else { return nil }
        return AIWorkspaceSelection(sessionID: sessionID, projectID: project?.id, assistantID: assistant?.id)
    }

    /// Keep a new session's local choice until the first message records it on the server.
    public mutating func preserveMissingAssignments(from previous: AIWorkspaceSnapshot) {
        assignments.merge(previous.assignments) { server, _ in server }
    }

    public mutating func setAssignment(_ assignment: AIWorkspaceAssignment?, for sessionID: UUID) {
        assignments[sessionID.uuidString.uppercased()] = assignment?.isEmpty == true ? nil : assignment
    }

    public mutating func move(sessionID: UUID, toProject projectID: String?) {
        var next = assignment(for: sessionID) ?? AIWorkspaceAssignment()
        next.projectID = projectID
        setAssignment(next, for: sessionID)
    }

    public mutating func upsert(_ project: AIWorkspaceProject) {
        if let index = projects.firstIndex(where: { $0.id == project.id }) { projects[index] = project }
        else { projects.insert(project, at: 0) }
    }

    public mutating func upsert(_ assistant: AIWorkspaceAssistant) {
        if let index = assistants.firstIndex(where: { $0.id == assistant.id }) { assistants[index] = assistant }
        else { assistants.insert(assistant, at: 0) }
    }

    public mutating func removeProject(id: String) {
        projects.removeAll { $0.id == id }
        clearReferences(to: id, at: \.projectID)
    }

    public mutating func removeAssistant(id: String) {
        assistants.removeAll { $0.id == id }
        clearReferences(to: id, at: \.assistantID)
    }

    private mutating func clearReferences(to id: String, at field: WritableKeyPath<AIWorkspaceAssignment, String?>) {
        for (key, value) in assignments where value[keyPath: field] == id {
            var next = value
            next[keyPath: field] = nil
            assignments[key] = next.isEmpty ? nil : next
        }
    }
}
