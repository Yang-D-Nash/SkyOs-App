import Foundation

/// Values are independent of any transport. Only the wire representation uses Foundation nulls.
public enum AIWorkspaceRequest: Equatable, Sendable {
    case list
    case saveProject(id: String?, name: String, instructions: String, icon: String)
    case deleteProject(id: String)
    case saveAssistant(id: String?, name: String, instructions: String, icon: String, starters: [String])
    case deleteAssistant(id: String)
    /// nil: omit (unchanged); .some(nil): clear; .some(.some(id)): set.
    case assignSession(sessionID: UUID, projectID: String??, assistantID: String??)

    public var payload: [String: Any] {
        switch self {
        case .list:
            return ["action": "list"]
        case let .saveProject(id, name, instructions, icon):
            var project: [String: Any] = ["name": name, "instructions": instructions, "icon": icon]
            if let id { project["id"] = id }
            return ["action": "saveProject", "project": project]
        case let .deleteProject(id):
            return ["action": "deleteProject", "id": id]
        case let .saveAssistant(id, name, instructions, icon, starters):
            var assistant: [String: Any] = ["name": name, "instructions": instructions,
                                            "icon": icon, "starters": starters]
            if let id { assistant["id"] = id }
            return ["action": "saveAssistant", "assistant": assistant]
        case let .deleteAssistant(id):
            return ["action": "deleteAssistant", "id": id]
        case let .assignSession(sessionID, projectID, assistantID):
            var fields: [String: Any] = ["action": "assignSession", "sessionId": sessionID.uuidString]
            if let projectID { fields["projectId"] = projectID ?? NSNull() }
            if let assistantID { fields["assistantId"] = assistantID ?? NSNull() }
            return fields
        }
    }
}

extension AIWorkspaceSelection {
    /// Chat requests omit missing references, unlike explicit assignment removals.
    public func addingFields(to base: [String: String]) -> [String: String] {
        var request = base
        request["sessionId"] = sessionID.uuidString
        request["projectId"] = projectID
        request["assistantId"] = assistantID
        return request
    }
}
