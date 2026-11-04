import Foundation

/// A UI/session lease, not an authentication token or a Firestore document payload.
struct AIConversationTitleTarget: Equatable {
    let userID: String
    let source: String
    let sessionID: UUID
    let epoch: String
    let conversationRevision: Int
}

struct AIConversationTitleReceipt: Equatable {
    let title: String
    let updatedAt: Date
}

enum AIConversationTitleWriteResult: Equatable {
    case confirmed(AIConversationTitleReceipt)
    case conflict(AIConversationTitleReceipt?)
}

enum AIConversationTitleWriteError: LocalizedError {
    case verificationUnavailable
    var errorDescription: String? {
        "Cloud-Schreibvorgang bestätigt, der aktuelle Stand konnte aber nicht nachgeladen werden. Dein Entwurf bleibt erhalten. Bitte den Cloudstand erneut prüfen."
    }
}

protocol AIConversationTitleWriting {
    /// Online transaction and server read-back only. Never an offline queued write.
    func rename(target: AIConversationTitleTarget, expectedTitle: String,
                title: String, lease: AIConversationTitleLease) async throws -> AIConversationTitleWriteResult
}

/// Synchronously revocable from the feature actor and safely readable inside transaction retries.
final class AIConversationTitleLease: @unchecked Sendable {
    private let lock = NSLock()
    private var valid = true
    var isCurrent: Bool { lock.withLock { valid } }
    func invalidate() { lock.withLock { valid = false } }
}

enum AIConversationTitleState: Equatable {
    case idle, pending
    case confirmed(AIConversationTitleReceipt)
    case failed(String)
    case conflict(AIConversationTitleReceipt?)

    var isPending: Bool { self == .pending }
}

enum AIConversationTitleInput {
    static func normalized(_ title: String) -> String? {
        let value = title.trimmingCharacters(in: .whitespacesAndNewlines)
        return (1...120).contains(value.utf16.count) ? value : nil
    }
}
