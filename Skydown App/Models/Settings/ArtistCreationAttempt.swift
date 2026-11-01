import Foundation

struct ArtistCreationAttempt: Hashable {
    let draft: String
    let name: String
    static func begin(draft: String, isSaving: Bool) -> Self? {
        let name = String(draft.trimmingCharacters(in: .whitespacesAndNewlines).prefix(64))
        guard !isSaving, !name.isEmpty else { return nil }
        return Self(draft: draft, name: name)
    }
    func shouldClear(currentDraft: String, succeeded: Bool, contextIsCurrent: Bool) -> Bool {
        succeeded && contextIsCurrent && currentDraft == draft
    }
}
