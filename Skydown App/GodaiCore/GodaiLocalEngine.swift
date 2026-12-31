import Foundation

/// Cumulative model previews are transient. Failure or Stop replaces them, never commits them.
enum GodaiReply {
    case composed(String)
    case clarification(String)
    case waiting
    case streaming(String, GodaiProfile)
    case local(String)
    case generated(String, GodaiProfile)
    case failed
    case cancelled

    func context(for question: String?) -> (String, String)? {
        let result: String
        switch self {
        case .generated(let text, _), .composed(let text): result = text
        default: return nil
        }
        if let question,
           !question.isEmpty, question.utf8.count <= GodaiDraft.byteLimit,
           !result.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
           result.utf8.count <= GodaiDraft.byteLimit { return (question, result) }
        return nil
    }

    var pending: Bool {
        switch self {
        case .waiting, .streaming: true
        default: false
        }
    }

    private var modelProfile: GodaiProfile? {
        switch self {
        case .streaming(_, let profile), .generated(_, let profile): profile
        default: nil
        }
    }
    var showsModelNotice: Bool { modelProfile != nil }
    var modelNotice: String {
        modelProfile.map { $0.displayName + " · " + NSLocalizedString("godai.local.model_notice", comment: "") } ?? ""
    }

    var text: String? {
        switch self {
        case .waiting: nil
        case .streaming(let preview, _): preview.isEmpty ? nil : preview
        case .generated(let result, _), .local(let result), .clarification(let result), .composed(let result): result
        case .cancelled: NSLocalizedString("godai.local.cancelled", comment: "")
        case .failed: NSLocalizedString("godai.local.model_error", comment: "")
        }
    }
}

/// Transient, per visible conversation. Retry keeps only previously completed pairs.
struct GodaiTurnWindow {
    private(set) var memory = GodaiConversationMemory.Snapshot()
    private(set) var exchanges: [(String, String)] = []
    mutating func finish(_ result: GodaiReply, question: String?) {
        if case .failed = result, question != nil { return }
        if case .clarification = result, question != nil { return }
        guard let pair = result.context(for: question) else { clear(); return }
        memory = memory.advance(pair.0)
        exchanges = Array(exchanges.suffix(7)) + [pair]
    }
    mutating func clear() { self = GodaiTurnWindow() }
}

/// Narrow checks for explicit requests. Never treat a heuristic as a factual verdict.
struct GodaiReview {
    let source: String
    let german: Bool
    let target: String
    let clarification: String?

    init(_ input: String) {
        let parts = input.split(separator: ":", maxSplits: 1, omittingEmptySubsequences: false)
        let action = parts.first?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() ?? ""
        german = action.hasPrefix("übersetze") || action.hasPrefix("ins ")
        let en = ["übersetze ins englische", "übersetze auf englisch", "ins englische", "translate to english", "translate into english"]
        let de = ["übersetze ins deutsche", "übersetze auf deutsch", "ins deutsche", "translate to german", "translate into german"]
        target = en.contains(action) ? "English" : de.contains(action) ? "German" : ""
        source = target.isEmpty || parts.count < 2 ? "" : parts[1].trimmingCharacters(in: .whitespacesAndNewlines)
        if action == "translate" || action == "übersetze" {
            clarification = german ? "In welche Sprache soll ich übersetzen?" : "Which language should I translate into?"
        } else if !target.isEmpty && source.isEmpty {
            clarification = german ? "Welchen Text soll ich übersetzen?" : "What text should I translate?"
        } else {
            clarification = target.isEmpty ? Self.conflict(input) : nil
        }
    }

    private static func conflict(_ input: String) -> String? {
        var seen = [String: String]()
        for row in input.lowercased().components(separatedBy: CharacterSet(charactersIn: ";\n")) {
            let pair = row.components(separatedBy: ":").map { $0.trimmingCharacters(in: .whitespaces) }
            guard pair.count == 2, !pair[1].isEmpty else { continue }
            let key = pair[0]
            let de = ["drehort", "treffpunkt", "zimmer"].contains(key)
            guard de || ["filming location", "meeting point", "room"].contains(key) else { continue }
            if let old = seen[key], old != pair[1] {
                return de ? "Für „\(key)“ stehen hier unterschiedliche Angaben. Welche gilt?" :
                    "There are different values for “\(key)”. Which one applies?"
            }
            seen[key] = pair[1]
        }
        return nil
    }

    func suspect(_ output: String) -> Bool {
        guard !source.isEmpty else { return false }
        func words(_ text: String) -> [String] {
            text.lowercased().split { !$0.isLetter && !$0.isNumber }.map(String.init)
        }
        let a = words(source), b = words(output)
        if b.isEmpty || (a.count >= 4 && b.count <= 2) { return true }
        if output.lowercased().hasPrefix("a: ") && !source.lowercased().hasPrefix("a: ") { return true }
        if a.count >= 3 && b.count <= 3 {
            if anchors.contains(where: { words($0) == b }) { return true }
            if a.count >= 5 && b.first == "not" && !anchors.isEmpty { return true }
        }
        let negatives = ["not","no","never","nicht","nie","kein","keine","keinen","keinem","keiner","keines"]
        func negative(_ text: String, _ tokens: [String]) -> Bool {
            tokens.contains(where: negatives.contains) || text.lowercased().contains("n't") ||
                text.lowercased().contains("n’t")
        }
        if negative(source, a) != negative(output, b) &&
            ![source, output].contains(where: { $0.lowercased().contains("instead of") }) { return true }
        func numbers(_ text: String) -> [String] {
            text.split { !$0.isNumber }.map(String.init).sorted()
        }
        let x = numbers(source), y = numbers(output)
        func clock(_ words: [String]) -> [String] {
            words.indices.compactMap { i -> String? in
                guard let hour = Int(words[i]), (1...12).contains(hour), i + 1 < words.count,
                      ["am","pm"].contains(words[i+1]) else { return nil }
                return String(hour % 12 + (words[i+1] == "pm" ? 12 : 0))
            }
        }
        if x.count == 1 && y.count == 1 {
            if b.contains("uhr") && !clock(a).isEmpty { return clock(a) != y }
            if a.contains("uhr") && !clock(b).isEmpty { return clock(b) != x }
        }
        return x != y
    }

    private var anchors: [String] {
        let text = " " + source.lowercased().split { !$0.isLetter && $0 != "-" }.joined(separator: " ") + " "
        var glossary = GodaiTurnPolicy.terms
        if target == "German" && [" the shoot ", " a shoot ", " our shoot "].contains(where: text.contains) {
            glossary.append(("Dreh", "shoot"))
        }
        if target == "German" && [" did not book ", " booked "].contains(where: text.contains) {
            glossary.append(("gebucht", text.contains(" booked ") ? "booked" : "book"))
        }
        return glossary.compactMap { de, en in
            let (key, value) = target == "English" ? (de, en) : (en, de)
            return text.contains(" " + key.lowercased() + " ") ? value : nil
        }
    }

    func acceptsRepair(_ text: String) -> Bool {
        !suspect(text) && anchors.allSatisfy { text.lowercased().contains($0.lowercased()) }
    }

    var retry: String? {
        let terms = anchors
        let hint = terms.isEmpty ? "" : "Use: " + terms.joined(separator: ", ") + ". "
        let prompt = "Render every sentence into \(target). " + hint + "Return the full translation only, not keywords. Keep all quantities and negations. Source:\n" + source
        return !source.isEmpty && prompt.utf8.count <= 2048 ? prompt : nil
    }

    // Only complete, affirmative noun phrases. Do not infer dropped modifiers or negation.
    var composed: String? {
        guard target == "German", source.last == "." else { return nil }
        let text = source.dropLast().lowercased()
        let subjects = ["we need ": "Wir brauchen", "i need ": "Ich brauche",
                        "we have ": "Wir haben", "i have ": "Ich habe"]
        guard let (prefix, subject) = subjects.first(where: { text.hasPrefix($0.key) }) else { return nil }
        var rest = String(text.dropFirst(prefix.count))
        guard let article = ["a ", "an ", "the "].first(where: rest.hasPrefix) else { return nil }
        rest.removeFirst(article.count)
        let adjective = rest.hasPrefix("new ") ? "neu" : ""
        if !adjective.isEmpty { rest.removeFirst(4) }
        guard let noun = GodaiTurnPolicy.terms.first(where: { $0.1 == rest })?.0 else { return nil }
        let definite = article == "the "
        let form: (String, String)
        switch noun {
        case "Kameraschwenk", "Rohschnitt", "Zwischenschnitt", "Drehort", "Drehplan", "Drehtag", "Zeitcode":
            form = (definite ? "den" : "einen", "en")
        case "Tonspur", "Nahaufnahme", "Filmklappe", "Kamerafahrt", "Tonangel", "Farbkorrektur", "Überblendung":
            form = (definite ? "die" : "eine", "e")
        case "Objektiv", "Drehbuch", "Seitenverhältnis":
            form = definite ? ("das", "e") : ("ein", "es")
        default: return nil
        }
        let modifier = adjective.isEmpty ? "" : adjective + form.1 + " "
        return subject + " " + form.0 + " " + modifier + noun + "."
    }

    static func grammar(_ input: String, unchanged: String? = nil) -> String? {
        let prefix = "korrigiere die grammatik:"
        guard input.lowercased().hasPrefix(prefix) else { return nil }
        let text = input.dropFirst(prefix.count).trimmingCharacters(in: .whitespacesAndNewlines)
        let forms = ["Szene": "die Szene, die Szenen", "Video": "das Video, die Videos",
                     "Clip": "der Clip, die Clips", "Bild": "das Bild, die Bilder",
                     "Termin": "der Termin, die Termine", "Kamera": "die Kamera, die Kameras"]
        let counts = ["zwei","drei","vier","fünf","sechs","sieben","acht","neun","zehn"]
        let words = text.split(whereSeparator: { $0.isWhitespace })
        let hints = zip(words, words.dropFirst()).compactMap { number, word -> (String, Substring)? in
            guard counts.contains(number.lowercased()) || (2...999).contains(Int(number) ?? 0) else { return nil }
            let noun = word.prefix(while: { $0.isLetter })
            guard word.dropFirst(noun.count).allSatisfy({ ".,;!?:".contains($0) }),
                  let hint = forms[String(noun)] else { return nil }
            return (hint, noun)
        }
        guard hints.count == 1 else { return nil }
        let (hint, noun) = hints[0]
        if let unchanged {
            guard unchanged == text, let plural = hint.split(separator: " ").last else { return nil }
            return text.replacingCharacters(in: noun.startIndex..<noun.endIndex, with: String(plural))
        }
        let prompt = "Korrigiere nur Grammatik und Satzbau. \(hint). Behalte Namen, Zahlen und Bedeutung bei. Nur den korrigierten Satz ausgeben:\n" + text
        return prompt.utf8.count <= 2048 ? prompt : nil
    }

    /// Keep a revision request separate from the assistant's previous text.
    static func revision(_ input: String, previous: [(String, String)]) -> String? {
        guard let last = previous.last, !GodaiTurnPolicy.relevant([last]).isEmpty else { return nil }
        let start = last.1.lowercased()
        let command = input.lowercased().trimmingCharacters(in: CharacterSet(charactersIn: ".! "))
        switch command {
        case "etwas freundlicher bitte", "freundlicher bitte", "bitte freundlicher", "etwas höflicher bitte":
            guard ["schick ", "schicke ", "sende ", "gib ", "sag ", "bring ", "prüfe ", "melde "].contains(where: start.hasPrefix) else { return nil }
            return "Formuliere deine letzte Antwort als höfliche Bitte mit „Könntest du bitte“. Behalte den Inhalt bei. Nur den neuen Text."
        case "make it warmer", "make it more polite", "more polite please":
            guard ["send ", "give ", "bring ", "check ", "call ", "tell ", "share "].contains(where: start.hasPrefix) else { return nil }
            return "Rewrite your previous message as a friendly request starting with Could you please. No explanation."
        default: return nil
        }
    }

    var uncertain: String {
        german ? "Ich konnte Vollständigkeit, Zahlen oder Verneinung nicht sicher prüfen. Kannst du den Text in kürzere Sätze teilen?" :
            "I couldn't verify completeness, numbers or negation. Could you split the text into shorter sentences?"
    }
}

/// Shared by the SKYDOWN entry point and the standalone app. No account, storage, or cloud dependency.
enum GodaiLocalEngine {
    @MainActor
    static func answer(_ question: String, previous: [(String, String)] = [],
                       memory: GodaiConversationMemory.Snapshot? = nil,
                       route: (@Sendable (String, [(String, String)], [(String, String)]) async -> [(String, String)])? = nil,
                       onPreview: (GodaiReply) -> Bool) async -> GodaiReply {
        let unavailable = NSLocalizedString("godai.local.unavailable", comment: "")
        guard !Task.isCancelled, question.utf8.count <= GodaiDraft.byteLimit else { return .local(unavailable) }
        let input = question.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !input.isEmpty else { return .local(unavailable) }
        let review = GodaiReview(input)
        if let message = review.clarification { return .clarification(message) }
        if let sentence = review.composed { return .composed(sentence) }
        let recalled = memory.map { $0.checked(input, previous.last?.0) ?? $0.answer(input) }
            ?? GodaiConversationMemory.reply(input, previous: previous)
        if let recalled { return .composed(recalled) }
        if let direct = GodaiTurnPolicy.direct(input, previous) { return .composed(direct) }
        if let result = await lookup(input) { return .local(result) }
        if let check = GodaiReflection(input) { return await check.run(unavailable: unavailable, onPreview: onPreview) }
        guard !input.hasPrefix("#"), GodaiDeviceModel.isAvailable else { return .local(unavailable) }
        guard let profile = GodaiProfile.current else { return .failed }
        guard !Task.isCancelled, onPreview(.streaming("", profile)) else { return .cancelled }
        let revision = GodaiReview.revision(input, previous: previous)
        let grammar = GodaiReview.grammar(input)
        let preferred = grammar == nil && revision == nil
            ? await GodaiE5.preferred(input, memory?.candidates(input) ?? []) : nil
        guard !Task.isCancelled else { return .cancelled }
        var context = grammar != nil ? [] : revision == nil
            ? (memory?.contextual(previous, for: input, preferred: preferred) ?? previous)
            : Array(previous.suffix(1))
        if let route, grammar == nil, revision == nil { context = await route(input, previous, context) }
        guard !Task.isCancelled else { return .cancelled }
        var reply = await GodaiDeviceModel.answer(grammar ?? revision ?? input, profile: profile, previous: context) { snapshot in
            review.source.isEmpty ? onPreview(.streaming(snapshot, profile)) : !Task.isCancelled
        }
        if !Task.isCancelled, let first = reply, review.suspect(first), let retry = review.retry {
            let candidate = await GodaiDeviceModel.answer(retry, profile: profile, previous: []) { _ in !Task.isCancelled }
            if let candidate, review.acceptsRepair(candidate) { reply = candidate }
        }
        guard !Task.isCancelled else { return .cancelled }
        guard let reply, !reply.isEmpty else { return .failed }
        if review.suspect(reply) { return .clarification(review.uncertain) }
        if grammar != nil, let fixed = GodaiReview.grammar(input, unchanged: reply) { return .generated(fixed, profile) }
        return .generated(reply, profile)
    }

    // Keep cold catalog decoding and local search off the UI actor. No detached tasks:
    // lifetime and cancellation stay with the view's request.
    #if compiler(>=6.2)
    @concurrent
    #endif
    private static func lookup(_ input: String) async -> String? {
        guard !Task.isCancelled else { return nil }
        return LocalTextTools.answer(input) ?? GodaiPublicGuide.answer(input)
    }
}

/// Reject an entire insertion on overflow. A shorter follow-up key must not silently
/// make the retained prefix sendable again; only deletion or clearing resumes editing.
struct GodaiDraft {
    static let byteLimit = 2048
    static let overflowWarning = "⚠ \(byteLimit) B · UTF-8"
    private(set) var text = ""
    private(set) var overflowed = false

    var isEmpty: Bool { text.isEmpty && !overflowed }
    var canSubmit: Bool { !overflowed && !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    mutating func insert(_ addition: String) {
        guard !overflowed else { return }
        guard addition.utf8.count <= Self.byteLimit - text.utf8.count else {
            overflowed = true
            return
        }
        text.append(addition)
    }

    mutating func delete() {
        if !text.isEmpty { text.removeLast() }
        overflowed = false
    }

    mutating func clear() {
        self = GodaiDraft()
    }

    mutating func takeForSubmission() -> String? {
        guard canSubmit else { return nil }
        defer { clear() }
        return text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

private enum LocalTextTools {
    static func answer(_ input: String) -> String? {
        let command = input.prefix { !$0.isWhitespace }.lowercased()
        let argument = input.dropFirst(command.count).trimmingCharacters(in: .whitespacesAndNewlines)
        if command == "#count" {
            guard !argument.isEmpty else { return NSLocalizedString("godai.local.count_hint", comment: "") }
            let text = argument.replacingOccurrences(of: "\r\n", with: "\n").replacingOccurrences(of: "\r", with: "\n")
            return [
                NSLocalizedString("godai.local.words", comment: "") + ": \(text.split(whereSeparator: \.isWhitespace).count)",
                NSLocalizedString("godai.local.characters", comment: "") + ": \(text.unicodeScalars.count)",
                NSLocalizedString("godai.local.lines", comment: "") + ": \(text.split(separator: "\n", omittingEmptySubsequences: false).count)"
            ].joined(separator: "\n")
        }
        let explicit = command == "#calc"
        let formula = (explicit ? argument : input).replacingOccurrences(of: "×", with: "*")
            .replacingOccurrences(of: "÷", with: "/").replacingOccurrences(of: "−", with: "-")
            .replacingOccurrences(of: ",", with: ".")
        guard explicit || (formula.allSatisfy { $0.isWhitespace || "0123456789.+-*/()=".contains($0) } &&
            formula.contains(where: { "+-*/".contains($0) }) && formula.contains(where: \.isNumber)) else { return nil }
        var parser = LocalExpression(formula)
        guard let value = try? parser.evaluate() else { return NSLocalizedString("godai.local.math_error", comment: "") }
        return value
    }
}

/// A tiny arithmetic grammar, never code evaluation. Limit depth, literal precision and every intermediate result.
private struct LocalExpression {
    private enum Failure: Error { case invalid }
    private let chars: [Character]
    private var cursor = 0

    init(_ formula: String) { chars = Array(formula) }

    mutating func evaluate() throws -> String {
        guard chars.count <= 160 else { throw Failure.invalid }
        var value = try expression(depth: 0)
        _ = take("=")
        guard cursor == chars.count else { throw Failure.invalid }
        var rounded = Decimal()
        NSDecimalRound(&rounded, &value, 10, .plain)
        guard value == 0 || rounded != 0 else { throw Failure.invalid }
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: Bundle.main.preferredLocalizations.first ?? "en")
        formatter.numberStyle = .decimal
        formatter.usesGroupingSeparator = false
        formatter.maximumFractionDigits = 10
        let result = NSDecimalNumber(decimal: rounded).stringValue
            .replacingOccurrences(of: ".", with: formatter.decimalSeparator ?? ".")
        return (rounded == value ? "= " : "≈ ") + result
    }

    private mutating func take(_ token: Character) -> Bool {
        while cursor < chars.count && chars[cursor].isWhitespace { cursor += 1 }
        guard cursor < chars.count && chars[cursor] == token else { return false }
        cursor += 1
        return true
    }

    private mutating func expression(depth: Int) throws -> Decimal {
        var result = try product(depth: depth)
        while true {
            if take("+") { result = try checked(result + product(depth: depth)) }
            else if take("-") { result = try checked(result - product(depth: depth)) }
            else { return result }
        }
    }

    private mutating func product(depth: Int) throws -> Decimal {
        var result = try factor(depth: depth)
        while true {
            if take("*") { result = try checked(result * factor(depth: depth)) }
            else if take("/") {
                let divisor = try factor(depth: depth)
                guard divisor != 0 else { throw Failure.invalid }
                result = try checked(result / divisor)
            } else { return result }
        }
    }

    private mutating func factor(depth: Int) throws -> Decimal {
        guard depth <= 12 else { throw Failure.invalid }
        let negative = take("-")
        if !negative { _ = take("+") }
        let number: Decimal
        if take("(") {
            number = try expression(depth: depth + 1)
            guard take(")") else { throw Failure.invalid }
        } else {
            let start = cursor
            while cursor < chars.count && "0123456789.".contains(chars[cursor]) { cursor += 1 }
            let literal = String(chars[start..<cursor])
            guard (1...14).contains(literal.count), literal.first != ".", literal.last != ".",
                  literal.filter({ $0 == "." }).count <= 1,
                  let value = Decimal(string: literal, locale: Locale(identifier: "en_US_POSIX")) else {
                throw Failure.invalid
            }
            number = value
        }
        return try checked(negative ? -number : number)
    }

    private func checked(_ value: Decimal) throws -> Decimal {
        let limit = Decimal(1_000_000_000_000_000)
        guard !value.isNaN, abs(value) <= limit, value == 0 || abs(value) >= 1 / limit else { throw Failure.invalid }
        return value
    }
}
