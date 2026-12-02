import Foundation

/// Editor eligibility only. Canonical roles, paid entitlements and budgets remain server-owned.
enum ManagedAccountEditorInput {
    enum Issue { case required, wholeNumber, range }
    static func limit(_ raw: String) -> Int? {
        let text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, text.utf8.allSatisfy({ (48...57).contains($0) }),
              let value = Int(text), (1...100_000).contains(value) else { return nil }
        return value
    }
    static func issue(_ raw: String) -> Issue? {
        let text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.isEmpty { return .required }
        if !text.utf8.allSatisfy({ (48...57).contains($0) }) { return .wholeNumber }
        return limit(text) == nil ? .range : nil
    }
    static func valid(_ text: String, _ visual: String, _ agent: String) -> Bool {
        [text, visual, agent].allSatisfy { limit($0) != nil }
    }
    static func revisionMatches(opening: Int?, current: Int?) -> Bool {
        (opening ?? 0) >= 0 && (opening ?? 0) == (current ?? 0)
    }
    static func planChoices(role: String) -> [String] {
        switch role {
        case "owner": return ["owner_unlimited"]
        case "admin": return ["internal_team", "free", "creator", "studio"]
        case "subadmin": return ["creator", "studio"]
        case "user": return ["free", "creator", "studio"]
        default: return ["free"]
        }
    }
    static func plan(role: String, selected: String) -> String {
        let choices = planChoices(role: role)
        return choices.contains(selected) ? selected : choices[0]
    }
}
