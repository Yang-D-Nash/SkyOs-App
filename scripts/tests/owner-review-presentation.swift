import Foundation

private struct Fixture: Decodable {
    struct Record: Decodable { let id: String; let values: [String: String]; let mode: Bool? }
    struct Search: Decodable { let query: String; let environment: String; let projectOutbox: Bool; let ids: [String] }
    let records: [Record]
    let searches: [Search]
    let outboxTokens: [String: String]
    let reasonTokens: [String: String]
}

@main struct OwnerReviewChecks {
    static func main() throws {
        let fixture = try JSONDecoder().decode(Fixture.self, from: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1])))
        let records = fixture.records.map { OwnerReviewRecord(id: $0.id, values: $0.values, mode: $0.mode) }
        var assertions = 0
        func check(_ value: Bool) { precondition(value); assertions += 1 }
        for vector in fixture.searches {
            check(records.filter { $0.matches(query: vector.query, environment: vector.environment, projectOutbox: vector.projectOutbox) }.map(\.id) == vector.ids)
        }
        for (status, expected) in fixture.outboxTokens { check(OwnerReviewRecord(id: "f", values: ["status": status], mode: nil).outboxToken == expected) }
        for (reason, expected) in fixture.reasonTokens { check(OwnerReviewRecord(id: "f", values: ["reason": reason], mode: nil).reasonToken == expected) }
        check(records.last?.text("status") == nil); check(records.last?.text("eventType") == nil)
        for total in [-10, 0, 1, 6, 7, 13, Int(Int32.max)] {
            for target in [-10, 0, 1, 2, Int(Int32.max)] {
                var window = OwnerReviewWindow(); window.move(target, total: total)
                let range = window.visibleRange(total)
                check(window.page >= 0 && window.page < window.pageCount(total))
                check(range.lowerBound >= 0 && range.upperBound <= max(0, total))
                check(range.count <= 6 && range.count >= 0)
                check(total <= 0 || !range.isEmpty)
            }
        }
        var window = OwnerReviewWindow()
        window.toggle("live"); window.toggle("outbox"); window.move(2, total: 13)
        // Filtering resets viewport but retains disclosure for still-loaded records.
        window.move(0, total: 1)
        check(window.expanded == ["live", "outbox"] && window.page == 0)
        window.reconcile(loadedIDs: ["live", "outbox"], filteredCount: 1)
        check(window.expanded == ["live", "outbox"])
        window.reconcile(loadedIDs: ["outbox"], filteredCount: 0)
        check(window.expanded == ["outbox"] && window.visibleRange(0).isEmpty)
        window.toggle("outbox"); window.toggle("")
        check(window.expanded.isEmpty)
        check(OwnerReviewWindow().expanded.isEmpty && OwnerReviewWindow().page == 0)
        print("Owner review: \(fixture.searches.count) shared search cases, \(assertions) assertions passed; fictional local values only.")
    }
}
