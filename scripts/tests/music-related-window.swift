import Foundation

@main struct MusicRelatedWindowChecks {
    static var assertions = 0
    static func check(_ condition: Bool, _ message: String) { precondition(condition, message); assertions += 1 }
    static func main() throws {
        let data = try Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))
        let fixture = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        check(fixture["schemaVersion"] as? Int == 1, "Fixture version")
        let scenarios = fixture["scenarios"] as! [[String: Any]]
        var transitions = 0
        for scenario in scenarios {
            var state = MusicRelatedVideoWindow()
            for action in scenario["actions"] as! [[String: Any]] {
                let total = action["total"] as! Int
                switch action["kind"] as! String {
                case "toggle": state.toggle(total: total, selectedIndex: action["selectedIndex"] as? Int)
                case "enter": state.enter(total: total, selectedIndex: action["selectedIndex"] as? Int)
                case "move": state.move(to: action["page"] as! Int, total: total)
                case "restore": state = .restore(expanded: action["expanded"] as! Bool, page: action["page"] as! Int)
                case "reconcile": state.reconcile(previous: action["previous"] as! [String], current: action["current"] as! [String])
                case "observe": break
                default: preconditionFailure("Unknown fixture action")
                }
                let expected = action["expected"] as! [String: Any]
                let context = "\(scenario["id"]!) step \(transitions)"
                let range = state.visibleRange(total: total)
                check(state.expanded == expected["expanded"] as! Bool, context + " expanded")
                check(state.currentPage(total: total) == expected["page"] as! Int, context + " page")
                check(state.pageCount(total: total) == expected["pages"] as! Int, context + " pages")
                check([range.lowerBound, range.upperBound] == expected["range"] as! [Int], context + " range")
                check(range.count <= 3 && range.lowerBound >= 0 && range.upperBound <= max(0, total), context + " bounded")
                transitions += 1
            }
        }
        var maximum = MusicRelatedVideoWindow(); maximum.move(to: Int.max, total: Int.max)
        check(maximum.visibleRange(total: Int.max).count <= 3, "Native integer maximum cannot overflow or allocate a giant window")
        check(maximum.visibleRange(total: Int.min).isEmpty, "Native negative count is empty")
        print("MusicRelatedVideoWindow: \(scenarios.count) shared scenarios / \(transitions) transitions / \(assertions) assertions passed. Pure state only.")
    }
}
