import Foundation

/// A pending/failed display turn is not a history entry or a provider idempotency key.
struct GodaiTransientTurn {
    let prompt: String
    let mode: AIComposerMode
    let userID: UUID
    let assistantID: UUID

    func contains(_ id: UUID) -> Bool { id == userID || id == assistantID }
}

struct GodaiConversationDraft {
    let text: String
    let mode: AIComposerMode
}
