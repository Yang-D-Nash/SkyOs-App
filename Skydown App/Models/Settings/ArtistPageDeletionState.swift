/// Only local editor state; a confirmed result comes from the injected command, not this policy.
struct ArtistPageDeletionState {
    struct Attempt: Equatable { let token: UInt64; let documentID: String; let fingerprint: String? }
    private var generation: UInt64 = 0
    private(set) var pending: Attempt?
    private(set) var confirmed = false
    private var confirmedSource: Attempt?
    private(set) var failed = false
    var allowsEditing: Bool { pending == nil && !confirmed }

    mutating func begin(documentID: String, fingerprint: String? = nil, allowed: Bool, saveBusy: Bool) -> Attempt? {
        guard allowed, !saveBusy, allowsEditing, documentID.contains(where: { !$0.isWhitespace }) else { return nil }
        generation &+= 1
        let attempt = Attempt(token: generation, documentID: documentID, fingerprint: fingerprint)
        pending = attempt; failed = false
        return attempt
    }
    mutating func finish(_ attempt: Attempt, succeeded: Bool, targetStillMatches: Bool = true) {
        guard pending == attempt else { return }
        pending = nil; confirmed = succeeded && targetStillMatches; failed = !confirmed
        confirmedSource = confirmed ? attempt : nil
    }
    static func receiptMatches(_ attempt: Attempt, currentID: String, currentExists: Bool, currentFingerprint: String?) -> Bool {
        attempt.documentID == currentID && (!currentExists || (attempt.fingerprint != nil && attempt.fingerprint == currentFingerprint))
    }
    mutating func observeTarget(id: String, exists: Bool, fingerprint: String?) {
        guard confirmed, let confirmedSource,
              !Self.receiptMatches(confirmedSource, currentID: id, currentExists: exists, currentFingerprint: fingerprint) else { return }
        confirmed = false; self.confirmedSource = nil; failed = true
    }
    mutating func invalidate() { generation &+= 1; pending = nil; confirmed = false; confirmedSource = nil; failed = false }
}
