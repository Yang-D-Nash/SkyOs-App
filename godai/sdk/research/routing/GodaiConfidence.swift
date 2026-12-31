import GodaiSDK
/// Optional read-only interpretation of the existing router results. Never authorizes execution.
public enum GodaiConfidence {
    public enum Basis: String, Sendable {
        case command, glossary, calculation, deduction, unverified, user, history, conditional
        case missing, conflict, ambiguous, tie, tradeoff, infeasible, invalid, blocked, closed
    }

    public static func assess(_ decision: GodaiRouter.Decision) -> Basis {
        switch decision {
        case .command: return .command
        case .standard: return .unverified
        case .fact(let answer):
            return answer.status == .ok && answer.evidence == .reference && !answer.text.isEmpty &&
                !answer.source.isEmpty && !answer.revision.isEmpty ? .glossary : .missing
        case .rule(let answer):
            guard answer.status == .ok && !answer.text.isEmpty else { return .blocked }
            switch answer.evidence {
            case .calculated: return .calculation
            case .derived: return .deduction
            default: return .unverified
            }
        case .abstain(let status, let evidence):
            if status == .closed { return .closed }
            if status == .conflict || evidence == .contradiction { return .conflict }
            if status == .noMatch || evidence == .insufficient { return .missing }
            if status == .invalidInput || status == .inputLimit { return .invalid }
            return .blocked
        }
    }

    public static func assess(_ turn: GodaiContext.Turn) -> Basis {
        guard case .standard = turn.decision, let ref = turn.reference else { return assess(turn.decision) }
        return ref.source.hasPrefix("session/user/") || ref.source.hasPrefix("session/graph/") ? .user : .history
    }

    public static func assess(_ result: GodaiEntityGraph.Result) -> Basis {
        switch result {
        case .routed(let decision): return assess(decision)
        case .closed: return .closed
        case .missing: return .missing
        case .ambiguous: return .ambiguous
        case .answer(_, let path):
            if path == "session/user/dependency/scenario" { return .conditional }
            return path.hasPrefix("session/user/") ? .user : .unverified
        }
    }

    public static func assess(_ evaluation: GodaiEntityGraph.Evaluation) -> Basis {
        switch evaluation.outcome {
        case .recommended: return .conditional
        case .tie: return .tie
        case .tradeoff: return .tradeoff
        case .infeasible: return .infeasible
        case .invalid: return .invalid
        case .missing: return .missing
        case .inconsistent: return .conflict
        case .closed: return .closed
        }
    }

    /// Precision of the predicted single intent on a labeled sample, never answer correctness.
    public struct IntentEstimate: Sendable {
        public let intent: GodaiRouter.Intent
        public let correct, total: Int
        public var probability: Double { (Double(correct) + 1) / (Double(total) + 2) }
        fileprivate init(_ intent: GodaiRouter.Intent, _ correct: Int, _ total: Int) {
            self.intent = intent
            self.correct = correct
            self.total = total
        }
    }

    public struct Calibration: Sendable {
        public struct Count: Sendable {
            public let correct, total: Int
            public init(correct: Int, total: Int) { self.correct = correct; self.total = total }
        }
        private let counts: [GodaiRouter.Intent: Count]
        public init(counts: [GodaiRouter.Intent: Count]) { self.counts = counts }

        public func estimate(_ request: GodaiRouter.MultiAnalysis) -> IntentEstimate? {
            let intent = request.analysis.intent
            guard request.orderedIntents.isEmpty, case .standard = request.analysis.decision,
                  [.explanation, .creative, .translation, .summary].contains(intent),
                  let count = counts[intent], count.total >= 10, (0...count.total).contains(count.correct)
            else { return nil }
            return IntentEstimate(intent, count.correct, count.total)
        }
    }

    /// Laboratory profile only. Regenerate after router changes with confidence-checks/fit.py.
    public static let lab = Calibration(counts: [
        .explanation: .init(correct: 12, total: 15), .creative: .init(correct: 12, total: 16),
        .translation: .init(correct: 12, total: 13), .summary: .init(correct: 12, total: 13)
    ])
}
