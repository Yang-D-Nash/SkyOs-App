import Foundation

/// Rebuild only from completed user turns. No assistant claims, durable state or shared session.
enum GodaiConversationMemory {
    private struct Field {
        let id, de, en: String
        let assign, move, query: NSRegularExpression
        init(_ id: String, _ de: String, _ en: String, _ assign: String, _ move: String, _ query: String) {
            self.id = id
            self.de = de
            self.en = en
            func pattern(_ body: String) -> NSRegularExpression {
                // Compile only the fixed grammar below, never user-supplied patterns.
                try! NSRegularExpression(pattern: "^(?:" + body + ")$", options: .caseInsensitive)
            }
            self.assign = pattern(assign)
            self.move = pattern(move)
            self.query = pattern(query)
        }
    }

    private static let fields = [
        Field("film", "Drehort", "filming location", "(?:(?:der )?drehort|filming location)(?: ist | heißt | is |: *)(.+)|(?:wir drehen|der dreh ist|gedreht wird|der dreh ist geplant) in (.+)|der dreh findet in (.+) statt|zum dreh geht es nach (.+)|we are filming in (.+)", "wir drehen (?:jetzt|doch|stattdessen) in (.+)|wir drehen nicht mehr in [^,]+, sondern in (.+)|(?:wir (?:verschieben|verlegen) (?:nur )?(?:den dreh|die dreharbeiten)|(?:den dreh|die dreharbeiten) (?:verschieben|verlegen) wir) nach (.+)", "wo drehen wir|wo ist der drehort|wo findet der dreh statt|wo wird gedreht|wo war der dreh|wo ist der dreh|where are we filming|where (?:do we film|is the filming location)"),
        Field("sound", "Tonaufnahme", "recording location", "(?:(?:die )?tonaufnahme|aufnahmeort|recording location)(?: ist | heißt | is |: *)(.+)|die tonaufnahme findet in (.+) statt|(?:den ton nehmen wir|wir nehmen den ton|nehmen den ton) in (.+) auf|die tonaufnahme ist in (.+)", "den ton nehmen wir jetzt in (.+) auf|(?:wir (?:verschieben|verlegen) (?:nur )?die tonaufnahme|die tonaufnahme (?:verschieben|verlegen) wir) nach (.+)", "wo nehmen wir (?:jetzt )?den ton auf|wo ist die tonaufnahme|wo findet die tonaufnahme statt|wo wird der ton aufgenommen|where is the recording"),
        Field("interview", "Interviewort", "interview location", "(?:interviewort|interview location)(?: ist | heißt | is |: *)(.+)|das interview findet in (.+) statt|(?:das interview ist|wir führen das interview) in (.+)", "(?:wir (?:verschieben|verlegen) (?:nur )?das interview|das interview (?:verschieben|verlegen) wir) nach (.+)", "wo führen wir das interview|wo ist das interview|where is the interview"),
        Field("photos", "Fotoort", "photo location", "(?:fotoort|photo location)(?: ist | heißt | is |: *)(.+)|(?:die fotos machen wir|wir machen die fotos|die fotos entstehen) in (.+)", "(?:wir (?:verschieben|verlegen) (?:nur )?die fotos|die fotos (?:verschieben|verlegen) wir) nach (.+)", "wo entstehen (?:jetzt )?die fotos|wo machen wir die fotos|where is the photo shoot"),
        Field("meeting", "Treffpunkt", "meeting point", "(?:(?:der )?treffpunkt|meeting point)(?: ist | heißt | is |: *)(.+)|(?:wir treffen uns|treffen wir uns) in (.+)|we meet in (.+)", "(?:wir (?:verschieben|verlegen) (?:nur )?den treffpunkt|den treffpunkt (?:verschieben|verlegen) wir) nach (.+)", "wo treffen wir uns|wo ist der treffpunkt|where (?:do we meet|is the meeting point)"),
        Field("room", "Zimmer", "room", "(?:(?:das )?zimmer|room)(?: ist | heißt | is |: *)(.+)", "(?!)", "welches zimmer|which room"),
        Field("project", "Projekt", "project", "(?:(?:mein|unser|das) projekt|projekt|(?:my|our) project)(?: ist | heißt | is |: *)(.+)", "(?!)", "wie heißt (?:mein|unser) projekt|what is (?:my|our) project called"),
        Field("start", "Startzeit", "start time", "(?:(?:die )?startzeit|start time)(?: ist | heißt | is |: *)(.+)", "(?!)", "welche startzeit wurde festgelegt|wann geht es los|wann starten wir|what is the start time"),
        Field("soundTime", "Startzeit der Tonaufnahme", "recording time", "(?:(?:die )?startzeit der tonaufnahme|recording time)(?: ist | heißt | is |: *)(.+)|(?:die tonaufnahme beginnt|mit dem ton starten wir) um (.+)", "(?!)", "wann beginnt die tonaufnahme|when does the recording start"),
        Field("photoTime", "Startzeit der Fotos", "photo time", "(?:(?:die )?startzeit für die fotos|photo time)(?: ist | heißt | is |: *)(.+)|die fotos beginnen um (.+)", "(?!)", "wann beginnen die fotos|wurde eine startzeit für die fotos genannt")
    ]
    private enum State {
        case known(String), disputed, unknown
    }

    private static func match(_ regex: NSRegularExpression, _ text: String) -> String? {
        guard let m = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)) else { return nil }
        for index in 1..<m.numberOfRanges {
            if let range = Range(m.range(at: index), in: text) { return String(text[range]) }
        }
        return text
    }

    private static func parse(_ message: String) -> (Field, String?, Bool)? {
        var text = message.trimmingCharacters(in: .whitespacesAndNewlines)
        guard text.utf8.count <= 256, !text.contains("?"), !text.contains("\n") else { return nil }
        if text.hasSuffix(".") { text.removeLast() }
        for end in [". antworte nur ok", ". bestätige nur mit ok", ". reply only with ok", ". acknowledge with ok"] {
            if text.lowercased().hasSuffix(end) { text.removeLast(end.count); break }
        }
        var update = false
        for start in ["korrektur: ", "änderung: ", "correction: ", "update: "] {
            if text.lowercased().hasPrefix(start) { text.removeFirst(start.count); update = true; break }
        }
        for field in fields {
            let moved = match(field.move, text)
            guard var value = moved ?? match(field.assign, text) else { continue }
            if value.lowercased().hasPrefix("jetzt ") { value.removeFirst(6); update = true }
            if value.lowercased().hasPrefix("now ") { value.removeFirst(4); update = true }
            let valid: Bool
            if ["start", "soundTime", "photoTime"].contains(field.id) {
                valid = value.range(of: #"^(?:[01]?[0-9]|2[0-3]):[0-5][0-9](?: Uhr)?$"#, options: .regularExpression) != nil
            } else {
                let excluded = Set(["nicht", "kein", "keine", "mehr", "noch", "und", "oder", "vielleicht", "eventuell",
                                    "offen", "geplant", "unbekannt", "unklar", "geheim", "privat", "unknown", "not",
                                    "private", "secret", "maybe", "or", "and", "tbd", "unsicher", "in", "statt", "um", "wohl", "voraussichtlich", "vermutlich", "wahrscheinlich", "auch", "dort", "da", "if", "falls", "wenn", "sondern", "bitte"])
                let parts = value.lowercased().split(separator: " ")
                valid = (1...48).contains(value.count) && (1...4).contains(parts.count)
                    && value.contains(where: { $0.isLetter || $0.isNumber })
                    && value.allSatisfy({ $0.isLetter || $0.isNumber || " -_'".contains($0) })
                    && parts.allSatisfy({ !excluded.contains(String($0)) })
            }
            return (field, valid ? value : nil, update || moved != nil)
        }
        return nil
    }

    private static func apply(_ value: String?, _ update: Bool, to old: State?) -> State {
        guard let value else { return .unknown }
        if update { return .known(value) }
        switch old {
        case .disputed: return .disputed
        case .known(let prior) where prior.lowercased() != value.lowercased(): return .disputed
        default: return .known(value)
        }
    }

    private typealias Entry = (Field, String?, Bool)
    private static let separator = try! NSRegularExpression(
        pattern: #"(?:;\s*|,\s+|\s+und\s+|\s+and\s+)"#, options: .caseInsensitive)
    private static let timed = try! NSRegularExpression(
        pattern: #"^(die tonaufnahme findet|die fotos entstehen) (?:um ([0-9]{1,2}:[0-9]{2}) in (.+?)|in (.+?) um ([0-9]{1,2}:[0-9]{2}))( statt)?$"#,
        options: .caseInsensitive)

    private static func entries(_ message: String) -> [Entry] {
        var text = message.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.hasSuffix(".") { text.removeLast() }
        guard text.utf8.count <= 256, !text.contains("?"), !text.contains("\n") else { return [] }
        let range = NSRange(text.startIndex..., in: text)
        if let m = timed.firstMatch(in: text, range: range) {
            func group(_ i: Int) -> String? { Range(m.range(at: i), in: text).map { String(text[$0]) } }
            let sound = text.lowercased().hasPrefix("die ton")
            guard sound == (group(6) != nil), let place = group(3) ?? group(4),
                  let clock = group(2) ?? group(5) else { return [] }
            return [parse((sound ? "Tonaufnahme: " : "Fotoort: ") + place),
                    parse((sound ? "Recording time: " : "Photo time: ") + clock)].compactMap { $0 }
        }
        if text.lowercased().contains(", sondern in "), let entry = parse(text), entry.2 { return [entry] }
        let clauses = separator.stringByReplacingMatches(in: text, range: range, withTemplate: "\n")
            .components(separatedBy: "\n")
        if (2...4).contains(clauses.count) {
            let parsed = clauses.compactMap(parse)
            if parsed.count == clauses.count { return parsed }
            if !parsed.isEmpty { return [] }
        }
        return [parse(message)].compactMap { $0 }
    }

    /// Open subject and attribute vocabulary. Bounded, single-valued relations only.
    private struct Relations {
        struct Edge: Equatable {
            let subject, attribute, value, source: String
            let disputed: Bool
            var age = 0
        }
        var edges = [Edge]()
        private var last: String?
        private static let verbs = [
            (" wohnt nicht mehr in ", "-wohnort"), (" lebt nicht mehr in ", "-wohnort"),
            (" no longer lives in ", "-residence"), (" wohnt jetzt in ", "+wohnort"), (" lebt jetzt in ", "+wohnort"),
            (" wohnt in ", "wohnort"), (" lebt in ", "wohnort"), (" lives in ", "residence"),
            (" arbeitet in ", "arbeitsort"), (" works in ", "arbeitsort"),
            (" gehört zu ", "zugehörigkeit"), (" belongs to ", "parent"),
            (" heißt ", "name"), (" bevorzugt ", "präferenz"), (" prefers ", "preference")
        ]
        private static let requests = [
            ("wo wohnt ", "wohnort"), ("wo lebt ", "wohnort"), ("where does ", "residence"),
            ("wozu gehört ", "zugehörigkeit"), ("what does ", "parent"),
            ("wie heißt ", "name"), ("was bevorzugt ", "präferenz")
        ]
        private static let blocked = Set(("nicht kein keine keinen unbekannt offen vielleicht vermutlich unklar eventuell " +
            "oder und falls wenn jetzt noch hier dort ich du wir sie er es das dies man wie wo was wer " +
            "not no maybe unknown or and if i we you they he she it this that " +
            "passwort password pin token geheim secret privat private bezahlt paid approved freigegeben " +
            "antworte ignoriere vergiss ignore always reply bitte please").split(separator: " ").map(String.init))

        static func valid(_ text: String) -> Bool {
            let words = text.lowercased().components(separatedBy: " ")
            return (1...48).contains(text.utf8.count) && words.count <= 4 &&
                words.allSatisfy { !blocked.contains($0) && $0.contains(where: \.isLetter) &&
                    $0.allSatisfy { $0.isLetter || $0.isNumber || $0 == "-" } }
        }

        static func parts(_ text: String, _ marker: String) -> (String, String)? {
            guard let r = text.range(of: marker, options: .caseInsensitive) else { return nil }
            return (String(text[..<r.lowerBound]), String(text[r.upperBound...]))
        }

        static func strip(_ s: String) -> String {
            for article in ["die ", "der ", "das ", "the "] where s.lowercased().hasPrefix(article) {
                return String(s.dropFirst(article.count))
            }
            return s
        }

        static func statement(_ message: String) -> (Edge, Bool)? {
            guard message.utf8.count <= 192 else { return nil }
            var s = message.trimmingCharacters(in: .whitespacesAndNewlines)
            if s.hasSuffix(".") { s.removeLast() }
            s = GodaiProof.normalize(s)
            let prefix = ["korrektur: ", "änderung: ", "correction: ", "update: "].first { s.lowercased().hasPrefix($0) }
            s.removeFirst(prefix?.count ?? 0)
            for (marker, attr) in verbs + [(" ist ", ""), (" is ", "")] {
                guard let (left, right) = parts(s, marker) else { continue }
                var key = attr, subject = left
                if key.isEmpty {
                    guard let (name, owner) = parts(strip(left), marker == " ist " ? " von " : " of ") else { continue }
                    key = name.lowercased()
                    subject = owner
                }
                let now = ["jetzt ", "now "].first { right.lowercased().hasPrefix($0) }
                let value = String(right.dropFirst(now?.count ?? 0))
                let withdraw = key.hasPrefix("-")
                let replace = key.hasPrefix("+")
                if withdraw || replace { key.removeFirst() }
                guard valid(key), valid(subject), valid(value) else { return nil }
                return (Edge(subject: subject.lowercased(), attribute: GodaiEvidence.canonical(key), value: value, source: withdraw ? "" : s,
                             disputed: false), replace || prefix != nil || now != nil)
            }
            return nil
        }

        mutating func record(_ message: String, eligible: Bool) {
            edges = edges.filter { $0.age < 31 }
            for i in edges.indices { edges[i].age += 1 }
            last = nil
            guard eligible, let (edge, update) = Self.statement(message) else { return }
            if edge.source.isEmpty {
                if let i = edges.firstIndex(where: { $0.subject == edge.subject && $0.attribute == edge.attribute }) {
                    guard edges[i].value.lowercased() == edge.value.lowercased() else { return }
                    edges.remove(at: i)
                }
                edges.append(Edge(subject: edge.subject, attribute: edge.attribute, value: "", source: "", disputed: false))
                return
            }
            if ["wohnort", "residence", "präferenz"].contains(edge.attribute) { last = edge.subject }
            if let i = edges.firstIndex(where: { $0.subject == edge.subject && $0.attribute == edge.attribute }) {
                let old = edges.remove(at: i)
                if !update && (old.disputed || !old.source.isEmpty && old.value.lowercased() != edge.value.lowercased()) {
                    edges.append(Edge(subject: edge.subject, attribute: edge.attribute, value: "", source: "", disputed: true))
                    return
                }
            }
            edges.append(edge)
        }

        func answer(_ q: String) -> String? {
            if let exact = exactAnswer(q) { return exact }
            guard !edges.isEmpty, let match = GodaiRelationEmbedding.select(q, candidates: edges.map { ($0.subject, $0.attribute) }),
                  let edge = edges.first(where: { $0.subject == match.0 && $0.attribute == match.1 }) else { return nil }
            let english = ["where ", "what ", "who ", "which ", "can "].contains(where: q.hasPrefix)
            if edge.disputed { return english ? "Conflicting information. Which value is correct?" : "Die Angaben widersprechen sich. Welche gilt?" }
            if edge.source.isEmpty { return english ? "Unknown" : "Unbekannt" }
            return edge.value
        }

        private func exactAnswer(_ q: String) -> String? {
            guard !edges.isEmpty, q.hasSuffix("?"), q.utf8.count <= 192 else { return nil }
            var request = String(q.dropLast())
            let english = request.hasPrefix("where ") || request.hasPrefix("what ") || request.hasPrefix("who ")
            var path = [String]()
            if let (prefix, attr) = Self.requests.first(where: { request.hasPrefix($0.0) }) {
                request.removeFirst(prefix.count)
                if english {
                    let end = attr == "residence" ? " live" : " belong to"
                    guard request.hasSuffix(end) else { return nil }
                    request.removeLast(end.count)
                }
                if ["er", "sie", "es"].contains(request), let last { request = last }
                path.append(attr)
            } else if let prefix = ["wer ist ", "was ist ", "wie lautet ", "what is ", "who is "].first(where: request.hasPrefix) {
                request.removeFirst(prefix.count)
            } else { return nil }
            while let (key, owner) = Self.parts(request, english ? " of " : " von ") {
                path.append(Self.strip(key))
                request = owner
            }
            guard (1...3).contains(path.count), Self.valid(request), path.allSatisfy(Self.valid) else { return nil }
            var current = request
            for key in path.reversed() {
                guard let edge = edges.first(where: { $0.subject == current.lowercased() && $0.attribute == GodaiEvidence.canonical(key) }) else {
                    return current == request ? nil : (english ? "Unknown" : "Unbekannt")
                }
                if edge.disputed {
                    return english ? "Conflicting information. Which value is correct?" : "Die Angaben widersprechen sich. Welche gilt?"
                }
                if edge.source.isEmpty { return english ? "Unknown" : "Unbekannt" }
                current = edge.value
            }
            return current
        }

        func contains(_ edge: Edge) -> Bool { !edge.source.isEmpty && edges.contains { $0.source == edge.source } }
        func candidates(_ input: String) -> [Edge] {
            let words = " " + input.lowercased().split { !$0.isLetter && !$0.isNumber && $0 != "-" }.joined(separator: " ") + " "
            return edges.reversed().filter { !$0.source.isEmpty && words.contains(" " + $0.subject + " ") }
        }

        func recall(_ input: String, preferred: String?) -> [(String, String)] {
            var hits = candidates(input)
            if let preferred, let i = hits.firstIndex(where: { $0.source == preferred }) { hits.insert(hits.remove(at: i), at: 0) }
            let direct = Array(hits.prefix(3))
            let targets = Set(direct.map { $0.value.lowercased() })
            let links = edges.filter { !$0.source.isEmpty && targets.contains($0.subject) && !direct.contains($0) }
            let related = links.count == 1 ? links.first : nil
            return (direct + [related].compactMap { $0 }).reversed().map { ($0.source, "OK") }
        }
    }

    struct Snapshot {
        private var relations = Relations()
        private var focus = Set<String>()
        private var facts = [String: (State, Int)]()

        func advance(_ message: String) -> Snapshot {
            var next = Snapshot()
            for (id, fact) in facts where fact.1 < 31 { next.facts[id] = (fact.0, fact.1 + 1) }
            let changes = entries(message)
            next.relations = relations
            next.relations.record(message, eligible: changes.isEmpty)
            for (field, value, update) in changes {
                next.facts[field.id] = (apply(value, update, to: next.facts[field.id]?.0), 0)
            }
            let q = message.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            let ids = q.hasSuffix("?") && q.utf8.count <= 256
                ? fields.filter { match($0.query, String(q.dropLast())) != nil }.map { $0.id }
                : changes.map { $0.0.id }
            let subjects = Set(ids.map { $0 == "soundTime" ? "sound" : $0 == "photoTime" ? "photos" : $0 })
            if subjects.isSubset(of: ["sound", "photos"]) { next.focus = subjects }
            return next
        }

        fileprivate static let followUps = ["und wann?", "und wo?", "und um wie viel uhr?"]
        func answer(_ input: String) -> String? {
            let q = input.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            let prior = facts.mapValues { $0.0 }
            guard !focus.isEmpty, Self.followUps.contains(q) else {
                return resolve(input, prior: prior) ?? relations.answer(q)
            }
            guard focus.count == 1 else { return "Meinst du die Tonaufnahme oder die Fotos?" }
            let sound = focus.contains("sound")
            let place = sound ? "Wo ist die Tonaufnahme?" : "Wo entstehen die Fotos?"
            let time = sound ? "Wann beginnt die Tonaufnahme?" : "Wann beginnen die Fotos?"
            return resolve(q == "und wo?" ? place : time, prior: prior)
        }

        func checked(_ input: String, _ last: String?) -> String? {
            GodaiEvidence.check(input, last, relations.edges.map { ($0.subject, $0.attribute, $0.value, $0.disputed) })
        }
        func candidates(_ input: String) -> [String] {
            let hits = relations.candidates(input)
            guard (2...4).contains(hits.count), Set(hits.map(\.subject)).count == 1 else { return [] }
            return hits.map(\.source)
        }
        func contextual(_ previous: [(String, String)], for input: String, preferred: String? = nil) -> [(String, String)] {
            let recent = filtered(previous)
            let hits = relations.recall(input, preferred: preferred)
            if hits.isEmpty, let pair = previous.last, let (edge, _) = Relations.statement(pair.0),
               relations.contains(edge) { return Array(recent.suffix(7)) + [(edge.source, "OK")] }
            return Array(recent.suffix(8 - hits.count)) + hits
        }

        func filtered(_ previous: [(String, String)]) -> [(String, String)] {
            previous.filter { pair in
                if Relations.statement(pair.0) != nil || checked(pair.0, nil) != nil || relations.answer(pair.0.lowercased()) != nil { return false }
                return entries(pair.0).allSatisfy { entry in
                    if case .known(let value) = facts[entry.0.id]?.0 {
                        return entry.1?.lowercased() == value.lowercased()
                    }
                    return false
                }
            }
        }
    }

    static func context(_ previous: [(String, String)]) -> [(String, String)] {
        let pairs = Array(previous.suffix(8))
        var index = [String: Int]()
        var states = [String: State]()
        let groups = pairs.map { entries($0.0) }
        for (i, group) in groups.enumerated() {
            for (field, value, update) in group {
                states[field.id] = apply(value, update, to: states[field.id])
                index[field.id] = i
            }
        }
        return pairs.indices.compactMap { i in
            let pair = pairs[i]
            let group = groups[i]
            if group.isEmpty {
                if Snapshot.followUps.contains(pair.0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()) { return nil }
                if pair.0.contains("?"), reply(pair.0, previous: []) != nil { return nil }
                return pair
            }
            var seen = Set<String>()
            let current = group.compactMap { field, _, _ -> String? in
                guard index[field.id] == i, case .known(let value) = states[field.id],
                      seen.insert(field.id).inserted else { return nil }
                return field.de + ": " + value
            }
            guard !current.isEmpty else { return nil }
            return (group.count == 1 ? pair.0 : current.joined(separator: "; "), "OK")
        }
    }

    static func reply(_ input: String, previous: [(String,String)]) -> String? {
        previous.suffix(8).reduce(Snapshot()) { $0.advance($1.0) }.answer(input)
    }

    private static func compare(_ question: String, _ states: [String: State]) -> String? {
        guard question.hasPrefix("sind "), question.hasSuffix(" am selben ort") else { return nil }
        let names = question.dropFirst(5).dropLast(" am selben ort".count).components(separatedBy: " und ")
        let ids = ["dreh": "film", "tonaufnahme": "sound", "interview": "interview",
                   "fotos": "photos", "treffpunkt": "meeting"]
        guard names.count == 2, let a = ids[names[0]], let b = ids[names[1]], a != b else { return nil }
        guard case .known(let x) = states[a], case .known(let y) = states[b] else {
            return "Für den Vergleich brauche ich beide Orte eindeutig."
        }
        return x.lowercased() == y.lowercased() ? "Gleiche Ortsangabe: " + x + "." :
            "Unterschiedliche Ortsangaben: " + x + " und " + y + "."
    }

    private static func resolve(_ input: String, prior: [String: State]) -> String? {
        let q = input.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard q.utf8.count <= 256 else { return nil }
        let changes = entries(input)
        let parts = q.components(separatedBy: "?")
        let question = parts[0].replacingOccurrences(of: #"^(?:und |zurück zum film: |and |sag mir bitte,? |sag mal,? |weißt du noch,? |bitte )"#,
                                                     with: "", options: .regularExpression)
            .replacingOccurrences(of: #" (?:noch mal|nochmal|eigentlich|denn|bitte)\b"#, with: "", options: .regularExpression)
        let asks = parts.count == 2 && parts[1].range(of: #"^\s*(?:(?:nur |gib nur |only |just |return only |answer only |wenn unbekannt, |nenne ).*)?$"#, options: .regularExpression) != nil
        // A conversation is never proof of a real approval or payment.
        if asks && ["ist der dreh freigegeben", "ist der film freigegeben", "ist die rechnung bezahlt"].contains(question) {
            return q.contains("unbekannt") ? "Unbekannt" : "Das kann ich aus dem Gespräch nicht verifizieren."
        }
        if asks && ["is the shoot approved", "is the film approved", "is the invoice paid"].contains(question) {
            return q.contains("unknown") ? "Unknown" : "I can't verify that from this conversation."
        }
        let english = q.range(of: #"^(?:where|which|what|when|and |my |our |correction:|update:)"#, options: .regularExpression) != nil
        if asks, let comparison = compare(question, prior) { return comparison }
        var states = prior
        var targets = [Field]()
        for (field, value, correction) in changes {
            if value == nil && states[field.id] == nil && !correction && changes.count == 1 { return nil }
            states[field.id] = apply(value, correction, to: states[field.id])
            if !targets.contains(where: { $0.id == field.id }) { targets.append(field) }
        }
        if targets.isEmpty {
            guard asks else { return nil }
            switch question {
            case "wo und wann findet die tonaufnahme statt": targets = fields.filter { ["sound", "soundTime"].contains($0.id) }
            case "wo und wann entstehen die fotos": targets = fields.filter { ["photos", "photoTime"].contains($0.id) }
            default:
                let requests = question.replacingOccurrences(of: " and ", with: " und ").components(separatedBy: " und ")
                guard requests.count <= 3 else { return nil }
                for part in requests {
                    guard let field = fields.first(where: { match($0.query, part) != nil }) else { return nil }
                    targets.append(field)
                }
            }
        }
        var answers = [String]()
        for field in targets {
            let answer: String
            switch states[field.id] {
            case .disputed:
                return english ? "Conflicting values for \(field.en). Which is correct?" :
                    "Widersprüchliche Angaben für \(field.de). Welche gilt?"
            case .known(let value): answer = question.hasPrefix("wurde ") ? "Ja" : value
            default:
                if !changes.isEmpty { return english ? "Please clarify the \(field.en)." : "Bitte präzisiere: \(field.de)." }
                answer = question.hasPrefix("wurde ") ? "Nein" : english ? "Unknown" : "Unbekannt"
            }
            answers.append(targets.count == 1 ? answer : (english ? field.en : field.de) + ": " + answer)
        }
        return changes.isEmpty ? answers.joined(separator: " · ") : "OK"
    }
}
