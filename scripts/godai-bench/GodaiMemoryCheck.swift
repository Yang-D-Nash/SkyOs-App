import Foundation

@main
struct GodaiMemoryCheck {
    static func main() throws {
        let data = try String(contentsOfFile: CommandLine.arguments[1], encoding: .utf8)
        let rows = data.split(separator: "\n")
        var failures = 0
        for (i, row) in rows.enumerated() {
            let parts = row.components(separatedBy: "\t")
            let turns = parts.dropFirst(2).map { ($0, "Drehort: Berlin") }
            let actual = GodaiConversationMemory.reply(parts[1], previous: turns) ?? "~"
            if actual.lowercased() != parts[0].lowercased() {
                print("case \(i + 1): \(actual)")
                failures += 1
            }
        }
        print("Swift: \(rows.count - failures)/\(rows.count)")
        let dialog = [("Drehort: Bonn", "OK"), ("Wo drehen wir?", "Bonn"),
                      ("Zimmer: 7", "OK"), ("Korrektur: Drehort: Wien", "Bonn")]
        let context = GodaiConversationMemory.context(dialog)
        precondition(context.map { $0.0 } == ["Zimmer: 7", "Korrektur: Drehort: Wien"])
        precondition(context.allSatisfy { $0.1 == "OK" })
        let conflict = GodaiConversationMemory.context(dialog + [("Drehort: Hamburg", "OK")])
        precondition(conflict.map { $0.0 } == ["Zimmer: 7"])
        precondition(GodaiConversationMemory.context([]).isEmpty)
        let fresh = GodaiConversationMemory.Snapshot()
        let original = fresh.advance("Wir drehen in Hamburg und nehmen den Ton in Kiel auf.")
        var session = original
        for i in 1...25 { session = session.advance("Nebenfrage \(i)?") }
        precondition(session.answer("Wo drehen wir?") == "Hamburg")
        let dispute = session.advance("Drehort: Aachen")
        precondition(dispute.answer("Wo drehen wir?")?.hasPrefix("Widersprüchliche") == true)
        precondition(dispute.filtered([("Drehort: Aachen", "OK")]).isEmpty)
        session = dispute.advance("Wir drehen jetzt in Wien.")
        precondition(session.answer("Wo drehen wir?") == "Wien")
        precondition(session.answer("Wo ist die Tonaufnahme?") == "Kiel")
        for _ in 1...4 { session = session.advance("Pause") }
        precondition(session.answer("Wo ist die Tonaufnahme?") == "Kiel")
        session = session.advance("Pause")
        precondition(session.answer("Wo ist die Tonaufnahme?") == "Unbekannt")
        precondition(session.answer("Wo drehen wir?") == "Wien")
        precondition(original.answer("Wo drehen wir?") == "Hamburg")
        precondition(fresh.answer("Wo drehen wir?") == "Unbekannt")
        let book = fresh.advance("Der Verlag von Meteor ist Nord.").advance("Die Zentrale von Nord ist Bremen.")
            .advance("Der Autor von Meteor ist Sven.").advance("Die Farbe von Meteor ist Grün.")
        let query = "Wo ist die Zentrale des Verlags von Meteor?"
        let facts = book.contextual([], for: query, preferred: "Der Verlag von Meteor ist Nord").map { $0.0 }
        precondition(facts.count == 4 && facts.first == "Die Zentrale von Nord ist Bremen" && facts.last == "Der Verlag von Meteor ist Nord")
        precondition(book.advance("Sven wohnt in Rom.").contextual([], for: query).count == 3)
        precondition(book.advance("Die Zentrale von Nord ist Kiel.").contextual([], for: query).count == 3)
        var graph = fresh.advance("Die Mentorin von Mira ist Lea.").advance("Lea lebt in Bonn.")
        for i in 1...23 { graph = graph.advance("Welche Zahl ist \(i)?") }
        precondition(graph.answer("Wo lebt die Mentorin von Mira?") == "Bonn")
        graph = graph.advance("Lea wohnt jetzt in Wien.")
        let selected = graph.contextual([("Lea lebt in Bonn.", "München")], for: "Schreibe über Mira.")
        precondition(selected.map { $0.0 } == ["Lea wohnt jetzt in Wien", "Die Mentorin von Mira ist Lea"])
        precondition(graph.contextual([], for: "Schreibe über Mirabelle.").isEmpty)
        precondition(fresh.answer("Wo wohnt Lea?") == nil)
        for _ in 1...7 { graph = graph.advance("Pause") }
        precondition(graph.answer("Wo lebt die Mentorin von Mira?") == nil)
        precondition(graph.answer("Wo wohnt Lea?") == "Wien")
        var semantic = fresh.advance("Mara wohnt in Basel.").advance("Der Arbeitsort von Mara ist Graz.")
        for _ in 1...27 { semantic = semantic.advance("Andere Frage?") }
        precondition(semantic.answer("Wo ist Mara daheim?") == "Basel")
        precondition(semantic.answer("Wo ist Mara tätig?") == "Graz")
        semantic = semantic.advance("Mara wohnt nicht mehr in Basel.")
        precondition(semantic.answer("Wo ist Mara daheim?") == "Unbekannt")
        precondition(fresh.answer("Wo ist Mara tätig?") == nil)
        print("Snapshot + Relations + Embeddings OK")
        if failures > 0 { exit(1) }
    }
}
