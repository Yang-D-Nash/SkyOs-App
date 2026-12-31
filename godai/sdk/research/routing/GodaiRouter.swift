import Foundation
import GodaiSDK

/// Optional, stateless companion for RC.1. Only .standard permits local generation.
public enum GodaiRouter {
    public enum Decision: Sendable {
        case command(String)
        case standard(String)
        case fact(Godai.Answer)
        case rule(Godai.Answer)
        case abstain(Godai.Status, Godai.Evidence)
    }

    /// Descriptive only. The host must always dispatch on decision.
    public enum Intent: String, Sendable {
        case command, fact, calculation, reasoning, instruction
        case explanation, creative, summary, translation, unknown
    }

    public struct Analysis: Sendable {
        public let intent: Intent
        public let decision: Decision
    }

    public static func analyze(_ original: String) -> Analysis {
        let decision = route(original)
        let intent: Intent
        switch decision {
        case .command: intent = .command
        case .fact: intent = .fact
        case .rule(let answer):
            switch answer.source {
            case "sdk/arithmetic", "native/quantities.hpp": intent = .calculation
            case "native/order.hpp", "native/inference.hpp": intent = .reasoning
            case "sdk/instructions": intent = .instruction
            default: intent = .unknown
            }
        case .abstain(let status, let evidence):
            // Only the strict glossary returns noMatch with insufficient evidence here.
            if status == .noMatch && evidence == .insufficient { intent = .fact }
            else if status == .ok && (evidence == .insufficient || evidence == .contradiction) {
                intent = .reasoning
            } else { intent = .unknown }
        case .standard:
            let query = normalizedQuery(original)
            if arithmetic(query) != nil { intent = .calculation }
            else { intent = freeIntent(query) }
        }
        return Analysis(intent: intent, decision: decision)
    }

    public struct MultiAnalysis: Sendable {
        public let analysis: Analysis
        /// Empty unless the whole request has a supported sequence. Never executable.
        public let orderedIntents: [Intent]
    }

    public static func analyzeMultiple(_ original: String) -> MultiAnalysis {
        let analysis = analyze(original)
        guard case .standard = analysis.decision else {
            return MultiAnalysis(analysis: analysis, orderedIntents: [])
        }
        return MultiAnalysis(analysis: analysis, orderedIntents: sequence(normalizedQuery(original)))
    }

    public enum Input: String, Sendable { case instruction, selectedText, previous }
    public struct Step: Sendable {
        public let intent: Intent
        public let instruction: String
        public let input: Input
    }
    public enum Stop: String, Sendable { case unsupported, unavailable, invalidInput, failed, cancelled }
    public enum Execution: Sendable {
        case completed(String)
        case stopped(Stop, Int)
    }
    public typealias LocalHandler = (Step, String?) throws -> String?

    /// Explicit linear pipeline. No plan is inferred from generated text.
    public static func plan(_ original: String) -> [Step] {
        let intents = analyzeMultiple(original).orderedIntents
        guard !intents.isEmpty else { return [] }
        let text = original.split(whereSeparator: { $0.isWhitespace }).joined(separator: " ")
        let parts = text.replacingOccurrences(of: separator, with: "\0", options: [.regularExpression, .caseInsensitive])
            .components(separatedBy: "\0")
        guard parts.count == intents.count else { return [] }
        var steps: [Step] = []
        for (i, intent) in intents.enumerated() {
            let instruction = parts[i].trimmingCharacters(in: .whitespacesAndNewlines)
            if intent == .calculation && (i != 0 || arithmetic(normalizedQuery(instruction)) == nil) { return [] }
            let input: Input = i > 0 ? .previous :
                (intent == .summary || intent == .translation ? .selectedText : .instruction)
            steps.append(Step(intent: intent, instruction: instruction, input: input))
        }
        return steps
    }

    private static func validText(_ text: String) -> Bool {
        text.utf8.count <= 2048 && !text.utf8.contains(0) && text.contains { !$0.isWhitespace }
    }

    public enum Issue: String, Sendable { case numbers, missingTerm, forbiddenTerm }
    public struct Terms: Sendable {
        public let required, forbidden: [String]
        public init(required: [String] = [], forbidden: [String] = []) {
            self.required = required
            self.forbidden = forbidden
        }
    }
    public typealias Repair = (Step, String?, Issue) throws -> String?

    private static func numbers(_ text: String) -> [String: Int] {
        let pattern = #"[+−-]?[0-9]+(?:[.,][0-9]+)*%?"#
        var counts: [String: Int] = [:]
        var rest = text[...]
        while let range = rest.range(of: pattern, options: .regularExpression) {
            counts[String(rest[range]), default: 0] += 1
            rest = rest[range.upperBound...]
        }
        return counts
    }

    private static func issue(_ step: Step, _ input: String?, _ output: String, _ terms: Terms?) -> Issue? {
        if let input, step.intent == .summary || step.intent == .translation {
            let source = numbers(input), target = numbers(output)
            if target.contains(where: { $0.value > source[$0.key, default: 0] }) ||
                (step.intent == .translation && source != target) { return .numbers }
        }
        if let terms {
            func contains(_ phrase: String) -> Bool {
                output.range(of: phrase, options: .caseInsensitive) != nil
            }
            if terms.forbidden.contains(where: contains) { return .forbiddenTerm }
            if !terms.required.allSatisfy(contains) { return .missingTerm }
        }
        return nil
    }

    /// Terms are explicit constraints on zero-based text steps. No implicit model or retries.
    public static func executeValidated(_ original: String, selectedText: String? = nil,
                                        handlers: [Intent: LocalHandler], terms: [Int: Terms] = [:],
                                        repair: Repair? = nil, cancelled: () -> Bool = { false }) -> Execution {
        run(original, selectedText, handlers, terms, repair, cancelled)
    }

    /// Only pass trusted local handlers. Index on failure is zero-based.
    public static func execute(_ original: String, selectedText: String? = nil,
                               handlers: [Intent: LocalHandler], cancelled: () -> Bool = { false }) -> Execution {
        run(original, selectedText, handlers, nil, nil, cancelled)
    }

    private static func run(_ original: String, _ selectedText: String?, _ handlers: [Intent: LocalHandler],
                            _ terms: [Int: Terms]?, _ repair: Repair?, _ cancelled: () -> Bool) -> Execution {
        if cancelled() { return .stopped(.cancelled, 0) }
        let steps = plan(original)
        guard let first = steps.first else { return .stopped(.unsupported, 0) }
        for (index, rule) in terms ?? [:] {
            guard steps.indices.contains(index), steps[index].intent != .calculation,
                  rule.required.count + rule.forbidden.count <= 16,
                  (rule.required + rule.forbidden).allSatisfy({ $0.utf8.count <= 128 && validText($0) })
            else { return .stopped(.invalidInput, 0) }
        }
        if first.input == .selectedText {
            guard let text = selectedText, validText(text) else { return .stopped(.invalidInput, 0) }
        }
        for (i, step) in steps.enumerated() where step.intent != .calculation && handlers[step.intent] == nil {
            return .stopped(.unavailable, i)
        }
        var previous: String?
        for (i, step) in steps.enumerated() {
            if cancelled() { return .stopped(.cancelled, i) }
            let value: String?
            if step.intent == .calculation {
                guard let task = arithmetic(normalizedQuery(step.instruction)) else { return .stopped(.unsupported, i) }
                let answer = Godai.resolve(task, tools: [.instructions])
                guard answer.status == .ok, answer.evidence == .calculated else { return .stopped(.failed, i) }
                value = answer.text
            } else {
                let input = step.input == .previous ? previous : (step.input == .selectedText ? selectedText : nil)
                do {
                    let candidate = try handlers[step.intent]?(step, input)
                    if cancelled() { return .stopped(.cancelled, i) }
                    if let terms, let candidate, validText(candidate),
                       let problem = issue(step, input, candidate, terms[i]) {
                        guard let repair else { return .stopped(.failed, i) }
                        let revised = try repair(step, input, problem)
                        if cancelled() { return .stopped(.cancelled, i) }
                        guard let revised, validText(revised), issue(step, input, revised, terms[i]) == nil
                        else { return .stopped(.failed, i) }
                        value = revised
                    } else { value = candidate }
                }
                catch is CancellationError { return .stopped(.cancelled, i) }
                catch { return .stopped(.failed, i) }
            }
            if cancelled() { return .stopped(.cancelled, i) }
            guard let output = value, validText(output) else { return .stopped(.failed, i) }
            previous = output
        }
        guard let final = previous else { return .stopped(.failed, 0) }
        return .completed(final)
    }

    private static let separator = #"(?: *[.;!?,] +(?:(?:und|and) +)?| +(?:und|and) +)(?:dann|danach|anschließend|anschliessend|then|next|after that) +| *,? +(?:und|and) +| *; *"#
    private static let excluded = #"[“”„«»‘’‚‹›「」"'{}()\[\]:#~\x60]|(?:^| )(?:oder|or|nicht|kein|keine|keinen|not|never|before|bevor|zuvor|statt|instead)(?:[ .,!?;]|$)| (?:und|and|dann|then)[.!?]*$"#

    private static func sequence(_ query: String) -> [Intent] {
        // NUL cannot occur in a validated standard request.
        guard query.range(of: excluded, options: .regularExpression) == nil else { return [] }
        let parts = query.replacingOccurrences(of: separator, with: "\0", options: .regularExpression)
            .components(separatedBy: "\0")
        guard (2...4).contains(parts.count) else { return [] }
        var result: [Intent] = []
        for (index, part) in parts.enumerated() {
            var task = part.trimmingCharacters(in: CharacterSet(charactersIn: " ,.!?"))
            if index == 0, let lead = ["first, ", "first ", "zuerst ", "zunächst "].first(where: { task.hasPrefix($0) }) {
                task.removeFirst(lead.count)
            }
            task = normalizedQuery(task)
            let intent: Intent
            if index == 0 && task == "summarize" { intent = .summary }
            else if index == 0 && task == "translate" { intent = .translation }
            else if arithmetic(task) != nil { intent = .calculation }
            else { intent = freeIntent(task) }
            guard intent != .unknown else { return [] }
            result.append(intent)
        }
        return result
    }

    private static let cues: [(Intent, [String])] = [
        (.explanation, ["erkläre ", "erklär ", "erkläre: ", "kannst du mir erklären,", "kannst du mir erklären ", "wie funktioniert ", "wie funktionieren ", "warum ", "was bedeutet ", "explain ", "explain: ", "how does ", "how do ", "why ", "what does "]),
        (.creative, ["schreib ", "schreibe ", "verfasse ", "entwirf ", "erfinde ", "hilf mir beim schreiben ", "gib mir ideen ", "write ", "draft ", "compose ", "invent ", "help me write ", "give me ideas ", "brainstorm "]),
        (.summary, ["fasse zusammen ", "fasse kurz zusammen ", "zusammenfassung: ", "summarize ", "summarize: ", "summarise ", "give me a summary of "]),
        (.translation, ["übersetze ", "übersetze: ", "uebersetze ", "translate ", "translate: "]),
        (.calculation, ["berechne ", "rechne ", "calculate ", "compute "]),
    ]

    private static func freeIntent(_ query: String) -> Intent {
        let requests = ["could you please ", "can you please ", "could you ", "can you "]
        let prefix = requests.first { query.hasPrefix($0) } ?? ""
        let task = query.dropFirst(prefix.count)
        let words = task.split(separator: " ").map { String($0).trimmingCharacters(in: CharacterSet(charactersIn: "?!.,:;")) }
        if words.contains(where: { ["nicht", "kein", "keine", "keinen", "not"].contains($0) }) {
            return .unknown
        }
        let last = words.last
        if task.hasPrefix("fasse ") && (last == "zusammen" || task.contains(" zusammen:")) {
            return .summary
        }
        if task.hasPrefix("kannst du ") || task.hasPrefix("könntest du ") {
            switch last {
            case "schreiben", "entwerfen", "verfassen": return .creative
            case "erklären": return .explanation
            case "zusammenfassen": return .summary
            case "übersetzen": return .translation
            case "berechnen": return .calculation
            default: break
            }
        }
        for (intent, starts) in cues where starts.contains(where: { task.hasPrefix($0) }) {
            return intent
        }
        return .unknown
    }

    private static func normalizedQuery(_ text: String) -> String {
        var query = text.split(whereSeparator: { $0.isWhitespace }).joined(separator: " ").lowercased()
        if let intro = polite.first(where: { query.hasPrefix($0) }) {
            query.removeFirst(intro.count)
        }
        return query
    }

    private static let factStarts = [
        "hauptstadt ", "nenne die hauptstadt ", "nenne nur die hauptstadt ",
        "wie heißt die hauptstadt ", "was ist die hauptstadt ",
        "what is the capital of ", "capital of ",
        "wie lautet das chemische symbol für ", "elementsymbol von ",
        "what is the chemical symbol for ", "element symbol for ",
        "wie viele seiten hat ein ", "how many sides does a ",
        "wie heißt der rote planet", "welcher planet ist nummer ",
        "welcher planet ist der sonne am nächsten", "welcher planet wird der rote planet genannt",
        "what is the red planet", "which planet is number ", "which planet is called the red planet",
        "which planet is closest to the sun", "which planet is nearest to the sun"
    ]

    private static let polite = [
        "kannst du mir bitte sagen, ",
        "kannst du mir sagen, ",
        "sag mir bitte, ",
        "could you please tell me ",
        "could you tell me ",
        "can you tell me ",
        "please ",
        "bitte "
    ]
    private static let german = [
        "was ist ",
        "wie viel ist ",
        "wieviel ist ",
        "was ergibt ",
        "wie viel ergibt ",
        "berechne ",
        "rechne "
    ]
    private static let english = [
        "what is ",
        "what's ",
        "what’s ",
        "how much is ",
        "calculate ",
        "work out "
    ]
    private static let aliases = [
        ("was ist die hauptstadt ", "wie heißt die hauptstadt "),
        ("wie heisst ", "wie heißt "),
        ("wie lautet die hauptstadt ", "wie heißt die hauptstadt "),
        ("welche stadt ist die hauptstadt von ", "hauptstadt von "),
        ("nenne mir die hauptstadt ", "hauptstadt "),
        ("what's the capital of ", "capital of "),
        ("what’s the capital of ", "capital of "),
        ("which city is the capital of ", "capital of "),
        ("tell me the capital of ", "capital of "),
        ("the capital of ", "capital of "),
        ("was ist das chemische symbol für ", "elementsymbol von "),
        ("wie ist das chemische symbol für ", "elementsymbol von "),
        ("welches chemische symbol hat ", "elementsymbol von "),
        ("chemisches symbol für ", "elementsymbol von "),
        ("what's the chemical symbol for ", "element symbol for "),
        ("chemical symbol for ", "element symbol for "),
        ("the chemical symbol for ", "element symbol for "),
        ("wieviele seiten hat ein ", "wie viele seiten hat ein "),
        ("wie viele seiten hat das ", "wie viele seiten hat ein "),
        ("how many sides does the ", "how many sides does a "),
        ("was ist der rote planet", "wie heißt der rote planet"),
        ("welcher planet ist der rote planet", "wie heißt der rote planet"),
        ("welcher planet ist am nächsten an der sonne", "welcher planet ist der sonne am nächsten"),
        ("which planet is the red planet", "what is the red planet"),
        ("which planet is known as the red planet", "what is the red planet"),
        ("what planet is closest to the sun", "which planet is closest to the sun")
    ]

    // Match the entire expression. RC.1 validates operands and performs the calculation.
    private static func arithmetic(_ query: String) -> String? {
        guard let prefix = (german + english).first(where: { query.hasPrefix($0) }) else { return nil }
        let de = german.contains(prefix)
        var body = String(query.dropFirst(prefix.count))
        if body.last == "?" || body.last == "." { body.removeLast() }
        let pattern = de
            ? #"^([0-9]{1,9})( mal | multipliziert mit | geteilt durch | *[×*/÷] *)([0-9]{1,9})$"#
            : #"^([0-9]{1,9})( times | multiplied by | divided by | *[×*/÷] *)([0-9]{1,9})$"#
        guard let regex = try? NSRegularExpression(pattern: pattern),
              let match = regex.firstMatch(in: body, range: NSRange(body.startIndex..., in: body)) else { return nil }
        let value = body as NSString
        let lhs = value.substring(with: match.range(at: 1))
        let op = value.substring(with: match.range(at: 2)).trimmingCharacters(in: .whitespaces)
        let rhs = value.substring(with: match.range(at: 3))
        let divide = ["/", "÷", "geteilt durch", "divided by"].contains(op)
        if de { return "Was ist " + lhs + (divide ? " geteilt durch " : " mal ") + rhs + "? Nur die Zahl." }
        return "What is " + lhs + (divide ? " divided by " : " times ") + rhs + "? Number only."
    }

    public static func route(_ original: String) -> Decision {
        let text = original.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.hasPrefix("#") { return .command(original) }
        guard original.utf8.count <= 2048 else { return .abstain(.inputLimit, .none) }
        guard !text.isEmpty, !original.utf8.contains(0) else { return .abstain(.invalidInput, .none) }
        var query = normalizedQuery(text)
        // Preserve the full subject, including qualifiers, for strict lookup.
        let indirect = [("was die hauptstadt von ", " ist?", "hauptstadt von "),
                        ("wie die hauptstadt von ", " heißt?", "hauptstadt von "),
                        ("wie die hauptstadt von ", " heisst?", "hauptstadt von "),
                        ("what the capital of ", " is?", "capital of ")]
        for (start, end, target) in indirect where query.hasPrefix(start) {
            var subject = String(query.dropFirst(start.count))
            guard subject.hasSuffix(end) else { continue }
            subject.removeLast(end.count)
            query = target + subject + "?"
            break
        }
        var question = query
        if let (from, to) = aliases.first(where: { query.hasPrefix($0.0) }) {
            question = to + String(query.dropFirst(from.count))
        }
        let strict = indirect.contains { query.hasPrefix($0.0) } || factStarts.contains { question.hasPrefix($0) }
        let hit = Godai.ground(question)
        if strict || hit.status != .noMatch || hit.evidence == .contradiction {
            guard hit.status == .ok, hit.evidence == .reference, !hit.text.isEmpty,
                  !hit.source.isEmpty, !hit.revision.isEmpty else {
                return .abstain(hit.status, hit.evidence)
            }
            return .fact(hit)
        }

        let task = arithmetic(query) ?? text
        let result = Godai.resolve(task, tools: [.instructions, .compare, .categories, .quantity])
        if result.status == .noMatch && result.evidence == .none { return .standard(original) }
        guard result.status == .ok, !result.text.isEmpty,
              result.evidence == .derived || result.evidence == .calculated else {
            return .abstain(result.status, result.evidence)
        }
        return .rule(result)
    }
}
