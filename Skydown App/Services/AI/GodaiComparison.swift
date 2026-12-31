import Foundation
import GodaiSDK

/// Closed grammar, not a general language parser. Only SDK compare may decide.
enum GodaiComparison {
    private static let relations = [
        ["größer", "kleiner"], ["älter", "jünger"], ["schneller", "langsamer"],
        ["früher", "später"], ["teurer", "günstiger"], ["höher", "niedriger"],
        ["larger", "smaller"], ["older", "younger"], ["faster", "slower"],
        ["earlier", "later"], ["more expensive", "cheaper"], ["higher", "lower"]
    ]

    nonisolated static func answer(_ input: String) -> String? {
        guard input.utf8.count <= 2048, input.contains("."), input.hasSuffix("?") else { return nil }
        let parts = input.dropLast().split(separator: ".", omittingEmptySubsequences: false)
        guard parts.count >= 2 else { return nil }
        func words(_ part: Substring) -> [String] {
            part.split(whereSeparator: { $0.isWhitespace }).map(String.init)
        }
        let question = words(parts[parts.count - 1])
        guard question.count == 5 || question.count == 6 else { return nil }
        let de = question[0].lowercased() == "ist"
        let verb = de ? "ist" : "is"
        let link = de ? "als" : "than"
        let first = words(parts[0])
        guard first.count >= 2, first[1].lowercased() == verb else { return nil }
        guard question[0].lowercased() == verb, question[question.count - 2].lowercased() == link else { return nil }
        let relation = question[2..<(question.count - 2)].joined(separator: " ").lowercased()
        guard let axis = relations.firstIndex(where: { $0.contains(relation) }), (axis < 6) == de else { return nil }
        let unknown = de ? "Das lässt sich aus diesen Angaben nicht ableiten." : "That doesn't follow from the information given."
        let unavailable = de ? "Diesen Vergleich kann ich gerade nicht prüfen." : "I can't verify this comparison right now."
        guard parts.count <= 17 else { return unavailable }
        var names: [String] = []
        func label(_ name: String) -> String? {
            guard (1...32).contains(name.utf8.count), name.first?.isLetter == true,
                  name.allSatisfy({ $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "_") }) else { return nil }
            if let index = names.firstIndex(of: name) { return "v\(index)" }
            guard names.count < 32, !names.contains(where: { $0.lowercased() == name.lowercased() }) else { return nil }
            names.append(name)
            return "v\(names.count - 1)"
        }
        func edge(_ tokens: [String], asking: Bool) -> String? {
            let n = tokens.count
            guard (5...6).contains(n), tokens[asking ? 0 : 1].lowercased() == verb,
                  tokens[n - 2].lowercased() == link,
                  let a = label(tokens[asking ? 1 : 0]), let b = label(tokens[n - 1]) else { return nil }
            let term = tokens[2..<(n - 2)].joined(separator: " ").lowercased()
            guard let direction = relations[axis].firstIndex(of: term) else { return nil }
            return a + (direction == 0 ? ">" : "<") + b
        }
        var edges: [String] = []
        for part in parts.dropLast() {
            guard let value = edge(words(part), asking: false) else { return unknown }
            edges.append(value)
        }
        guard let query = edge(question, asking: true) else { return unknown }
        let result = Godai.resolve(edges.joined(separator: ",") + "." + query + "?", tools: [.compare])
        if result.evidence == .contradiction || result.status == .conflict {
            return de ? "Die Angaben widersprechen sich." : "The statements contradict each other."
        }
        if result.evidence == .insufficient { return unknown }
        guard result.status == .ok, result.evidence == .derived else { return unavailable }
        let statement = ([question[1], verb] + Array(question.dropFirst(2))).joined(separator: " ")
        switch result.text {
        case "yes": return (de ? "Ja. " : "Yes. ") + statement + "."
        case "no": return de ? "Nein. Das widerspricht der angegebenen Reihenfolge." : "No. That contradicts the given order."
        default: return unknown
        }
    }
}
