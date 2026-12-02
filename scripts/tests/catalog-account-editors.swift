import Foundation

private struct Fixture: Decodable {
    struct Limit: Decodable { let raw: String; let value: Int?; let issue: String? }
    struct Image: Decodable { let id: String; let token: String; let url: String; let currentId: String; let currentToken: String; let currentURL: String; let accepted: Bool }
    let limits: [Limit]
    let plans: [String: [String]]
    let images: [Image]
}
@main struct CatalogAccountChecks {
    static func main() throws {
        let fixture = try JSONDecoder().decode(Fixture.self, from: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1])))
        var assertions = 0
        func check(_ result: Bool) { precondition(result); assertions += 1 }
        for vector in fixture.limits {
            check(ManagedAccountEditorInput.limit(vector.raw) == vector.value)
            let issue: String? = ManagedAccountEditorInput.issue(vector.raw).map { issue in
                switch issue { case .required: return "required"; case .wholeNumber: return "wholeNumber"; case .range: return "range" }
            }
            check(issue == vector.issue)
            check(ManagedAccountEditorInput.valid(vector.raw, "1", "2") == (vector.value != nil))
            check(ManagedAccountEditorInput.valid("1", vector.raw, "2") == (vector.value != nil))
            check(ManagedAccountEditorInput.valid("1", "2", vector.raw) == (vector.value != nil))
        }
        for (role, choices) in fixture.plans {
            check(ManagedAccountEditorInput.planChoices(role: role) == choices)
            for selected in ["owner_unlimited", "internal_team", "free", "creator", "studio", "", "future"] {
                check(ManagedAccountEditorInput.plan(role: role, selected: selected) == (choices.contains(selected) ? selected : choices[0]))
            }
        }
        for vector in fixture.images {
            let checkpoint = CatalogImageDraftCheckpoint(attempt: .init(id: vector.id, token: vector.token), originalURL: vector.url)
            check(checkpoint.canApply(to: .init(id: vector.currentId, token: vector.currentToken), imageURL: vector.currentURL) == vector.accepted)
        }
        let revisions: [Int?] = [nil, -1, 0, 1, 2]
        for opening in revisions {
            for current in revisions {
                check(ManagedAccountEditorInput.revisionMatches(opening: opening, current: current) == ((opening ?? 0) >= 0 && (opening ?? 0) == (current ?? 0)))
            }
        }
        print("Catalog/account editors: \(assertions) assertions passed; shared limit/plan/upload vectors, no SDK or network.")
    }
}
