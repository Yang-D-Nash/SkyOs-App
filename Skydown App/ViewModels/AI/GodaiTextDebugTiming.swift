#if DEBUG
import os

/// Local debug diagnostics of state publication, not rendered frames or backend time.
@MainActor
final class GodaiTextDebugTiming {
    enum Outcome: String {
        case completed, blocked, retryable, failed, cancelled

        init(phase: BotInteractionPhase, failedRequest: Bool) {
            switch phase {
            case .blocked: self = .blocked
            case .retryable: self = .retryable
            default: self = failedRequest ? .failed : .completed
            }
        }
    }

    enum FirstSource: String { case delta, final, none }

    private static let logger = Logger(subsystem: "com.skydown.app", category: "GodaiTextTiming")
    private let now: () -> ContinuousClock.Instant
    private let record: (String) -> Void
    private let started: ContinuousClock.Instant
    private let delivery: String
    private var feedback: Int64?
    private var firstText: Int64?
    private var firstSource: FirstSource = .none
    private var finished = false

    init(streaming: Bool) {
        let clock = ContinuousClock()
        self.now = { clock.now }
        self.record = { summary in
            Self.logger.debug("\(summary, privacy: .public)")
        }
        started = clock.now
        delivery = streaming ? "stream" : "complete"
    }

    // Alternate clock and sink for an isolated, deterministic command-line probe.
    init(streaming: Bool, now: @escaping () -> ContinuousClock.Instant, record: @escaping (String) -> Void) {
        self.now = now
        self.record = record
        started = now()
        delivery = streaming ? "stream" : "complete"
    }

    func markFeedback() {
        guard !finished, feedback == nil else { return }
        feedback = elapsedMilliseconds
    }

    func markFirstText(source: FirstSource) {
        guard !finished, firstText == nil else { return }
        firstText = elapsedMilliseconds
        firstSource = source
    }

    func finish(_ outcome: Outcome) {
        guard !finished else { return }
        finished = true
        let feedbackLabel = feedback.map(String.init) ?? "-"
        let firstLabel = firstText.map(String.init) ?? "-"
        let total = elapsedMilliseconds
        record("scope=view_model delivery=\(delivery) feedback_ms=\(feedbackLabel) first_text_ms=\(firstLabel) first_source=\(firstSource.rawValue) total_ms=\(total) outcome=\(outcome.rawValue)")
    }

    private var elapsedMilliseconds: Int64 {
        let parts = started.duration(to: now()).components
        return parts.seconds * 1_000 + parts.attoseconds / 1_000_000_000_000_000
    }
}
#endif
