@main struct ArtistPageDeletionChecks {
    static func main() {
        var state = ArtistPageDeletionState()
        precondition(state.begin(documentID: "page", allowed: false, saveBusy: false) == nil)
        precondition(state.begin(documentID: "page", allowed: true, saveBusy: true) == nil)
        precondition(state.begin(documentID: " \n", allowed: true, saveBusy: false) == nil)
        let first = state.begin(documentID: "page", allowed: true, saveBusy: false)!
        precondition(!state.allowsEditing && state.begin(documentID: "page", allowed: true, saveBusy: false) == nil)
        state.finish(first, succeeded: false)
        precondition(state.failed && !state.confirmed && state.allowsEditing)
        let retry = state.begin(documentID: "page", allowed: true, saveBusy: false)!
        state.finish(first, succeeded: true)
        precondition(state.pending == retry && !state.confirmed)
        state.finish(retry, succeeded: true)
        precondition(state.confirmed && !state.failed && !state.allowsEditing)
        precondition(state.begin(documentID: "page", allowed: true, saveBusy: false) == nil)
        state.invalidate()
        let current = state.begin(documentID: "other", allowed: true, saveBusy: false)!
        state.finish(retry, succeeded: true)
        precondition(state.pending == current && !state.confirmed)
        state.finish(current, succeeded: false)
        precondition(state.allowsEditing && state.failed)
        let versioned = state.begin(documentID: "page", fingerprint: "version-1", allowed: true, saveBusy: false)!
        precondition(ArtistPageDeletionState.receiptMatches(versioned, currentID: "page", currentExists: true, currentFingerprint: "version-1"))
        precondition(!ArtistPageDeletionState.receiptMatches(versioned, currentID: "page", currentExists: true, currentFingerprint: "version-2"))
        precondition(!ArtistPageDeletionState.receiptMatches(versioned, currentID: "other", currentExists: false, currentFingerprint: nil))
        precondition(ArtistPageDeletionState.receiptMatches(versioned, currentID: "page", currentExists: false, currentFingerprint: nil))
        state.finish(versioned, succeeded: true, targetStillMatches: false)
        precondition(!state.confirmed && state.failed && state.allowsEditing)
        let observed = state.begin(documentID: "page", fingerprint: "version-1", allowed: true, saveBusy: false)!
        state.finish(observed, succeeded: true)
        state.observeTarget(id: "page", exists: false, fingerprint: nil)
        precondition(state.confirmed)
        state.observeTarget(id: "page", exists: true, fingerprint: "recreated-version")
        precondition(!state.confirmed && state.allowsEditing && state.failed)
        print("Artist deletion policy: authorization/save exclusion, one pending attempt, unconfirmed failure, stale completion and confirmed-state lock passed. No real deletion.")
    }
}
