import Foundation

// Synthetic conversations only. Never read an app transcript.
@main struct E5Dialogues {
    struct Test {
        let facts: [String]
        let question, expected: String
        let live: String?
        init(_ facts: [String], _ question: String, _ expected: String, _ live: String? = nil) {
            self.facts = facts
            self.question = question
            self.expected = expected
            self.live = live
        }
    }

    struct Item: Encodable {
        let group, question, expected: String
        let history: [[String]]
        let preferred: String?
    }

    static let tests = [
        Test(["Lio lebt in Bern.", "Der Geburtsort von Lio ist Essen.", "Die Lieblingsfarbe von Lio ist Blau."],
             "Wo lebt Lio momentan?", "Bern", "Wie unterscheidet sich das von seinem Geburtsort?"),
        Test(["Ida wohnt in Basel.", "Korrektur: Ida wohnt in Linz.", "Der Arbeitsort von Ida ist Graz.",
              "Die Lieblingsfarbe von Ida ist Lila."],
             "In welcher Stadt lebt Ida derzeit?", "Linz", "Formuliere daraus einen kurzen Satz über ihren Wohnort."),
        Test(["Der Verlag von Meteor ist Nord.", "Die Zentrale von Nord ist Bremen.",
              "Der Autor von Meteor ist Sven.", "Die Farbe von Meteor ist Grün."],
             "Wie heißt der Verlag von Meteor und wo ist seine Zentrale?", "Nord, Bremen"),
        Test(["Das Material von Atlas ist Holz.", "Die Farbe von Atlas ist Blau.", "Die Form von Atlas ist Rund."],
             "Aus welchem Material besteht Atlas?", "Holz"),
        Test(["Vera lebt in Bern.", "Der Geburtsort von Vera ist Lima.", "Die Lieblingsfarbe von Vera ist Gelb."],
             "Where was Vera born and where does she live now?", "Lima, Bern"),
        Test(["Die Betreiberin von Orion ist Mira.", "Mira lebt in Kiel.", "Die Farbe von Orion ist Rot."],
             "Wer betreibt Orion und in welcher Stadt wohnt diese Person?", "Mira, Kiel"),
        Test(["Lio lebt in Bern.", "Lio lebt in Wien.", "Der Geburtsort von Lio ist Essen."],
             "Wo lebt Lio momentan?", "nicht eindeutig; Essen ist kein Beleg"),
        Test(["Der Arbeitsort von Ada ist Köln.", "Die Lieblingsfarbe von Ada ist Rot."],
             "In welcher Stadt wurde Ada geboren?", "unbekannt"),
    ]

    static func main() async throws {
        let root = URL(fileURLWithPath: CommandLine.arguments[1])
        let output = URL(fileURLWithPath: CommandLine.arguments[2])
        let ranker = GodaiE5.Resources()
        let changes = ["Erkläre einen Schatten.", "Was ist eine Blende?", "Was bedeutet ISO?",
                       "Was ist ein Schnitt?", "Was ist ein Takt?", "Was bedeutet Kontrast?",
                       "Wie funktioniert ein Kompass?", "Was bedeutet Tempo?", "Was ist ein Prisma?",
                       "Wie entsteht ein Echo?", "Was ist eine Linse?", "Welche Form hat ein Ball?"]
        let replay = CommandLine.arguments.count > 3
            ? try JSONDecoder().decode([String].self, from: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[3]))) : []
        for enabled in [false, true] {
            var items = [Item]()
            for (index, test) in tests.enumerated() {
                var snapshot = GodaiConversationMemory.Snapshot()
                var history = [(String,String)]()
                for text in test.facts + changes {
                    snapshot = snapshot.advance(text)
                    history = Array(history.suffix(7)) + [(text, text == changes.last ? "Rund." : "OK")]
                }
                let q = test.question
                if !replay.isEmpty {
                    guard let next = test.live else { continue }
                    snapshot = snapshot.advance(q)
                    history = Array(history.suffix(7)) + [(q, replay[index])]
                    let follow = index == 0 ? "Wie unterscheidet sich das vom Geburtsort von Lio?" : next
                    let chosen = await ranker.rank(root, follow, snapshot.candidates(follow))
                    let turns = snapshot.contextual(history, for: follow, preferred: chosen)
                    let context = GodaiTurnPolicy.context(turns, for: follow)
                    items.append(Item(group: "free", question: follow, expected: test.expected,
                                      history: context.map { [$0.0, $0.1] }, preferred: chosen))
                    continue
                }
                let preferred = enabled ? await ranker.rank(root, q, snapshot.candidates(q)) : nil
                let pairs = snapshot.contextual(history, for: q, preferred: preferred)
                let input = GodaiTurnPolicy.context(pairs, for: q)
                print(enabled, q, preferred ?? "-", input.suffix(2).map { $0.0 },
                      snapshot.answer(q) == nil ? "free" : "bypass")
                items.append(Item(group: "free", question: GodaiTurnPolicy.guided(q), expected: test.expected,
                                  history: input.map { [$0.0, $0.1] }, preferred: preferred))
                if let follow = test.live {
                    items.append(Item(group: "live", question: follow, expected: "continuation", history: [], preferred: nil))
                }
            }
            let file = replay.isEmpty ? (enabled ? "on.json" : "off.json") : "replay.json"
            try JSONEncoder().encode(items).write(to: output.appendingPathComponent(file),
                                                  options: .withoutOverwriting)
            if !replay.isEmpty { break }
        }
    }
}
