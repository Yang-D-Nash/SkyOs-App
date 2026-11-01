import Foundation

@main struct ArtistCreationDraftChecks {
    static func main() {
        precondition(ArtistCreationAttempt.begin(draft: "  ", isSaving: false) == nil)
        precondition(ArtistCreationAttempt.begin(draft: "Artist", isSaving: true) == nil)
        let attempt = ArtistCreationAttempt.begin(draft: " Artist ", isSaving: false)!
        precondition(attempt.name == "Artist")
        precondition(!attempt.shouldClear(currentDraft: " Artist ", succeeded: false, contextIsCurrent: true))
        precondition(attempt.shouldClear(currentDraft: " Artist ", succeeded: true, contextIsCurrent: true))
        precondition(!attempt.shouldClear(currentDraft: "Next artist", succeeded: true, contextIsCurrent: true))
        precondition(!attempt.shouldClear(currentDraft: " Artist ", succeeded: true, contextIsCurrent: false))
        precondition(ArtistCreationAttempt.begin(draft: String(repeating: "a", count: 100), isSaving: false)!.name.count == 64)
        print("Artist creation: 8 local draft-policy checks passed; no IO")
    }
}
