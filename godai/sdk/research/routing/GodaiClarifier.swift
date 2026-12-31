import Foundation

/// One optional session per private conversation. Only routed results enter the original router flow.
public final class GodaiClarifier: @unchecked Sendable {
    public typealias Intent = GodaiRouter.Intent
    public enum Language: Sendable { case de, en }
    public enum Reason: String, Sendable { case mention, alternatives, vague }
    public final class Prompt: Sendable {
        public let reason: Reason
        public let question: String
        public let options: [Intent]
        public let labels: [String]
        public let retry: Bool
        fileprivate let language: Language
        fileprivate init(_ reason: Reason, _ options: [Intent], _ language: Language, _ retry: Bool) {
            self.reason = reason
            self.options = options
            self.language = language
            self.retry = retry
            let de = language == .de
            labels = options.map { GodaiClarifier.label($0, de) }
            if retry {
                question = de ? "Bitte wähle eine Nummer oder brich ab." : "Choose a number or cancel."
            } else if reason == .mention {
                question = de ? "Meinst du das Wort oder möchtest du die Aufgabe ausführen?"
                              : "Are you referring to the word or asking for the task?"
            } else if reason == .vague {
                question = de ? "Was soll ich mit dem Text machen?" : "What should I do with the text?"
            } else {
                question = de ? "Welche Aufgabe möchtest du?" : "Which task would you like?"
            }
        }
    }
    public enum Result: Sendable {
        case routed(GodaiRouter.MultiAnalysis)
        case selected(Intent, original: String)
        case ask(Prompt)
        case cancelled, stale, closed
    }

    private let lock = NSLock()
    private var pending: (prompt: Prompt, original: String)?
    private var closed = false
    public init() {}

    private static func label(_ intent: Intent, _ de: Bool) -> String {
        switch intent {
        case .summary: return de ? "Zusammenfassen" : "Summarize"
        case .translation: return de ? "Übersetzen" : "Translate"
        case .creative: return de ? "Schreiben" : "Write"
        case .calculation: return de ? "Berechnen" : "Calculate"
        case .explanation: return de ? "Erklären" : "Explain"
        default: return de ? "Nur das Wort" : "Just the word"
        }
    }

    private static func normalize(_ text: String) -> String {
        text.split(whereSeparator: { $0.isWhitespace }).joined(separator: " ").lowercased()
            .trimmingCharacters(in: CharacterSet(charactersIn: ".?!"))
    }

    public func begin(_ original: String, language: Language) -> Result {
        lock.lock(); defer { lock.unlock() }
        guard !closed else { return .closed }
        pending = nil
        let request = GodaiRouter.analyzeMultiple(original)
        guard case .standard = request.analysis.decision, request.orderedIntents.isEmpty else { return .routed(request) }
        var q = Self.normalize(original)
        if let lead = ["please ", "bitte ", "could you ", "can you "].first(where: { q.hasPrefix($0) }) {
            q.removeFirst(lead.count)
        }
        func matches(_ pattern: String) -> Bool { q.range(of: pattern, options: .regularExpression) != nil }
        func ask(_ reason: Reason, _ options: [Intent]) -> Result {
            let prompt = Prompt(reason, options, language, false)
            pending = (prompt, original)
            return .ask(prompt)
        }
        if matches(Self.excluded) { return .routed(request) }
        if matches(Self.vague) { return ask(.vague, [.summary, .translation, .explanation]) }
        if matches(Self.mention) {
            if let action = Self.action(q) { return ask(.mention, [.unknown, action]) }
            return .routed(request)
        }
        if matches(Self.alternatives) {
            let parts = q.replacingOccurrences(of: " oder ", with: " or ").components(separatedBy: " or ")
            if parts.count == 2, let a = Self.action(parts[0]), let b = Self.action(parts[1]), a != b {
                return ask(.alternatives, [a,b])
            }
            return .routed(request)
        }
        for (intent, pattern) in Self.precise where matches(pattern) {
            return .selected(intent, original: original)
        }
        return .routed(request)
    }

    public func reply(_ prompt: Prompt, answer: String) -> Result {
        lock.lock(); defer { lock.unlock() }
        guard !closed else { return .closed }
        guard let current = pending, current.prompt === prompt else { return .stale }
        pending = nil
        guard answer.utf8.count <= 96, !answer.utf8.contains(0) else { return .cancelled }
        let key = Self.normalize(answer)
        if ["cancel","abbrechen","stop","stopp","nein","no","neither","none","none of these","keine davon","weder noch","keins davon"].contains(key) { return .cancelled }
        for (index, option) in prompt.options.enumerated() {
            if key == String(index + 1) || Self.replies[option]?.contains(key) == true {
                return option == .unknown ? .cancelled : .selected(option, original: current.original)
            }
        }
        guard !prompt.retry else { return .cancelled }
        let retry = Prompt(prompt.reason, prompt.options, prompt.language, true)
        pending = (retry, current.original)
        return .ask(retry)
    }

    public func clear() { lock.lock(); defer { lock.unlock() }; pending = nil }
    public func close() { lock.lock(); defer { lock.unlock() }; pending = nil; closed = true }

    private static func action(_ text: String) -> Intent? {
        guard let first = text.split(separator: " ").first else { return nil }
        return verbs[String(first)]
    }
    // Vocabulary for the optional clarification session.
    private static let excluded = #"[„“”"'«»‘’:#;()\x60]|(?:^| )(?:not|never|nicht|kein|keine|keinen|and|und)(?: |$)"#
    private static let mention = #"^[^ ]+ (?:is|was|appears|appeared|means|ist|war|bedeutet|steht|erscheint) .+$"#
    private static let vague = #"^(?:bearbeite|überarbeite) (?:das|den text|diesen text)$|^(?:process|work on|edit) (?:this|the text|this text)$"#
    private static let alternatives = #" (?:oder|or) "#
    private static let verbs: [String: Intent] = [
        "write": .creative,
        "draft": .creative,
        "compose": .creative,
        "schreib": .creative,
        "schreibe": .creative,
        "verfasse": .creative,
        "schreiben": .creative,
        "summarize": .summary,
        "summarise": .summary,
        "fasse": .summary,
        "zusammenfassen": .summary,
        "translate": .translation,
        "übersetze": .translation,
        "uebersetze": .translation,
        "übersetzen": .translation,
        "explain": .explanation,
        "erkläre": .explanation,
        "erklär": .explanation,
        "erklären": .explanation,
        "calculate": .calculation,
        "compute": .calculation,
        "berechne": .calculation,
        "berechnen": .calculation
    ]
    private static let replies: [Intent: [String]] = [
        .creative: ["schreiben", "write", "draft", "kreativ"],
        .summary: ["summary", "zusammenfassen", "zusammenfassung", "summarize", "summarise", "kurzfassung"],
        .translation: ["translation", "translate", "übersetzen", "übersetzung", "uebersetzen"],
        .explanation: ["explain", "erklären", "erklärung", "explanation"],
        .calculation: ["berechnen", "rechnen", "calculate", "calculation"],
        .unknown: ["just the word", "nur das wort", "keine aufgabe", "neither", "weder noch"]
    ]
    private static let precise: [(Intent, String)] = [
        (.summary, #"^(?:(?:write|draft) (?:a|the) (?:(?:short|concise|brief) )?summary of|(?:schreib|schreibe|verfasse) (?:eine|die) (?:kurze )?(?:zusammenfassung|kurzfassung) (?:von|des|der|zum)) .+$"#),
        (.translation, #"^(?:(?:write|draft) (?:a|the) (?:(?:english|german|french|spanish) )?translation of|(?:schreib|schreibe|verfasse) (?:eine|die) (?:(?:deutsche|englische|französische|spanische) )?übersetzung (?:von|des|der)) .+$"#),
        (.calculation, #"^what does [0-9]{1,9} (?:plus|minus|times|divided by) [0-9]{1,9} equal$"#)
    ]
}
