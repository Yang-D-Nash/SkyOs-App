import Foundation

/// UI + logic state for the **Bot** (fast creative assistant: text + image).
/// Kept separate from `AgentInteractionPhase` so flows never share one generic “busy” flag.
enum BotInteractionPhase: Equatable, Sendable {
    case idle
    case typing
    case sending
    case streaming
    case complete
    case degraded
    case blocked
    case retryable
    case faqAnswer
    case toolPending
    case ownerDiagnostic

    /// Only a completed answer may move the user out of the composer.
    /// A blocked/retryable request must leave its recovery context visible.
    var presentsCompletedAnswer: Bool { self == .complete || self == .faqAnswer }

    /// A server may return a blocked/retryable decision without throwing.
    /// Recover text only; never execute a second request or replace a newer draft.
    func draftAfterResponse(current: String, submitted: String) -> String {
        guard self == .blocked || self == .retryable,
              current.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return current }
        return submitted
    }

    /// True while a Bot request is in flight (blocks duplicate sends).
    var isBusy: Bool {
        switch self {
        case .idle, .typing, .complete, .degraded, .blocked, .retryable, .faqAnswer, .ownerDiagnostic:
            false
        case .sending, .streaming, .toolPending:
            true
        }
    }

    /// Short line for composer chrome (premium, calm).
    var composerStatusLabel: String? {
        switch self {
        case .idle:
            nil
        case .typing:
            "Bot · bereit"
        case .sending:
            "Bot · sendet"
        case .streaming:
            "Bot · Antwort entsteht"
        case .complete:
            "Bot · fertig"
        case .degraded:
            "Bot · abgesichert"
        case .blocked:
            "Bot · blockiert"
        case .retryable:
            "Bot · retry moeglich"
        case .faqAnswer:
            "Bot · FAQ-Antwort"
        case .toolPending:
            "Bot · Visual-Pipeline"
        case .ownerDiagnostic:
            "Bot · Owner-Diagnostik"
        }
    }
}
