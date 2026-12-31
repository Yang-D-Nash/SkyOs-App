import Foundation

/// Decodes the workspace wire format. Malformed entries are skipped in lists;
/// a malformed save result is reported to the calling adapter as nil.
public enum AIWorkspaceCodec {
    public static func snapshot(from data: [String: Any]) -> AIWorkspaceSnapshot {
        var snapshot = AIWorkspaceSnapshot()
        snapshot.projects = (data["projects"] as? [[String: Any]] ?? []).compactMap(project)
        snapshot.assistants = (data["assistants"] as? [[String: Any]] ?? []).compactMap(assistant)
        for (key, value) in data["assignments"] as? [String: Any] ?? [:] {
            guard let value = value as? [String: Any] else { continue }
            let assignment = AIWorkspaceAssignment(projectID: id(value["projectId"]), assistantID: id(value["assistantId"]))
            if !assignment.isEmpty { snapshot.assignments[key.uppercased()] = assignment }
        }
        if let limits = data["limits"] as? [String: Any] {
            let unlimited = limits["unlimited"] as? Bool ?? false
            snapshot.limits = AIWorkspaceLimits(projects: unlimited ? nil : (limits["projects"] as? NSNumber)?.intValue,
                                                assistants: unlimited ? nil : (limits["assistants"] as? NSNumber)?.intValue)
        }
        return snapshot
    }

    public static func savedProject(from data: [String: Any]) -> AIWorkspaceProject? {
        (data["project"] as? [String: Any]).flatMap(project)
    }

    public static func savedAssistant(from data: [String: Any]) -> AIWorkspaceAssistant? {
        (data["assistant"] as? [String: Any]).flatMap(assistant)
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
