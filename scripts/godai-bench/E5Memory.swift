import Foundation

@main struct E5Memory {
    static func main() async {
        let root = URL(fileURLWithPath: CommandLine.arguments[1])
        let ranker = GodaiE5.Resources()
        let fresh = GodaiConversationMemory.Snapshot()
        let history = fresh.advance("Lio lebt in Bern.").advance("Der Geburtsort von Lio ist Essen.")
            .advance("Die Lieblingsfarbe von Lio ist Blau.")
        let q = "Wo lebt Lio momentan?"
        let candidates = history.candidates(q)
        precondition(candidates.count == 3 && fresh.candidates(q).isEmpty)
        let weak = await ranker.rank(root, "Where does Lio currently live?", candidates)
        precondition(weak == nil)
        let hit = await ranker.rank(root, q, candidates)
        print("Swift:", hit ?? "-")
        precondition(hit == "Lio lebt in Bern")
        precondition(history.contextual([], for: q, preferred: hit).last?.0 == hit)
        precondition(history.candidates("Liona?").isEmpty)
        let updated = history.advance("Korrektur: Lio lebt in Bonn.")
        precondition(!updated.candidates(q).contains(hit!))
        precondition(!updated.contextual([], for: q, preferred: hit).contains { $0.0 == hit })
        precondition(!history.advance("Lio lebt in Graz.").candidates(q).contains(hit!))
        let tied = await ranker.rank(root, q, [hit!, hit!])
        precondition(tied == nil)
        let missing = await ranker.rank(root.appendingPathComponent("missing"), q, candidates)
        precondition(missing == nil)
        print("Swift: rank, context, correction, conflict, entity, reset, tie and missing assets OK")
    }
}
