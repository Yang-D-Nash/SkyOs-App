import Foundation

/// One private conversation. V6 uses the unchanged V5 vector space.
public final class GodaiEmbeddingV6: @unchecked Sendable {
    public final class Request: Sendable {
        public let work: GodaiDialogue.Work
        public let topic: String
        public let reference: GodaiContext.Reference?
        public let vector: [Double]?
        public let depth: Int
        fileprivate init(_ work: GodaiDialogue.Work, _ topic: String, _ reference: GodaiContext.Reference?,
                         _ vector: [Double]?, _ depth: Int) {
            self.work = work
            self.topic = topic
            self.reference = reference
            self.vector = vector
            self.depth = depth
        }
    }
    public enum Result: Sendable {
        case ready(Request), step(GodaiTopics.Step), needsContext
    }
    private struct Frame {
        let reference: GodaiContext.Reference
        let vector: [Double]
        let depth: Int
    }
    private let lock = NSLock()
    private let topics = GodaiTopics()
    private var frames: [String: Frame] = [:]
    private var profiles: [String: [Double]] = [:]
    private var pending: Request?
    public init() {}

    public var current: String? { topics.current }
    public var names: [String] { topics.names }

    public func setEmbeddedProfile(_ name: String, description: String) -> Bool {
        lock.lock(); defer { lock.unlock() }
        guard name.utf8.count <= 48, let vector = GodaiLocalEmbedding.encode(description),
              topics.setProfile(name, space: GodaiLocalEmbedding.space, vector: vector) else { return false }
        let key = name.lowercased()
        profiles[key] = vector
        frames[key] = nil
        if let item = pending, item.topic.lowercased() == key {
            _ = topics.cancel(item.work)
            pending = nil
        }
        return true
    }

    private static let followUps: Set<String> = [
        "wie lange dauert das", "wie lange dauert es", "wie lange noch", "wie oft",
        "und dann", "und danach", "wie geht es weiter", "warum", "wieso", "weshalb",
        "wie mache ich das", "wie funktioniert das", "wie verhindere ich das",
        "was brauche ich dafür", "was passiert dann", "geht das auch anders",
        "und wenn das nicht klappt", "kannst du das genauer erklären", "was meinst du damit",
        "how long does that take", "how long does it take", "how often", "and then", "what next",
        "what happens next", "why", "how do i do that", "how does that work", "how can i prevent that",
        "what do i need for that", "is there another way", "what if that fails", "what do you mean",
        "wie lange dauert so etwas", "wie viel zeit braucht das", "wie viel zeit muss ich dafür einplanen",
        "was mache ich danach", "was ist der nächste schritt", "was kommt danach", "woran liegt das",
        "wie kann ich das ändern", "wie kann ich das vermeiden", "was könnte ich stattdessen tun",
        "was bedeutet das", "gibt es dafür eine alternative", "geht das auch schneller",
        "how long will it take", "how long should that take", "how much time do i need for that",
        "what should i do next", "what comes after that", "what is the next step", "why is that",
        "how can i fix that", "how can i avoid that", "what does that mean", "can i do that faster",
        "is there an alternative", "what else can i try"
    ]
    private enum Link { case none, previous, cue(String) }
    private static func link(_ text: String) -> Link {
        guard text.utf8.count <= 112 else { return .none }
        var q = text.lowercased().precomposedStringWithCanonicalMapping
            .split(whereSeparator: { $0.isWhitespace }).joined(separator: " ")
        if let last = q.last, ".!?".contains(last) { q.removeLast() }
        for prefix in ["und ", "and ", "also ", "so ", "bitte ", "please "] where q.hasPrefix(prefix) {
            let tail = String(q.dropFirst(prefix.count))
            if followUps.contains(tail) { return .previous }
        }
        for suffix in [" ungefähr", " genau", " eigentlich", " normalerweise", " in etwa", " roughly", " exactly", " usually", " please"] where q.hasSuffix(suffix) {
            if followUps.contains(String(q.dropLast(suffix.count))) { return .previous }
        }
        if followUps.contains(q) { return .previous }
        for prefix in ["und die ", "und der ", "und das ", "und ", "was ist mit ", "and the ", "and ", "what about the ", "what about "] where q.hasPrefix(prefix) {
            let word = String(q.dropFirst(prefix.count))
            if word.count >= 3 && word.allSatisfy({ $0.isLetter }) { return .cue(word) }
        }
        return .none
    }

    // A single word is only evidence inside an established dialogue.
    private static let words: [String: Substring] = Dictionary(uniqueKeysWithValues:
        GodaiEmbeddingWeights.data.split(separator: "\n").map { line in
            let pair = line.split(separator: " ", maxSplits: 1)
            return (String(pair[0]), pair[1])
        })
    private static func contextWord(_ word: String) -> [Double]? {
        guard let row = words[word] else { return nil }
        let v = row.split(separator: " ").compactMap { Double($0) }
        let norm = similarity(v, v).squareRoot()
        guard v.count == GodaiLocalEmbedding.dimensions, norm > 0 else { return nil }
        return v.map { $0 / norm }
    }

    private static func similarity(_ a: [Double], _ b: [Double]) -> Double {
        zip(a,b).reduce(0.0) { $0 + $1.0 * $1.1 }
    }

    public func begin(_ text: String, language: GodaiClarifier.Language) -> Result {
        lock.lock(); defer { lock.unlock() }
        pending = nil
        let link = Self.link(text)
        let before = topics.current
        let step = topics.beginEmbedded(text, language: language)
        return wrap(step, before == topics.current ? link : .none)
    }

    public func reply(_ prompt: GodaiClarifier.Prompt, answer: String) -> Result {
        lock.lock(); defer { lock.unlock() }
        return wrap(topics.reply(prompt, answer: answer), .none)
    }

    private func wrap(_ step: GodaiTopics.Step, _ link: Link) -> Result {
        guard case .dialogue(.ready(let work)) = step, let topic = topics.current else {
            switch step {
            case .dialogue(.terminal), .dialogue(.ask), .reference:
                if let name = topics.current { frames[name.lowercased()] = nil }
            default: break
            }
            return .step(step)
        }
        let key = topic.lowercased()
        let previous = frames.removeValue(forKey: key)
        var ref = work.turn.reference
        var vector: [Double]?
        var depth = 0
        if case .standard(let original) = work.turn.decision {
            vector = GodaiLocalEmbedding.encode(original)
            if let v = vector, let profile = profiles[key], Self.similarity(v,profile) < 0.80 {
                vector = nil
            }
            func missing() -> Result {
                _ = topics.cancel(work)
                return .needsContext
            }
            switch link {
            case .none: break
            default:
                guard let previous, previous.depth < 2 else { return missing() }
                vector = previous.vector
                if case .cue(let word) = link {
                    guard let cue = Self.contextWord(word),
                          Self.similarity(cue, previous.vector) >= 0.80 else { return missing() }
                    let mixed = zip(previous.vector, cue).map { $0 * 3 + $1 }
                    let norm = Self.similarity(mixed, mixed).squareRoot()
                    vector = mixed.map { $0 / norm }
                }
                ref = previous.reference
                depth = previous.depth + 1
            }
        }
        let item = Request(work, topic, ref, vector, depth)
        pending = item
        return .ready(item)
    }

    public func finish(_ item: Request, answer: String? = nil) -> Bool {
        lock.lock(); defer { lock.unlock() }
        guard pending === item else { return false }
        pending = nil
        guard topics.finish(item.work, answer: answer) else { return false }
        if let answer, let vector = item.vector {
            let ref = GodaiContext.Reference(text: answer, source: "", revision: "")
            frames[item.topic.lowercased()] = Frame(reference: ref, vector: vector, depth: item.depth)
        }
        return true
    }
    public func cancel(_ item: Request) -> Bool {
        lock.lock(); defer { lock.unlock() }
        guard pending === item else { return false }
        pending = nil
        return topics.cancel(item.work)
    }
    public func forget(_ name: String) -> Bool {
        lock.lock(); defer { lock.unlock() }
        guard topics.forget(name) else { return false }
        let key = name.lowercased()
        frames[key] = nil
        profiles[key] = nil
        if pending?.topic.lowercased() == key { pending = nil }
        return true
    }
    private func reset() { pending = nil; frames.removeAll(); profiles.removeAll() }
    public func clear() { lock.lock(); defer { lock.unlock() }; reset(); topics.clear() }
    public func close() { lock.lock(); defer { lock.unlock() }; reset(); topics.close() }
}
