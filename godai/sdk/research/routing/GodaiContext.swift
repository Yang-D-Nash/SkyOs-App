import Foundation
import GodaiSDK

/// One instance per private conversation. No persistence or background work.
public final class GodaiContext: @unchecked Sendable {
    public struct Reference: Sendable {
        public let text: String
        public let source: String
        public let revision: String
    }
    public final class Turn: Sendable {
        public let decision: GodaiRouter.Decision
        public let reference: Reference?
        fileprivate let capital: Bool
        fileprivate init(_ decision: GodaiRouter.Decision, _ reference: Reference? = nil, capital: Bool = false) {
            self.decision = decision
            self.reference = reference
            self.capital = capital
        }
    }

    public enum Field: String, Sendable { case title, genre, characters }
    // One film per session. Edges address positions in the confirmed character list.
    private let relationships: Bool
    private var roles: [Int: String] = [:]
    private var roleBytes: Int { roles.values.reduce(0) { $0 + $1.utf8.count } }

    private func cast() -> [String] {
        guard let list = fields[.characters] else { return [] }
        let names = list.replacingOccurrences(of: #"(?i) (und|and) "#, with: ",", options: .regularExpression)
            .components(separatedBy: ",").map { $0.trimmingCharacters(in: .whitespaces) }
        guard names.count <= 8, Set(names.map { $0.lowercased() }).count == names.count,
              names.allSatisfy({ $0.range(of: #"^[\p{L}0-9][\p{L}\p{M}0-9 ’'-]*$"#,
                                          options: .regularExpression) != nil }) else { return [] }
        return names
    }

    /// One confirmed story role per character. Remove the old role before replacing it.
    @discardableResult public func rememberRole(character: String, role: String) -> Bool {
        lock.lock(); defer { lock.unlock() }
        guard relationships, !closed, fields[.title] != nil, validField(character), validField(role),
              let index = cast().firstIndex(where: { $0.lowercased() == character.lowercased() }) else { return false }
        let label = role.trimmingCharacters(in: .whitespaces)
        if let old = roles[index] { return old.utf8.elementsEqual(label.utf8) }
        guard roleBytes + label.utf8.count <= 96 else { return false }
        roles[index] = label
        dropTurns()
        return true
    }

    @discardableResult public func forgetRole(character: String) -> Bool {
        lock.lock(); defer { lock.unlock() }
        guard validField(character), let index = cast().firstIndex(where: { $0.lowercased() == character.lowercased() }),
              roles.removeValue(forKey: index) != nil else { return false }
        dropTurns()
        return true
    }

    private func relationship(_ query: String, original: String, decision: GodaiRouter.Decision) -> Turn? {
        let q = query.trimmingCharacters(in: CharacterSet(charactersIn: ".?!"))
        let patterns = [
            ("welche rolle hat ", "", "character/role"), ("what role does ", " have", "character/role"),
            ("welche figur hat die rolle ", "", "role/character"), ("who has the role ", "", "role/character"),
            ("in welchem film kommt ", " vor", "character/film"), ("which film features ", "", "character/film"),
            ("welches genre hat der film mit ", "", "character/film/genre"),
            ("what genre is the film featuring ", "", "character/film/genre"),
            ("welches genre hat der film mit der rolle ", "", "role/character/film/genre"),
            ("what genre is the film with the role ", "", "role/character/film/genre")
        ]
        guard let (prefix, suffix, path) = patterns.last(where: { q.hasPrefix($0.0) }) else { return nil }
        let missing = Turn(.abstain(.noMatch, .insufficient))
        guard q.hasSuffix(suffix), let title = fields[.title] else { return missing }
        let key = String(q.dropFirst(prefix.count).dropLast(suffix.count))
        let names = cast()
        let result: String?
        if path.hasPrefix("role/") {
            let matches = roles.filter { $0.value.lowercased() == key }
            guard matches.count <= 1 else { return Turn(.abstain(.conflict, .none)) }
            guard let index = matches.first?.key, names.indices.contains(index) else { return missing }
            result = path == "role/character" ? names[index] : fields[.genre]
        } else {
            guard let index = names.firstIndex(where: { $0.lowercased() == key }) else { return missing }
            switch path {
            case "character/role": result = roles[index]
            case "character/film": result = title
            default: result = fields[.genre]
            }
        }
        guard let text = result else { return missing }
        guard original.utf8.count + text.utf8.count <= 768 else { return Turn(.abstain(.inputLimit, .none)) }
        return Turn(decision, Reference(text: text, source: "session/graph/" + path, revision: ""))
    }

    private let semanticMemory: Bool
    private var fields: [Field: String] = [:]
    private var fieldBytes: Int { roleBytes + fields.values.reduce(0) { $0 + $1.utf8.count } }

    private static func topic(_ query: String) -> Field? {
        switch query {
        case "wie heißt unser film", "wie heisst unser film", "wie lautet der filmtitel",
             "wie heißt der film", "was ist der filmtitel", "what is the film title",
             "what is our film called", "what is the title of our film": return .title
        case "welches genre hat unser film", "welches genre hat der film", "was ist das genre",
             "what genre is our film", "what is the genre": return .genre
        case "wer sind die hauptfiguren", "wer ist die hauptfigur", "wer sind unsere hauptfiguren",
             "who are the main characters", "who is the main character": return .characters
        default: return nil
        }
    }

    /// Proposal only. Nothing is retained until remember is called separately.
    public func suggest(_ statement: String) -> (field: Field, value: String)? {
        lock.lock(); defer { lock.unlock() }
        guard semanticMemory, !closed, statement.utf8.count <= 256 else { return nil }
        let forms: [(Field, [String])] = [
            (.title, ["filmtitel: ", "unser film heißt ", "unser film heisst ", "der film heißt ", "film title: ", "our film is called ", "the film is called "]),
            (.genre, ["genre: ", "das genre ist ", "the genre is "]),
            (.characters, ["hauptfiguren: ", "die hauptfigur ist ", "die hauptfiguren sind ", "main characters: ", "the main character is ", "the main characters are "])
        ]
        let lower = statement.lowercased()
        for (field, starts) in forms {
            guard let prefix = starts.first(where: { lower.hasPrefix($0) }) else { continue }
            var value = String(statement.dropFirst(prefix.count)).trimmingCharacters(in: .whitespaces)
            if value.hasSuffix(".") { value.removeLast() }
            guard validField(value), value.rangeOfCharacter(from: CharacterSet(charactersIn: "?!;:.")) == nil,
                  !value.lowercased().split(whereSeparator: { $0.isWhitespace }).contains(where: {
                      ["nicht", "kein", "keine", "not", "oder", "or"].contains(String($0))
                  }) else { return nil }
            return (field, value)
        }
        return nil
    }

    private func validField(_ value: String) -> Bool {
        guard value.utf8.count <= 96, !value.unicodeScalars.contains(where: {
            CharacterSet.controlCharacters.contains($0) || CharacterSet.newlines.contains($0)
        }) else { return false }
        let text = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return !text.isEmpty && !text.hasPrefix("#")
    }

    /// Host-confirmed private input only. Never call this on generated text.
    @discardableResult public func remember(_ field: Field, value: String) -> Bool {
        lock.lock(); defer { lock.unlock() }
        guard semanticMemory, !closed, validField(value) else { return false }
        let text = value.trimmingCharacters(in: .whitespacesAndNewlines)
        if let old = fields[field] {
            if old.utf8.elementsEqual(text.utf8) { return true }
            if relationships && field == .title { fields.removeAll() }
            if field == .title || field == .characters { roles.removeAll() }
            dropTurns()
        }
        guard var raw = unpack() else { reset(); return false }
        fields[field] = text
        pending = nil
        linked = false
        while payload.count + fieldBytes > 384 {
            raw.removeFirst(history.removeFirst().bytes)
            payload = compression ? Self.pack(raw) : raw
        }
        return true
    }

    @discardableResult public func forget(_ field: Field) -> Bool {
        lock.lock(); defer { lock.unlock() }
        guard fields.removeValue(forKey: field) != nil else { return false }
        if relationships && field == .title { fields.removeAll() }
        if field == .title || field == .characters { roles.removeAll() }
        // Old free-form replies may quote this value.
        dropTurns()
        return true
    }

    private let lock = NSLock()
    // The byte budget applies to the payload, not metadata or temporary buffers.
    private struct Entry {
        let source, revision: String
        let capital: Bool
        let bytes: Int
    }
    private let compression: Bool
    private var history: [Entry] = []
    private var payload: [UInt8] = []

    public struct Usage: Sendable {
        public let turns, originalBytes, storedBytes, fieldCount, priorityBytes: Int
    }
    public var usage: Usage {
        lock.lock(); defer { lock.unlock() }
        return Usage(turns: history.count, originalBytes: fieldBytes + history.reduce(0) { $0 + $1.bytes },
                     storedBytes: payload.count + fieldBytes, fieldCount: fields.count, priorityBytes: fieldBytes)
    }

    // NUL is excluded on input. A zero marker carries a two-byte distance and one-byte length.
    private static func pack(_ raw: [UInt8]) -> [UInt8] {
        var latest = [Int](repeating: -1, count: 512)
        var packed: [UInt8] = []
        var i = 0
        while i < raw.count {
            if i + 5 <= raw.count {
                let key = (Int(raw[i]) * 31 + Int(raw[i+1]) * 17 + Int(raw[i+2])) & 511
                let prior = latest[key]
                latest[key] = i
                if prior >= 0 {
                    var n = 0
                    while n < 255 && i+n < raw.count && raw[prior+n] == raw[i+n] { n += 1 }
                    if n >= 5 {
                        let distance = i - prior
                        packed += [0, UInt8(distance >> 8), UInt8(distance & 255), UInt8(n)]
                        i += n
                        continue
                    }
                }
            }
            packed.append(raw[i])
            i += 1
        }
        return packed
    }

    private func unpack() -> [UInt8]? {
        if !compression { return payload }
        let limit = history.reduce(0) { $0 + $1.bytes }
        var raw: [UInt8] = []
        raw.reserveCapacity(limit)
        var i = 0
        while i < payload.count {
            if payload[i] != 0 {
                raw.append(payload[i])
                i += 1
            } else {
                guard i+3 < payload.count else { return nil }
                let distance = Int(payload[i+1]) * 256 + Int(payload[i+2])
                let n = Int(payload[i+3])
                guard distance > 0, distance <= raw.count, n >= 5, raw.count+n <= limit else { return nil }
                for _ in 0..<n { raw.append(raw[raw.count-distance]) }
                i += 4
            }
        }
        return raw.count == limit ? raw : nil
    }

    private var pending: Turn?
    private var linked = false
    private var closed = false

    public convenience init() { self.init(compression: false) }
    public convenience init(compression: Bool) { self.init(compression: compression, semanticMemory: false) }
    public convenience init(compression: Bool, semanticMemory: Bool) {
        self.init(compression: compression, semanticMemory: semanticMemory, graph: false)
    }
    public init(compression: Bool, semanticMemory: Bool, graph: Bool) {
        relationships = semanticMemory && graph
        self.compression = compression
        self.semanticMemory = semanticMemory
    }

    public var count: Int {
        lock.lock(); defer { lock.unlock() }
        return history.count
    }

    public func clear() {
        lock.lock(); defer { lock.unlock() }
        reset()
    }

    public func close() {
        lock.lock(); defer { lock.unlock() }
        closed = true
        reset()
    }

    private func reset() {
        roles.removeAll()
        fields.removeAll()
        dropTurns()
    }

    private func dropTurns() {
        history.removeAll()
        payload = []
        pending = nil
        linked = false
    }

    /// A newer request invalidates any unfinished turn.
    public func begin(_ original: String) -> Turn {
        lock.lock(); defer { lock.unlock() }
        if closed { return Turn(.abstain(.closed, .none)) }
        let canLink = linked
        linked = false
        pending = nil
        let decision = GodaiRouter.route(original)
        func start(_ turn: Turn) -> Turn {
            switch turn.decision {
            case .fact, .rule, .standard: pending = turn
            default: break
            }
            return turn
        }
        if case .command = decision { return Turn(decision) }
        if case .abstain = decision { return Turn(decision) }
        let q = original.split(whereSeparator: { $0.isWhitespace }).joined(separator: " ").lowercased()
        switch decision {
        case .fact:
            return start(Turn(decision, capital: q.contains("hauptstadt") || q.contains("capital of ")))
        case .standard: break
        default: return start(Turn(decision))
        }
        let missing = Turn(.abstain(.noMatch, .insufficient))
        if relationships, let turn = relationship(q, original: original, decision: decision) {
            return start(turn)
        }
        if semanticMemory, let field = Self.topic(q.trimmingCharacters(in: CharacterSet(charactersIn: ".?!"))) {
            guard let text = fields[field] else { return missing }
            guard original.utf8.count + text.utf8.count <= 768 else { return Turn(.abstain(.inputLimit, .none)) }
            let ref = Reference(text: text, source: "session/user/" + field.rawValue, revision: "")
            return start(Turn(decision, ref))
        }
        if q.hasPrefix("und von ") || q.hasPrefix("and of ") {
            guard canLink, history.last?.capital == true else { return missing }
            let question = (q.hasPrefix("und von ") ? "Hauptstadt " : "Capital ") + String(q.dropFirst(4))
            let lookup = GodaiRouter.route(String(question))
            if case .fact = lookup { return start(Turn(lookup, capital: true)) }
            if case .abstain = lookup { return Turn(lookup) }
            return missing
        }
        let key = q.trimmingCharacters(in: CharacterSet(charactersIn: ".?!"))
        let offset: Int
        switch key {
        case "erkläre das", "erklär das", "erkläre das genauer", "fasse das zusammen",
             "übersetze das ins englische", "übersetze das ins deutsche", "explain that",
             "explain it", "summarize that", "translate that into english", "translate that into german":
            offset = 1
        case "erkläre die vorletzte antwort", "explain the second last answer":
            offset = 2
        default:
            let forms = [("erkläre die antwort von vor ", " runden"), ("explain the answer ", " turns ago")]
            guard let (prefix, suffix) = forms.first(where: { key.hasPrefix($0.0) && key.hasSuffix($0.1) })
            else { return start(Turn(decision)) }
            let digit = key.dropFirst(prefix.count).dropLast(suffix.count)
            guard digit.utf8.count == 1, let n = Int(digit), (1...8).contains(n) else { return missing }
            offset = n
        }
        guard canLink, offset <= history.count else { return missing }
        let index = history.count - offset
        let entry = history[index]
        guard original.utf8.count + entry.bytes <= 768 else { return Turn(.abstain(.inputLimit, .none)) }
        let startByte = history.prefix(index).reduce(0) { $0 + $1.bytes }
        guard let raw = unpack(), let text = String(bytes: raw[startByte..<(startByte+entry.bytes)], encoding: .utf8)
        else { reset(); return missing }
        let ref = Reference(text: text, source: entry.source, revision: entry.revision)
        return start(Turn(decision, ref))
    }

    /// Call once after successful local completion. Only standard accepts host text.
    @discardableResult public func finish(_ turn: Turn, answer: String? = nil) -> Bool {
        lock.lock(); defer { lock.unlock() }
        guard !closed, pending === turn else { return false }
        pending = nil
        let ref: Reference
        switch turn.decision {
        case .fact(let a), .rule(let a):
            guard answer == nil else { return false }
            ref = Reference(text: a.text, source: a.source, revision: a.revision)
        case .standard:
            guard let answer else { return false }
            ref = Reference(text: answer, source: "", revision: "")
        default: return false
        }
        guard ref.text.utf8.count <= 384, !ref.text.utf8.contains(0),
              ref.text.contains(where: { !$0.isWhitespace }) else { return false }
        guard var raw = unpack() else { reset(); return false }
        let capacity = 384 - fieldBytes
        let saved = history
        raw.append(contentsOf: ref.text.utf8)
        history.append(Entry(source: ref.source, revision: ref.revision, capital: turn.capital, bytes: ref.text.utf8.count))
        // Rebuild after eviction so references can never retain removed answers.
        while true {
            if history.count <= 8 {
                let next = compression ? Self.pack(raw) : raw
                if next.count <= capacity { payload = next; break }
            }
            if history.count == 1 { history = saved; return false }
            raw.removeFirst(history.removeFirst().bytes)
        }
        linked = true
        return true
    }

    public func cancel(_ turn: Turn) {
        lock.lock(); defer { lock.unlock() }
        if pending === turn { pending = nil }
    }
}
