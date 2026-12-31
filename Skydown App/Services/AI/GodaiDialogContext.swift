import Foundation
import GodaiSDK

/// One private dialog. Retain only SDK evidence or two bounded calculator results.
struct GodaiDialogContext: Sendable {
    private enum Topic: Sendable { case capital, element, other }
    private var topic: Topic = .other
    private var fact: Godai.Answer?
    private var numbers: [String] = []

    nonisolated init() {}

    nonisolated mutating func route(_ input: String) -> GodaiRouter.Decision {
        let q = input.split(whereSeparator: { $0.isWhitespace }).joined(separator: " ").lowercased()
        let body = q.hasSuffix("?") ? String(q.dropLast()) : q
        if numbers.count < 2 && (body.hasPrefix("und das vorletzte ergebnis ") || body.hasPrefix("and the previous result ")) {
            self = GodaiDialogContext()
            return .abstain(.ok, .insufficient)
        }
        if ["quelle", "welche quelle", "woher weißt du das", "source", "which source", "what's your source", "woher hast du das"].contains(body) {
            if let fact { return .fact(fact) }
            self = GodaiDialogContext()
            return .abstain(.noMatch, .insufficient)
        }
        let query = expand(body) ?? input
        let decision = GodaiRouter.route(query)
        switch decision {
        case .fact(let answer):
            let text = query.lowercased()
            topic = text.contains("hauptstadt") || text.contains("capital") ? .capital :
                text.contains("symbol") ? .element : .other
            fact = answer
            numbers = []
        case .rule(let answer) where answer.evidence == .calculated &&
                (1...9).contains(answer.text.utf8.count) && answer.text.utf8.allSatisfy({ (48...57).contains($0) }):
            fact = nil
            topic = .other
            numbers = Array(numbers.suffix(1)) + [answer.text]
        default:
            self = GodaiDialogContext()
            if case .standard = decision, query != input { return .abstain(.ok, .insufficient) }
        }
        return decision
    }

    nonisolated private func expand(_ body: String) -> String? {
        let de = body.hasPrefix("und ")
        guard de || body.hasPrefix("and ") else { return nil }
        var rest = String(body.dropFirst(4))
        if !numbers.isEmpty {
            let marker = de ? "das vorletzte ergebnis " : "the previous result "
            let prior = rest.hasPrefix(marker)
            if prior { rest.removeFirst(marker.count) }
            let ops = de ? ["mal ", "geteilt durch ", "× ", "* ", "/ ", "÷ "] :
                ["times ", "divided by ", "× ", "* ", "/ ", "÷ "]
            guard let op = ops.first(where: { rest.hasPrefix($0) }) else { return nil }
            let digits = rest.dropFirst(op.count).utf8
            guard (1...9).contains(digits.count), digits.allSatisfy({ (48...57).contains($0) }) else { return nil }
            guard !prior || numbers.count == 2 else { return nil }
            return (de ? "Was ist " : "What is ") + numbers[numbers.count - (prior ? 2 : 1)] + " " + rest + "?"
        }
        guard topic != .other else { return nil }
        let prefix = topic == .capital ? (de ? "von " : "of ") : (de ? "für " : "for ")
        if rest.hasPrefix(prefix) { rest.removeFirst(prefix.count) }
        guard !rest.isEmpty, rest.count <= 60, rest.allSatisfy({ $0.isLetter || "-' ".contains($0) }),
              !rest.contains(" ") || body.dropFirst(4).hasPrefix(prefix) else { return nil }
        let start = topic == .capital ? (de ? "hauptstadt von " : "capital of ") :
            (de ? "elementsymbol von " : "element symbol for ")
        return start + rest + "?"
    }
}
