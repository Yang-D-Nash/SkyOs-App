import Foundation

/// One private conversation. Only the current work item can commit an answer.
public final class GodaiDialogue: @unchecked Sendable {
    public enum Phase: String, Sendable { case idle, asking, awaiting, closed }
    public final class Work: Sendable {
        public let turn: GodaiContext.Turn
        public let intents: [GodaiRouter.Intent]
        fileprivate init(_ turn: GodaiContext.Turn, _ intents: [GodaiRouter.Intent]) {
            self.turn = turn
            self.intents = intents
        }
    }
    public enum Step: Sendable {
        case ask(GodaiClarifier.Prompt), ready(Work), terminal(GodaiRouter.Decision)
        case cancelled, stale, closed
    }

    private let lock = NSLock()
    private let context = GodaiContext(compression: true)
    private let clarifier = GodaiClarifier()
    private var active: Work?
    private var state = Phase.idle
    public init() {}

    public var phase: Phase {
        lock.lock(); defer { lock.unlock() }
        return state
    }

    /// Explicit new request, superseding any prompt or unfinished work.
    public func begin(_ text: String, language: GodaiClarifier.Language) -> Step {
        lock.lock(); defer { lock.unlock() }
        if state == .closed { return .closed }
        if let active { context.cancel(active.turn) }
        active = nil
        let result = clarifier.begin(text, language: language)
        if case .routed(let request) = result {
            let ordered = request.orderedIntents
            return prepare(text, ordered.isEmpty ? [request.analysis.intent] : ordered)
        }
        return resolve(result)
    }

    public func reply(_ prompt: GodaiClarifier.Prompt, answer: String) -> Step {
        lock.lock(); defer { lock.unlock() }
        return resolve(clarifier.reply(prompt, answer: answer))
    }

    private func resolve(_ result: GodaiClarifier.Result) -> Step {
        switch result {
        case .ask(let prompt): state = .asking; return .ask(prompt)
        case .selected(let intent, let text): return prepare(text, [intent])
        case .cancelled: state = .idle; return .cancelled
        case .closed: return .closed
        case .stale, .routed: return .stale
        }
    }

    private func prepare(_ text: String, _ intents: [GodaiRouter.Intent]) -> Step {
        let turn = context.begin(text)
        let work: Work
        switch turn.decision {
        case .command, .abstain:
            state = .idle
            return .terminal(turn.decision)
        case .fact, .rule: work = Work(turn, [])
        case .standard: work = Work(turn, intents)
        }
        active = work
        state = .awaiting
        return .ready(work)
    }

    @discardableResult public func finish(_ work: Work, answer: String? = nil) -> Bool {
        lock.lock(); defer { lock.unlock() }
        guard active === work else { return false }
        active = nil
        state = .idle
        return context.finish(work.turn, answer: answer)
    }

    @discardableResult public func cancel(_ work: Work) -> Bool {
        lock.lock(); defer { lock.unlock() }
        guard active === work else { return false }
        context.cancel(work.turn)
        active = nil
        state = .idle
        return true
    }

    public func clear() {
        lock.lock(); defer { lock.unlock() }
        guard state != .closed else { return }
        active = nil
        clarifier.clear()
        context.clear()
        state = .idle
    }

    public func close() {
        lock.lock(); defer { lock.unlock() }
        active = nil
        clarifier.close()
        context.close()
        state = .closed
    }
}
