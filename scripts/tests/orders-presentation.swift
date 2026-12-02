import Foundation

@main struct OrdersPresentationChecks {
    static var checks = 0
    static func check(_ value: Bool, _ message: String) { precondition(value, message); checks += 1 }
    static func ids(_ raw: Any) -> [String?] { (raw as! [Any]).map { $0 as? String } }
    static func main() throws {
        let fixture = try JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))) as! [String: Any]
        check(fixture["schemaVersion"] as? Int == 1, "Fixture schema")
        let scenarios = fixture["scenarios"] as! [[String: Any]]
        var transitions = 0
        for scenario in scenarios {
            var state = OrdersPresentationState(), source = ids(scenario["ids"]!)
            for action in scenario["actions"] as! [[String: Any]] {
                var focused: Int?
                switch action["kind"] as! String {
                case "observe": break
                case "move": state.move(to: action["page"] as! Int, total: source.count)
                case "toggle": state.toggle(key: action["key"] as! String)
                case "focus": focused = state.focus(id: action["target"] as? String, ids: source)
                case "reconcile": source = ids(action["ids"]!); state.reconcile(ids: source)
                case "fresh": source = ids(action["ids"]!); state = OrdersPresentationState()
                default: preconditionFailure("Unknown action")
                }
                let e = action["expected"] as! [String: Any]
                let label = "\(scenario["id"]!) / \(transitions)"
                let range = state.visibleRange(total: source.count)
                check(state.currentPage(total: source.count) == e["page"] as! Int, label + " page")
                check(state.pageCount(total: source.count) == e["pages"] as! Int, label + " pages")
                check([range.lowerBound, range.upperBound] == e["range"] as! [Int], label + " range")
                check(state.expanded.sorted() == e["expanded"] as! [String], label + " details")
                check(focused == e["focused"] as? Int, label + " exact focus")
                let keys = OrdersPresentationState.entryKeys(ids: source)
                check(keys == e["keys"] as! [String], label + " row keys")
                check(Set(keys).count == keys.count && range.count <= 6, label + " bounded unique rows")
                transitions += 1
            }
        }
        var limits = OrdersPresentationState(); limits.move(to: Int.max, total: Int.max)
        check(limits.visibleRange(total: Int.max).count <= 6, "Integer maximum bounded")
        check(limits.visibleRange(total: Int.min).isEmpty, "Negative total empty")
        print("OrdersPresentationState: \(scenarios.count) shared scenarios / \(transitions) transitions / \(checks) assertions passed. Pure viewport only.")
    }
}
