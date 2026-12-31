import Foundation

@main struct Evidence {
    static func main() throws {
        let data = try String(contentsOfFile: CommandLine.arguments[1], encoding: .utf8)
        var wrong = 0
        for line in data.split(separator: "\n") {
            let row = line.components(separatedBy: "\t")
            let turns = row.dropFirst(2)
            let memory = turns.reduce(GodaiConversationMemory.Snapshot()) { $0.advance($1) }
            let answer = memory.checked(row[1], turns.last) ?? "~"
            print(answer)
            if !answer.contains(row[0]) { wrong += 1 }
        }
        let current = GodaiConversationMemory.Snapshot().advance("Ida wohnt in Linz.")
        let context = current.filtered([("In welcher Stadt lebt Ida derzeit?", "Graz.")])
        precondition(context.isEmpty)
        if wrong > 0 { exit(1) }
    }
}
