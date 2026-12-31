import Foundation

/// SKYDOWN only. Replay at most five confirmed turns. V21 sees markers, not model replies.
enum GodaiV21Context {
    typealias Turn = (String, String)
    typealias Route = @Sendable (String, [Turn], [Turn]) async -> [Turn]

    static func route(forFreeQuestion enabled: Bool) -> Route? {
        guard enabled else { return nil }
        return { question, previous, filtered in
            await select(question, previous, filtered)
        }
    }

    @concurrent
    static func select(_ question: String, _ previous: [Turn], _ filtered: [Turn]) async -> [Turn] {
        let recent = Array(previous.suffix(5))
        guard !recent.isEmpty, question.utf8.count <= 384, question.hasSuffix("?"),
              !question.hasPrefix("#"), !question.contains(":"),
              filtered.count >= recent.count,
              zip(recent, filtered.suffix(recent.count)).allSatisfy({ $0.0 == $1.0 && $0.1 == $1.1 })
        else { return filtered }
        let language: GodaiClarifier.Language = Locale.preferredLanguages.first?.hasPrefix("de") == true ? .de : .en
        for start in recent.indices {
            guard !Task.isCancelled else { return [] }
            let seed = recent[start].0
            guard seed.utf8.count <= 384, !seed.contains(":"), !seed.hasPrefix("#"),
                  GodaiLocalEmbedding.encode(seed) != nil else { continue }
            let router = GodaiEmbeddingV21()
            defer { router.close() }
            guard case .step(.switched) = router.begin("New topic: Session", language: language),
                  router.setEmbeddedProfile("Session", description: seed) else { continue }
            var accepted = true
            for index in start..<recent.count {
                let text = recent[index].0
                guard !Task.isCancelled, text.utf8.count <= 384, !text.hasPrefix("#"), !text.contains(":"),
                      case .ready(let turn) = router.begin(text, language: language),
                      case .standard = turn.work.turn.decision, turn.depth == index - start,
                      index == start || turn.reference?.text == "turn-\(index - 1)",
                      router.finish(turn, answer: "turn-\(index)") else {
                    accepted = false
                    break
                }
            }
            guard accepted, !Task.isCancelled else { continue }
            switch router.begin(question, language: language) {
            case .ready(let next):
                guard case .standard = next.work.turn.decision, next.depth == recent.count - start,
                      next.reference?.text == "turn-\(recent.count - 1)" else { return filtered }
                return Array(filtered.suffix(next.depth))
            case .needsContext(.limit), .needsContext(.mismatch):
                return []
            default:
                return filtered
            }
        }
        return filtered
    }
}
