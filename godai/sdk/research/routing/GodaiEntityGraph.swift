import Foundation

/// Separate, bounded private router session. Only explicit confirmation changes the graph.
public final class GodaiEntityGraph: @unchecked Sendable {
    public enum Kind: String, Sendable { case person, place, organization, object, event }
    public struct Entity: Sendable {
        public let kind: Kind
        public let name: String
    }
    public final class Proposal: Sendable {
        public let subject: Entity
        public let relation: String?
        public let target: Entity?
        fileprivate init(_ subject: Entity, _ relation: String? = nil, _ target: Entity? = nil) {
            self.subject = subject
            self.relation = relation
            self.target = target
        }
    }
    public enum Result: Sendable {
        case routed(GodaiRouter.Decision)
        case answer(String, path: String)
        case missing, ambiguous, closed
    }
    private struct Edge: Hashable {
        let from, relation, to: String
    }
    private let lock = NSLock()
    private var nodes: [String: Entity] = [:]
    private var edges = Set<Edge>()
    private var pending: Proposal?
    private var closed = false
    public init() {}

    private static let labels: [(String, Kind)] = [
        ("person: ", .person),
        ("ort: ", .place),
        ("place: ", .place),
        ("organisation: ", .organization),
        ("organization: ", .organization),
        ("gegenstand: ", .object),
        ("object: ", .object),
        ("ereignis: ", .event),
        ("event: ", .event)
    ]
    private static let patterns: [(String, String, String, Kind, Kind)] = [
        (" arbeitet bei ", "", "employer", .person, .organization),
        (" works at ", "", "employer", .person, .organization),
        (" works for ", "", "employer", .person, .organization),
        (" hat seinen sitz in ", "", "base", .organization, .place),
        (" hat ihren sitz in ", "", "base", .organization, .place),
        (" is based in ", "", "base", .organization, .place),
        (" besitzt ", "", "owns", .person, .object),
        (" owns ", "", "owns", .person, .object),
        (" besucht ", "", "attends", .person, .event),
        (" attends ", "", "attends", .person, .event),
        (" findet in ", " statt", "venue", .event, .place),
        (" takes place in ", "", "venue", .event, .place)
    ]
    private static let questions: [(String, String, String)] = [
        ("wo arbeitet ", "", "employer"),
        ("where does ", " work", "employer"),
        ("wo hat ", " seinen sitz", "base"),
        ("wo hat ", " ihren sitz", "base"),
        ("where is ", " based", "base"),
        ("was besitzt ", "", "owns"),
        ("what does ", " own", "owns"),
        ("welches ereignis besucht ", "", "attends"),
        ("which event does ", " attend", "attends"),
        ("wo findet ", " statt", "venue"),
        ("where does ", " take place", "venue"),
        ("wo hat der arbeitgeber von ", " seinen sitz", "employer/base"),
        ("where is the employer of ", " based", "employer/base"),
        ("wo findet das ereignis statt, das ", " besucht", "attends/venue"),
        ("where is the event attended by ", " held", "attends/venue"),
        ("wem gehört ", "", "owner"),
        ("who owns ", "", "owner"),
        ("wer arbeitet bei ", "", "employee"),
        ("who works at ", "", "employee"),
        ("wer besucht ", "", "participant"),
        ("who attends ", "", "participant")
    ]

    private func entity(_ name: String, _ kind: Kind) -> Entity? {
        guard name.utf8.count <= 64,
              name.range(of: #"^[\p{L}0-9][\p{L}\p{M}0-9 ’'-]*$"#, options: .regularExpression) != nil,
              !name.lowercased().split(separator: " ").contains(where: {
                  ["not","nicht","never","nie","oder","or","und","and","kein","keine"].contains(String($0))
              }) else { return nil }
        return Entity(kind: kind, name: name)
    }

    private func parse(_ raw: String) -> Proposal? {
        guard raw.utf8.count <= 256, !raw.unicodeScalars.contains(where: {
            CharacterSet.controlCharacters.contains($0) || CharacterSet.newlines.contains($0)
        }) else { return nil }
        var text = raw.split(whereSeparator: { $0.isWhitespace }).joined(separator: " ")
        if text.last == "." { text.removeLast() }
        let lower = text.lowercased()
        for (prefix, kind) in Self.labels where lower.hasPrefix(prefix) {
            guard let node = entity(String(text.dropFirst(prefix.count)), kind) else { return nil }
            return Proposal(node)
        }
        var found: Proposal?
        for (marker, suffix, relation, left, right) in Self.patterns {
            guard let r = text.range(of: marker, options: .caseInsensitive) else { continue }
            let tail = String(text[r.upperBound...])
            guard found == nil, tail.lowercased().hasSuffix(suffix),
                  !tail.lowercased().contains(marker),
                  let subject = entity(String(text[..<r.lowerBound]), left),
                  let target = entity(String(tail.dropLast(suffix.count)), right),
                  subject.name.lowercased() != target.name.lowercased() else { return nil }
            found = Proposal(subject, relation, target)
        }
        return found
    }

    public func suggest(_ statement: String) -> Proposal? {
        lock.lock(); defer { lock.unlock() }
        pending = closed ? nil : parse(statement)
        return pending
    }

    public func confirm(_ proposal: Proposal) -> Bool {
        lock.lock(); defer { lock.unlock() }
        guard !closed, pending === proposal else { return false }
        pending = nil
        var next = nodes
        for item in [proposal.subject, proposal.target].compactMap({ $0 }) {
            let key = item.name.lowercased()
            if let existing = next[key] {
                guard existing.kind == item.kind else { return false }
            } else { next[key] = item }
        }
        guard next.count <= 16, next.values.reduce(0, { $0 + $1.name.utf8.count }) <= 384 else { return false }
        if let relation = proposal.relation, let target = proposal.target {
            let edge = Edge(from: proposal.subject.name.lowercased(), relation: relation, to: target.name.lowercased())
            guard edges.count + lags.count < 24 || edges.contains(edge) else { return false }
            edges.insert(edge)
        }
        nodes = next
        return true
    }

    /// Remove one confirmed relationship, keeping both entities and their other links.
    public func unlink(_ statement: String) -> Bool {
        lock.lock(); defer { lock.unlock() }
        pending = nil
        guard !closed, let p = parse(statement), let relation = p.relation, let target = p.target else { return false }
        return edges.remove(Edge(from: p.subject.name.lowercased(), relation: relation,
                                 to: target.name.lowercased())) != nil
    }

    public func forget(_ name: String) -> Bool {
        lock.lock(); defer { lock.unlock() }
        pending = nil
        guard name.utf8.count <= 64 else { return false }
        let key = name.lowercased()
        guard nodes.removeValue(forKey: key) != nil else { return false }
        lags = lags.filter { $0.key.from != key && $0.key.to != key }
        dates.removeValue(forKey: key)
        edges = edges.filter { $0.from != key && $0.to != key }
        return true
    }

    private func reset() { pending = nil; nodes.removeAll(); edges.removeAll(); dates.removeAll(); lags.removeAll() }
    public func clear() { lock.lock(); defer { lock.unlock() }; reset() }
    public func close() { lock.lock(); defer { lock.unlock() }; closed = true; reset() }

    // Date-only values. UTC is a calendar coordinate, never the user's device clock.
    private var dates: [String: Date] = [:]
    private static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        return calendar
    }()

    private static func iso(_ day: Date) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: day)
        return String(format: "%04d-%02d-%02d", c.year!, c.month!, c.day!)
    }

    private static func day(_ text: String) -> Date? {
        guard text.utf8.count == 10, text.range(of: #"^[0-9]{4}-[0-9]{2}-[0-9]{2}$"#,
                                                options: .regularExpression) != nil else { return nil }
        let parts = text.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3, parts[0] >= 1600,
              let value = calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2])),
              iso(value) == text else { return nil }
        return value
    }

    private static func relative(_ word: String, _ base: Date) -> Date? {
        let offsets = ["gestern": -1, "yesterday": -1, "heute": 0, "today": 0, "morgen": 1, "tomorrow": 1]
        guard let n = offsets[word], let value = calendar.date(byAdding: .day, value: n, to: base),
              (1600...9999).contains(calendar.component(.year, from: value)) else { return nil }
        return value
    }

    /// Confirm only a user-approved date for an existing event. Never overwrite a conflict.
    public func confirmDate(event: String, date: String, asOf: String) -> Bool {
        lock.lock(); defer { lock.unlock() }
        guard !closed, event.utf8.count <= 64, date.utf8.count <= 10,
              let base = Self.day(asOf), let value = Self.day(date) ?? Self.relative(date.lowercased(), base)
        else { return false }
        let key = event.lowercased()
        guard nodes[key]?.kind == .event else { return false }
        if let old = dates[key] { return old == value }
        dates[key] = value
        return true
    }

    public func removeDate(event: String) -> Bool {
        lock.lock(); defer { lock.unlock() }
        guard !closed, event.utf8.count <= 64 else { return false }
        return dates.removeValue(forKey: event.lowercased()) != nil
    }

    private func temporal(_ q: String, asOf: String) -> Result? {
        guard let base = Self.day(asOf) else { return .missing }
        func answer(_ value: String, _ path: String) -> Result {
            .answer(value, path: "session/user/event/" + path)
        }
        let forms = [("wann findet ", " statt", "date"), ("when is ", "", "date"),
                     ("zeitstatus von ", "", "status"), ("event status of ", "", "status"),
                     ("wie viele tage bis ", "", "days"), ("how many days until ", "", "days")]
        for (prefix, suffix, path) in forms where q.hasPrefix(prefix) && q.hasSuffix(suffix) {
            let key = String(q.dropFirst(prefix.count).dropLast(suffix.count))
            guard let date = dates[key] else { return .missing }
            if path == "date" { return answer(Self.iso(date), path) }
            if path == "days" {
                guard date >= base, let n = Self.calendar.dateComponents([.day], from: base, to: date).day
                else { return .missing }
                return answer(String(n), path)
            }
            let de = prefix == "zeitstatus von "
            let labels = de ? ["vergangen", "heute", "zukünftig"] : ["past", "today", "future"]
            return answer(labels[date < base ? 0 : date == base ? 1 : 2], path)
        }
        for (prefix, separator) in [("was kommt zuerst: ", " oder "), ("which comes first: ", " or ")]
            where q.hasPrefix(prefix) {
            let pair = String(q.dropFirst(prefix.count)).components(separatedBy: separator)
            guard pair.count == 2, let a = dates[pair[0]], let b = dates[pair[1]] else { return .missing }
            guard a != b else { return .ambiguous }
            guard let event = nodes[a < b ? pair[0] : pair[1]] else { return .missing }
            return answer(event.name, "first")
        }
        let nextForms = [("welches ereignis besucht ", " als nächstes"), ("which event does ", " attend next")]
        let person = nextForms.first { q.hasPrefix($0.0) && q.hasSuffix($0.1) }
        let word = ["was findet gestern statt": "gestern", "was findet heute statt": "heute",
                    "was findet morgen statt": "morgen", "what happens yesterday": "yesterday",
                    "what happened yesterday": "yesterday", "what happens today": "today",
                    "what happens tomorrow": "tomorrow"][q]
        let timeline = q == "ereignisse chronologisch" || q == "event timeline"
        guard person != nil || word != nil || timeline || q == "nächstes ereignis" || q == "next event"
        else { return nil }
        var keys = nodes.compactMap { $0.value.kind == .event ? $0.key : nil }
        if let (prefix, suffix) = person {
            let key = String(q.dropFirst(prefix.count).dropLast(suffix.count))
            keys = edges.filter { $0.from == key && $0.relation == "attends" }.map { $0.to }
        }
        guard !keys.isEmpty, keys.allSatisfy({ dates[$0] != nil }) else { return .missing }
        if timeline {
            let rows = keys.map { Self.iso(dates[$0]!) + " " + nodes[$0]!.name }
            return answer(rows.sorted { $0.utf16.lexicographicallyPrecedes($1.utf16) }.joined(separator: "\n"), "timeline")
        }
        let target: Date?
        if let word {
            target = Self.relative(word, base)
        } else {
            target = keys.compactMap { dates[$0] }.filter { $0 > base }.min()
        }
        guard let target else { return .missing }
        let matches = keys.filter { dates[$0] == target }
        guard matches.count <= 1 else { return .ambiguous }
        guard let key = matches.first, let event = nodes[key] else { return .missing }
        return answer(event.name, person != nil ? "attends/next" : word != nil ? "relative" : "next")
    }

    // Directed prerequisite -> dependent, weighted in whole calendar days.
    private var lags: [Edge: Int] = [:]

    private func reachable(_ start: String, reverse: Bool = false) -> Set<String> {
        var seen: Set<String> = [start]
        var queue = [start]
        while let key = queue.popLast() {
            for edge in lags.keys where (reverse ? edge.to : edge.from) == key {
                let next = reverse ? edge.from : edge.to
                if seen.insert(next).inserted { queue.append(next) }
            }
        }
        return seen
    }

    /// The caller confirms a necessary scheduling constraint, never an inferred cause.
    public func confirmDependency(prerequisite: String, dependent: String, minimumDays: Int) -> Bool {
        lock.lock(); defer { lock.unlock() }
        guard !closed, prerequisite.utf8.count <= 64, dependent.utf8.count <= 64,
              (0...36500).contains(minimumDays) else { return false }
        let edge = Edge(from: prerequisite.lowercased(), relation: "requires", to: dependent.lowercased())
        guard nodes[edge.from]?.kind == .event, nodes[edge.to]?.kind == .event else { return false }
        if let prior = lags[edge] { return prior == minimumDays }
        guard edges.count + lags.count < 24, !reachable(edge.to).contains(edge.from) else { return false }
        lags[edge] = minimumDays
        return true
    }

    public func removeDependency(prerequisite: String, dependent: String) -> Bool {
        lock.lock(); defer { lock.unlock() }
        guard !closed, prerequisite.utf8.count <= 64, dependent.utf8.count <= 64 else { return false }
        let edge = Edge(from: prerequisite.lowercased(), relation: "requires", to: dependent.lowercased())
        return lags.removeValue(forKey: edge) != nil
    }

    public func simulateDelay(event: String, days: Int) -> Result {
        lock.lock(); defer { lock.unlock() }
        guard !closed else { return .closed }
        guard event.utf8.count <= 64 else { return .missing }
        return scenario(event.lowercased(), days)
    }

    public struct DelayOption: Sendable {
        public let event: String
        public let days: Int
        public init(event: String, days: Int) { self.event = event; self.days = days }
    }
    public enum Criterion: String, Sendable { case target, affected, total, peak }
    public enum Outcome: String, Sendable {
        case recommended, tie, tradeoff, infeasible, invalid, missing, inconsistent, closed
    }
    public struct Score: Sendable {
        public let option: DelayOption
        public let date: String
        public let eligible: Bool
        public let target, affected, total, peak: Int
        public func value(_ criterion: Criterion) -> Int {
            switch criterion {
            case .target: return target
            case .affected: return affected
            case .total: return total
            case .peak: return peak
            }
        }
    }
    public struct Evaluation: Sendable {
        public let outcome: Outcome
        public let scores: [Score]
        public let finalists: [Int]
        public var recommendation: Int? { outcome == .recommended ? finalists.first : nil }
    }

    /// All criteria are minimized. Only prioritized mode assigns significance to their order.
    public func evaluate(_ options: [DelayOption], target: String, criteria: [Criterion],
                         prioritized: Bool = false, deadline: String? = nil) -> Evaluation {
        lock.lock(); defer { lock.unlock() }
        func stop(_ outcome: Outcome) -> Evaluation {
            Evaluation(outcome: outcome, scores: [], finalists: [])
        }
        guard !closed else { return stop(.closed) }
        guard (2...8).contains(options.count), (1...4).contains(criteria.count),
              Set(criteria).count == criteria.count, target.utf8.count <= 64 else { return stop(.invalid) }
        let limit = deadline.flatMap(Self.day)
        if deadline != nil && limit == nil { return stop(.invalid) }
        let goal = target.lowercased()
        guard nodes[goal]?.kind == .event, let baseline = dates[goal] else { return stop(.missing) }
        let relevant = reachable(goal, reverse: true)
        var scores: [Score] = []
        for option in options {
            guard option.event.utf8.count <= 64, (0...36500).contains(option.days) else { return stop(.invalid) }
            let root = option.event.lowercased()
            guard nodes[root]?.kind == .event else { return stop(.missing) }
            guard relevant.contains(root) else { return stop(.invalid) }
            switch project(root, option.days) {
            case .missing: return stop(.missing)
            case .ambiguous: return stop(.inconsistent)
            case .schedule(let projected):
                guard let end = projected[goal],
                      let lag = Self.calendar.dateComponents([.day], from: baseline, to: end).day
                else { return stop(.missing) }
                var shifts: [Int] = []
                for (key, date) in projected {
                    guard let old = dates[key],
                          let delta = Self.calendar.dateComponents([.day], from: old, to: date).day
                    else { return stop(.missing) }
                    if delta > 0 { shifts.append(delta) }
                }
                scores.append(Score(option: option, date: Self.iso(end), eligible: limit.map { end <= $0 } ?? true,
                                    target: lag, affected: shifts.count, total: shifts.reduce(0,+), peak: shifts.max() ?? 0))
            }
        }
        let eligible = scores.indices.filter { scores[$0].eligible }
        func beats(_ a: Int, _ b: Int) -> Bool {
            var better = false
            for key in criteria {
                let x = scores[a].value(key), y = scores[b].value(key)
                if x == y { continue }
                if prioritized { return x < y }
                if x > y { return false }
                better = true
            }
            return better
        }
        let winners = eligible.filter { i in !eligible.contains { beats($0, i) } }
        let outcome: Outcome
        if let first = winners.first {
            let equal = winners.allSatisfy { i in criteria.allSatisfy { scores[i].value($0) == scores[first].value($0) } }
            outcome = winners.count == 1 ? .recommended : (equal ? .tie : .tradeoff)
        } else { outcome = .infeasible }
        return Evaluation(outcome: outcome, scores: scores, finalists: winners)
    }

    private enum Projection { case missing, ambiguous, schedule([String: Date]) }
    private func scenario(_ root: String, _ days: Int) -> Result {
        guard days > 0 else { return .missing }
        switch project(root, days) {
        case .missing: return .missing
        case .ambiguous: return .ambiguous
        case .schedule(let projected):
            let rows = projected.map { key, date in
                Self.iso(dates[key]!) + " -> " + Self.iso(date) + " " + nodes[key]!.name
            }
            return .answer(rows.sorted { $0.utf16.lexicographicallyPrecedes($1.utf16) }.joined(separator: "\n"),
                           path: "session/user/dependency/scenario")
        }
    }

    private func project(_ root: String, _ days: Int) -> Projection {
        guard (0...36500).contains(days), nodes[root]?.kind == .event else { return .missing }
        let downstream = reachable(root)
        var needed = downstream
        for key in downstream { needed.formUnion(reachable(key, reverse: true)) }
        guard needed.allSatisfy({ dates[$0] != nil }) else { return .missing }
        let constraints = lags.filter { needed.contains($0.key.to) }
        for (edge, lag) in constraints {
            guard let gap = Self.calendar.dateComponents([.day], from: dates[edge.from]!, to: dates[edge.to]!).day,
                  gap >= lag else { return .ambiguous }
        }
        func plus(_ day: Date, _ n: Int) -> Date? {
            guard let shifted = Self.calendar.date(byAdding: .day, value: n, to: day),
                  Self.calendar.component(.year, from: shifted) <= 9999 else { return nil }
            return shifted
        }
        guard let shifted = plus(dates[root]!, days) else { return .missing }
        var projected = dates
        projected[root] = shifted
        var remaining = downstream
        // Topological propagation. The latest prerequisite wins at a join.
        while !remaining.isEmpty {
            let ready = remaining.filter { key in
                !constraints.keys.contains { $0.to == key && remaining.contains($0.from) }
            }
            guard !ready.isEmpty else { return .ambiguous }
            for key in ready {
                for (edge, lag) in constraints where edge.to == key {
                    guard let earliest = plus(projected[edge.from]!, lag) else { return .missing }
                    projected[key] = max(projected[key]!, earliest)
                }
                remaining.remove(key)
            }
        }
        return .schedule(projected.filter { downstream.contains($0.key) })
    }

    private func dependencyQuery(_ q: String) -> Result? {
        for (prefix, suffix, reverse) in [("was hängt von ", " ab", false), ("what depends on ", "", false),
                                         ("wovon hängt ", " ab", true), ("what does ", " depend on", true)]
            where q.hasPrefix(prefix) && q.hasSuffix(suffix) {
            let key = String(q.dropFirst(prefix.count).dropLast(suffix.count))
            let scope = reachable(key, reverse: reverse)
            let links = lags.compactMap { edge, lag -> String? in
                guard scope.contains(edge.from), scope.contains(edge.to) else { return nil }
                return nodes[edge.from]!.name + " -> " + nodes[edge.to]!.name + " (+" + String(lag) + "d)"
            }
            guard !links.isEmpty else { return .missing }
            return .answer(links.sorted { $0.utf16.lexicographicallyPrecedes($1.utf16) }.joined(separator: "\n"),
                           path: reverse ? "session/user/dependency/upstream" : "session/user/dependency/downstream")
        }
        for (prefix, marker, suffix) in [("was passiert, wenn sich ", " um ", " verzögert"),
                                         ("what if ", " is delayed by ", "")] where q.hasPrefix(prefix) && q.hasSuffix(suffix) {
            let pair = String(q.dropFirst(prefix.count).dropLast(suffix.count)).components(separatedBy: marker)
            guard pair.count == 2 else { continue }
            let tokens = pair[1].split(separator: " ")
            let units = prefix == "what if " ? ["day","days"] : ["tag","tage"]
            guard tokens.count == 2, units.contains(String(tokens[1])), tokens[0].utf8.count <= 5,
                  tokens[0].utf8.allSatisfy({ (48...57).contains($0) }), let days = Int(tokens[0]) else { return .missing }
            return scenario(pair[0], days)
        }
        return nil
    }

    public func routeDependencies(_ original: String) -> Result {
        dispatch(original, asOf: nil, dependencies: true)
    }

    public func route(_ original: String) -> Result { dispatch(original, asOf: nil) }
    public func route(_ original: String, asOf: String) -> Result { dispatch(original, asOf: asOf) }

    private func dispatch(_ original: String, asOf: String?, dependencies: Bool = false) -> Result {
        lock.lock(); defer { lock.unlock() }
        guard !closed else { return .closed }
        let decision = GodaiRouter.route(original)
        guard case .standard = decision else { return .routed(decision) }
        let q = original.split(whereSeparator: { $0.isWhitespace }).joined(separator: " ")
            .lowercased().trimmingCharacters(in: CharacterSet(charactersIn: ".?!"))
        if dependencies, let result = dependencyQuery(q) { return result }
        if let asOf, let result = temporal(q, asOf: asOf) { return result }
        guard let (prefix, suffix, path) = Self.questions.last(where: { q.hasPrefix($0.0) && q.hasSuffix($0.1) })
        else { return .routed(decision) }
        var key = String(q.dropFirst(prefix.count).dropLast(suffix.count))
        guard nodes[key] != nil else { return .missing }
        let inverse = ["owner":"owns", "employee":"employer", "participant":"attends"]
        for part in path.split(separator: "/") {
            let hop = String(part)
            let matches = edges.compactMap { edge -> String? in
                if let reverse = inverse[hop] { return edge.relation == reverse && edge.to == key ? edge.from : nil }
                return edge.relation == hop && edge.from == key ? edge.to : nil
            }
            guard matches.count <= 1 else { return .ambiguous }
            guard let next = matches.first else { return .missing }
            key = next
        }
        guard let value = nodes[key] else { return .missing }
        return .answer(value.name, path: "session/user/" + path)
    }
}
