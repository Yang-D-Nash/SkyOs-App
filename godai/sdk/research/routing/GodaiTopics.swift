import Foundation

/// One private conversation. begin uses explicit controls. beginSemantic also uses confirmed topic profiles.
public final class GodaiTopics: @unchecked Sendable {
    public enum Problem: String, Sendable { case invalid, duplicate, full, unknown, select }
    public enum Step: Sendable {
        case switched(String), blocked(Problem), dialogue(GodaiDialogue.Step)
        case reference(GodaiCoreference.Result), closed
    }
    private final class Topic {
        let name: String
        let dialogue = GodaiDialogue()
        var profile: MeaningProfile?
        let references = GodaiCoreference()
        init(_ name: String) { self.name = name }
        func close() { dialogue.close(); references.close() }
    }

    private let lock = NSLock()
    private var recent: [Topic] = []
    private var active: Topic?
    private var prompt: GodaiClarifier.Prompt?
    private var work: GodaiDialogue.Work?
    private var proposal: GodaiEntityGraph.Proposal?
    private var choice: GodaiCoreference.Choice?
    private var closed = false
    public init() {}

    public var current: String? {
        lock.lock(); defer { lock.unlock() }
        return active?.name
    }
    public var names: [String] {
        lock.lock(); defer { lock.unlock() }
        return recent.map { $0.name }
    }

    private func interrupt() {
        if let work { _ = active?.dialogue.cancel(work) }
        if let prompt { _ = active?.dialogue.reply(prompt, answer: "cancel") }
        work = nil
        prompt = nil
        proposal = nil
        choice = nil
    }

    private func activate(_ name: String, create: Bool) -> Step {
        active = nil
        guard name.utf8.count <= 48,
              name.range(of: #"^[a-zA-Z0-9ÄÖÜäöüß][a-zA-Z0-9ÄÖÜäöüß -]*$"#, options: .regularExpression) != nil
        else { return .blocked(.invalid) }
        if let index = recent.firstIndex(where: { $0.name.lowercased() == name.lowercased() }) {
            if create { return .blocked(.duplicate) }
            let item = recent.remove(at: index)
            recent.insert(item, at: 0)
        } else {
            guard create else { return .blocked(.unknown) }
            guard recent.count < 4 else { return .blocked(.full) }
            recent.insert(Topic(name), at: 0)
        }
        active = recent[0]
        return .switched(recent[0].name)
    }

    private func control(_ raw: String) -> Step? {
        var text = raw.split(whereSeparator: { $0.isWhitespace }).joined(separator: " ")
        if let end = text.last, ".!?".contains(end) {
            text.removeLast()
            text = text.trimmingCharacters(in: .whitespaces)
        }
        let key = text.lowercased()
        if ["zurück zu", "back to", "wechsle zu", "switch to"].contains(key) {
            active = nil
            return .blocked(.invalid)
        }
        if ["vorheriges thema", "previous topic"].contains(key) {
            let index = active == nil ? 0 : 1
            guard recent.indices.contains(index) else { active = nil; return .blocked(.unknown) }
            return activate(recent[index].name, create: false)
        }
        for prefix in ["neues thema:", "new topic:", "zurück zu ", "back to ", "wechsle zu ", "switch to "] where key.hasPrefix(prefix) {
            let name = String(text.dropFirst(prefix.count)).trimmingCharacters(in: .whitespaces)
            return activate(name, create: prefix.hasSuffix(":"))
        }
        return nil
    }

    public func begin(_ text: String, language: GodaiClarifier.Language) -> Step {
        start(text, language: language, automatic: false)
    }

    /// Opt in per request. A switch and dispatch of the original request share one lock.
    public func beginAutomatic(_ text: String, language: GodaiClarifier.Language) -> Step {
        start(text, language: language, automatic: true)
    }

    /// Replaces the profile of an existing topic only after full validation.
    public func setProfile(_ name: String, concepts: [[String]] = [],
                           space: String = "", vector: [Double] = []) -> Bool {
        lock.lock(); defer { lock.unlock() }
        guard name.utf8.count <= 48,
              let topic = recent.first(where: { $0.name.lowercased() == name.lowercased() }),
              let profile = MeaningProfile(concepts, space, vector) else { return false }
        topic.profile = profile
        return true
    }

    /// The optional query vector must represent this request in the same local model space.
    public func beginSemantic(_ text: String, language: GodaiClarifier.Language,
                              space: String = "", vector: [Double] = []) -> Step {
        start(text, language: language, automatic: true, semantic: true, space: space, vector: vector)
    }

    private func start(_ text: String, language: GodaiClarifier.Language, automatic: Bool,
                       semantic: Bool = false, space: String = "", vector: [Double] = []) -> Step {
        lock.lock(); defer { lock.unlock() }
        guard !closed else { return .closed }
        interrupt()
        let decision = GodaiRouter.route(text)
        if case .standard = decision {
            if let step = control(text) { return step }
            if automatic {
                var targets = Set(TopicSignals.matches(text, names: recent.map { $0.name }))
                if semantic {
                    let profiles = recent.compactMap { topic in topic.profile.map { (topic.name, $0) } }
                    targets.formUnion(MeaningProfile.matches(text, profiles, space, vector))
                }
                if targets.count > 1 { active = nil; return .blocked(.select) }
                if let target = targets.first { _ = activate(target, create: false) }
            }
        }
        if active == nil {
            switch decision {
            case .command, .abstain: return .dialogue(.terminal(decision))
            default: break
            }
        }
        guard let active else { return .blocked(.select) }
        let result = active.references.route(text)
        if case .graph(.routed) = result {
            return record(active.dialogue.begin(text, language: language))
        }
        if case .ask(let c) = result { choice = c }
        return .reference(result)
    }

    private func record(_ step: GodaiDialogue.Step) -> Step {
        if case .ready(let w) = step { work = w }
        if case .ask(let p) = step { prompt = p }
        return .dialogue(step)
    }

    public func reply(_ item: GodaiClarifier.Prompt, answer: String) -> Step {
        lock.lock(); defer { lock.unlock() }
        guard !closed else { return .closed }
        guard prompt === item, let active else { return .dialogue(.stale) }
        prompt = nil
        return record(active.dialogue.reply(item, answer: answer))
    }

    public func finish(_ item: GodaiDialogue.Work, answer: String? = nil) -> Bool {
        lock.lock(); defer { lock.unlock() }
        guard work === item, let active else { return false }
        work = nil
        return active.dialogue.finish(item, answer: answer)
    }

    public func cancel(_ item: GodaiDialogue.Work) -> Bool {
        lock.lock(); defer { lock.unlock() }
        guard work === item, let active else { return false }
        work = nil
        return active.dialogue.cancel(item)
    }

    public func suggest(_ statement: String) -> GodaiEntityGraph.Proposal? {
        lock.lock(); defer { lock.unlock() }
        interrupt()
        proposal = active?.references.suggest(statement)
        return proposal
    }

    public func confirm(_ item: GodaiEntityGraph.Proposal) -> Bool {
        lock.lock(); defer { lock.unlock() }
        guard proposal === item, let active else { return false }
        proposal = nil
        return active.references.confirm(item)
    }

    public func selectEntities(_ names: [String]) -> Bool {
        lock.lock(); defer { lock.unlock() }
        interrupt()
        return active?.references.select(names) ?? false
    }

    public func choose(_ item: GodaiCoreference.Choice, name: String) -> Step {
        lock.lock(); defer { lock.unlock() }
        guard !closed else { return .closed }
        guard choice === item, let active else { return .reference(.stale) }
        choice = nil
        return .reference(active.references.choose(item, name: name))
    }

    public func forget(_ name: String) -> Bool {
        lock.lock(); defer { lock.unlock() }
        guard name.utf8.count <= 48,
              let index = recent.firstIndex(where: { $0.name.lowercased() == name.lowercased() }) else { return false }
        let removed = recent.remove(at: index)
        if removed === active { interrupt(); active = nil }
        removed.close()
        return true
    }

    private func reset() {
        interrupt()
        active = nil
        recent.forEach { $0.close() }
        recent.removeAll()
    }
    public func clear() { lock.lock(); defer { lock.unlock() }; reset() }
    public func close() { lock.lock(); defer { lock.unlock() }; closed = true; reset() }
}

// Whole words only. Two distinct domain terms or a direct focus phrase are required.
private enum TopicSignals {
    static let starts = ["wie ", "was ", "welche ", "welcher ", "welches ", "kannst du ", "können wir ", "überarbeite ", "ändere ", "verbessere ", "prüfe ", "erkläre ", "how ", "what ", "which ", "can you ", "can we ", "revise ", "change ", "improve ", "check ", "explain "]
    static let focus = ["wie läuft ", "wie steht es um ", "was gibt es neues bei ", "was ist mit ", "wie geht es weiter mit ", "weiter mit ", "jetzt zu ", "überarbeite ", "verbessere ", "prüfe ", "how is ", "what about ", "how about ", "what is new with ", "revise ", "improve ", "check "]
    static let articles = ["das ", "die ", "den ", "dem ", "der ", "unser ", "unsere ", "unserem ", "unserer ", "the ", "our "]
    static let excluded = Set("nicht kein keine keinen keiner keines ohne statt oder nein not never no without instead or neither weder erwähne erwähnen mention zitiere quote übersetze translate zusammenfassen summarize".components(separatedBy: " "))
    static let domains: [(Set<String>, Set<String>)] = [
        (Set("musik music soundtrack filmmusik".components(separatedBy: " ")),
         Set("melodie rhythmus takt akkorde harmonien tonart tempo bpm melody rhythm chords harmony key".components(separatedBy: " "))),
        (Set("drehbuch script screenplay".components(separatedBy: " ")),
         Set("dialog dialoge szene szenen drehbuch figur figuren handlung dialogue scene scenes character characters plot screenplay".components(separatedBy: " "))),
        (Set("kamera camera".components(separatedBy: " ")),
         Set("blende brennweite objektiv belichtung verschlusszeit aperture lens exposure shutter iso".components(separatedBy: " "))),
        (Set("schnitt editing montage".components(separatedBy: " ")),
         Set("schnitt schnitte übergang übergänge timeline rohfassung montageschnitt cuts transition transitions footage roughcut".components(separatedBy: " "))),
    ]

    static func matches(_ raw: String, names: [String]) -> [String] {
        guard !names.isEmpty, raw.utf8.count <= 384 else { return [] }
        var text = raw.split(whereSeparator: { $0.isWhitespace }).joined(separator: " ").lowercased()
        if let end = text.last, ".!?".contains(end) { text.removeLast() }
        guard text.range(of: #"^[a-z0-9äöüß -]+$"#, options: .regularExpression) != nil else { return [] }
        for polite in ["bitte ", "please "] where text.hasPrefix(polite) {
            text = String(text.dropFirst(polite.count))
        }
        let words = Set(text.components(separatedBy: " "))
        guard words.isDisjoint(with: excluded) else { return [] }
        let strong = starts.contains { text.hasPrefix($0) }
        let direct = focus.compactMap { text.hasPrefix($0) ? String(text.dropFirst($0.count)) : nil }
        var mentions = Set<String>()
        var matches: [String] = []
        for name in names {
            let key = name.lowercased()
            let domain = domains.first { $0.0.contains(key) }
            let labels = domain?.0 ?? [key]
            let hits = domain?.1.intersection(words).count ?? 0
            let named = labels.contains { (" " + text + " ").contains(" " + $0 + " ") }
            if named || hits > 0 { mentions.insert(name) }
            let focused = direct.contains { phrase in
                labels.contains(phrase) || articles.contains { article in
                    phrase.hasPrefix(article) && labels.contains(String(phrase.dropFirst(article.count)))
                }
            }
            if focused || (strong && hits >= 2) { matches.append(name) }
        }
        if matches.count == 1 && mentions.count > 1 { return [] }
        return matches
    }
}

/// Bounded, host-confirmed concepts and an optional normalized topic embedding.
private struct MeaningProfile {
    private static let excluded = Set("keinem keinerlei avoid except exclude ignorieren ignoriere answer antwort vorletzte letzte it that he she er sie".components(separatedBy: " "))
    private static let followUps = ["erkläre das", "erklär das", "fasse das zusammen", "und von", "and of", "bearbeite das", "bearbeite diesen text"]
    let groups: [String: Int]
    let space: String
    let vector: [Double]

    init?(_ concepts: [[String]], _ space: String, _ vector: [Double]) {
        guard concepts.isEmpty || (2...12).contains(concepts.count) else { return nil }
        var groups: [String: Int] = [:]
        for (index, group) in concepts.enumerated() {
            guard (1...8).contains(group.count) else { return nil }
            for term in group {
                guard term.utf8.count <= 48,
                      term.range(of: #"^[\p{L}\p{N}][\p{L}\p{M}\p{N}-]+$"#, options: .regularExpression) != nil,
                      !term.contains(where: { $0.isWhitespace }),
                      groups.updateValue(index, forKey: term.lowercased()) == nil else { return nil }
            }
        }
        guard !groups.isEmpty || !vector.isEmpty else { return nil }
        guard let normalized = Self.normalize(space, vector) else { return nil }
        self.groups = groups
        self.space = space
        self.vector = normalized
    }

    static func normalize(_ space: String, _ vector: [Double]) -> [Double]? {
        if space.isEmpty && vector.isEmpty { return [] }
        guard !space.isEmpty, space.utf8.count <= 64,
              !space.contains(where: { $0.isWhitespace }), (2...4096).contains(vector.count),
              vector.allSatisfy({ $0.isFinite }) else { return nil }
        let norm = vector.reduce(0.0) { $0 + $1 * $1 }.squareRoot()
        guard norm.isFinite, norm > 1e-12 else { return nil }
        return vector.map { $0 / norm }
    }

    static func matches(_ text: String, _ profiles: [(String, MeaningProfile)],
                        _ space: String, _ vector: [Double]) -> Set<String> {
        guard !profiles.isEmpty, text.utf8.count <= 384 else { return [] }
        var line = text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if let end = line.last, ".!?".contains(end) { line.removeLast() }
        guard line.range(of: #"^[\p{L}\p{M}\p{N} ,\t-]+$"#, options: .regularExpression) != nil else { return [] }
        let tokens = line.split(whereSeparator: { $0.isWhitespace || $0 == "," }).map(String.init)
        let normalized = tokens.joined(separator: " ")
        if followUps.contains(where: { normalized == $0 || normalized.hasPrefix($0 + " ") }) { return [] }
        // In "gibt es" the pronoun does not refer back to a previous entity.
        for i in tokens.indices where tokens[i] == "es" {
            guard i > 0, tokens[i-1] == "gibt" else { return [] }
        }
        // Preserve standalone references, allow a determiner in "for this <noun>".
        for i in tokens.indices where tokens[i] == "this" {
            guard i > 0, i + 1 < tokens.count,
                  ["for", "in", "on", "with", "of"].contains(tokens[i-1]) else { return [] }
        }
        let words = Set(tokens)
        guard words.isDisjoint(with: TopicSignals.excluded),
              words.isDisjoint(with: excluded),
              words.count >= 2 else { return [] }
        let query = normalize(space, vector) ?? []
        var targets = Set<String>()
        var scores: [(String, Double)] = []
        for (name, profile) in profiles {
            let hits = Set(words.compactMap { profile.groups[$0] })
            if hits.count >= 2 { targets.insert(name) }
            if !query.isEmpty && profile.space == space && profile.vector.count == query.count {
                let score = zip(profile.vector, query).reduce(0.0) { $0 + $1.0 * $1.1 }
                scores.append((name, score))
            }
        }
        if let best = scores.map({ $0.1 }).max(), best >= 0.80 {
            for (name, value) in scores where best - value < 0.10 { targets.insert(name) }
        }
        return targets
    }
}
