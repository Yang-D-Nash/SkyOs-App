import Foundation

/// UI admission only. This is neither order idempotency nor payment confirmation.
struct CartReviewSubmissionState {
    enum Phase: Equatable { case ready, submitting, needsReview, completed }
    let contextID: String
    private(set) var phase: Phase = .ready
    private var attemptID: String?
    var canConfirm: Bool { phase == .ready && !contextID.isEmpty }
    var canDismiss: Bool { phase != .submitting }
    var isSubmitting: Bool { phase == .submitting }
    var requiresReview: Bool { phase == .needsReview }

    mutating func start(attemptID: String) -> Bool {
        guard canConfirm, !attemptID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return false }
        self.attemptID = attemptID
        phase = .submitting
        return true
    }

    @discardableResult
    mutating func finish(contextID: String, attemptID: String, completed: Bool) -> Bool {
        guard self.contextID == contextID, phase == .submitting, self.attemptID == attemptID else { return false }
        self.attemptID = nil
        phase = completed ? .completed : .needsReview
        return true
    }

    mutating func invalidate() { attemptID = nil; phase = .needsReview }
}
