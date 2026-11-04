import Foundation

private struct Fixture: Decodable {
    let schemaVersion: Int
    let scenarios: [Scenario]
}
private struct Scenario: Decodable {
    let id: String
    let contextID: String
    let defaultTotal: Int
    let actions: [Action]
}
private struct Action: Decodable {
    let kind: String
    let contextID: String?
    let pane: String?
    let paneRaw: String?
    let restoredLimit: Int?
    let total: Int?
    let expected: Expected
}
private struct Expected: Decodable {
    let contextID: String
    let pane: String
    let trackLimit: Int
    let visibleCount: Int
}

@main private struct ArtistCatalogWorkspaceChecks {
    private static var assertions = 0
    private static func check(_ value: @autoclosure () -> Bool, _ context: String) {
        precondition(value(), context)
        assertions += 1
    }

    static func main() throws {
        let fixturePath = CommandLine.arguments.dropFirst().first
            ?? "scripts/tests/fixtures/artist-catalog-workspace.json"
        let data = try Data(contentsOf: URL(fileURLWithPath: fixturePath))
        let fixture = try JSONDecoder().decode(Fixture.self, from: data)
        check(fixture.schemaVersion == 1, "Fixture schema")
        check(fixture.scenarios.count == 7, "Both native runners require all seven common scenarios")
        var transitions = 0
        for scenario in fixture.scenarios {
            var state = ArtistCatalogWorkspaceState(contextID: scenario.contextID)
            for (index, action) in scenario.actions.enumerated() {
                let context = "\(scenario.id)/\(index)/\(action.kind)"
                switch action.kind {
                case "observe": break // Empty/error/loading belongs to the caller, never to this state.
                case "enter": state.enter(contextID: action.contextID!)
                case "select": state.select(ArtistCatalogPane(rawValue: action.pane!)!)
                case "more": state.showMore(total: action.total!)
                case "fewer": state.showFewer()
                case "restore": state = .restore(contextID: action.contextID!, paneRaw: action.paneRaw,
                    trackLimit: action.restoredLimit)
                default: preconditionFailure("Unknown fixture operation: " + action.kind)
                }
                check(state.contextID == action.expected.contextID, context + "/context")
                check(state.pane.rawValue == action.expected.pane, context + "/pane")
                check(state.trackLimit == action.expected.trackLimit, context + "/retained-limit")
                check(state.visibleTrackCount(total: action.total ?? scenario.defaultTotal) == action.expected.visibleCount,
                    context + "/visible-count")
                transitions += 1
            }
        }
        check(transitions == 41, "Both native runners require all 41 common transitions")
        nativeIntegerBoundaries()
        restorationAndValueSemantics()
        let finalData = try Data(contentsOf: URL(fileURLWithPath: fixturePath))
        check(finalData == data, "Fixture remains unchanged")
        print("PASS: production ArtistCatalogWorkspaceState, 7 shared scenarios / \(transitions) transitions / \(assertions) assertions. Memory only; no UI, persistence, player, server or account execution.")
    }

    private static func nativeIntegerBoundaries() {
        var state = ArtistCatalogWorkspaceState.restore(contextID: "native-boundary", paneRaw: "videos", trackLimit: Int.max - 2)
        state.showMore(total: Int.max)
        check(state.trackLimit == Int.max, "Native Int addition saturates, never wraps")
        state.showMore(total: Int.max)
        check(state.trackLimit == Int.max, "Native max is stable")
        check(state.visibleTrackCount(total: Int.min) == 0, "Negative native total is safely invisible")
        state.showMore(total: Int.min)
        check(state.trackLimit == Int.max, "Negative total cannot destroy the retained window")
        state.showFewer()
        check(state.trackLimit == 4 && state.pane == .videos, "Fewer changes only the window")
    }

    private static func restorationAndValueSemantics() {
        for raw in [nil, "songs", "videos", "unknown", "Videos"] as [String?] {
            for limit in [nil, Int.min, -1, 0, 3, 4, 10, Int.max] as [Int?] {
                let state = ArtistCatalogWorkspaceState.restore(contextID: "opaque:stable/page", paneRaw: raw, trackLimit: limit)
                check(state.pane == (raw == "videos" ? .videos : .songs), "Unknown restored pane falls back to Songs")
                check(state.trackLimit == (limit.flatMap { $0 >= 4 ? $0 : nil } ?? 4), "Restored window validates its lower bound")
                check(state.contextID == "opaque:stable/page", "Opaque stable identity is not normalized")
            }
        }
        let original = ArtistCatalogWorkspaceState(contextID: "artist-A")
        var changed = original
        changed.select(.videos); changed.showMore(total: 20)
        check(original.pane == .songs && original.trackLimit == 4, "Presentation state has value semantics")
        let before = changed
        changed.select(.videos); changed.enter(contextID: "artist-A")
        check(changed == before, "Repeated same-pane/same-context entry is idempotent")
    }
}
