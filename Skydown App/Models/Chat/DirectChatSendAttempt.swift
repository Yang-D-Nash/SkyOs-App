import Foundation

/// One unconfirmed message per conversation; the store scopes its lifetime to the account.
struct DirectChatSendAttempt {
    let text: String
    let id = UUID().uuidString

    static func canSend(_ text: String) -> Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && text.utf16.count <= 2_000 &&
            !text.unicodeScalars.contains { $0.value < 32 && ![9, 10, 13].contains($0.value) }
    }

    func isConfirmed(by messages: [DirectChatMessage]) -> Bool {
        messages.contains { $0.own && $0.id.hasSuffix("_" + id) }
    }

    /// The caller applies this only after checking the original account generation.
    func projection(chatID: String, confirmedID: String, selectedID: String?,
                    messages: [DirectChatMessage], chats: [DirectChatSummary], at date: Date)
        -> (messages: [DirectChatMessage], chats: [DirectChatSummary]) {
        let nextMessages = selectedID == chatID && !messages.contains { $0.id == confirmedID }
            ? messages + [DirectChatMessage(id: confirmedID, text: text, own: true, sentAt: date)]
            : messages
        let nextChats = chats.map { chat in
            chat.id == chatID ? DirectChatSummary(id: chat.id, peer: chat.peer, status: chat.status,
                                                   incoming: chat.incoming, updatedAt: date) : chat
        }.sorted { $0.updatedAt > $1.updatedAt }
        return (nextMessages, nextChats)
    }
}

struct DirectChatOutgoingState {
    private(set) var drafts: [String: String] = [:]
    private var pending: [String: DirectChatSendAttempt] = [:]

    subscript(chatID: String) -> DirectChatSendAttempt? { pending[chatID] }

    mutating func updateDraft(chatID: String, text: String) {
        drafts[chatID] = text.isEmpty ? nil : text
    }

    mutating func begin(chatID: String, text: String) -> DirectChatSendAttempt {
        let attempt = pending[chatID] ?? DirectChatSendAttempt(text: text)
        pending[chatID] = attempt
        return attempt
    }

    mutating func confirm(chatID: String, attempt: DirectChatSendAttempt) {
        guard pending[chatID]?.id == attempt.id else { return }
        pending.removeValue(forKey: chatID)
        if drafts[chatID] == attempt.text { drafts.removeValue(forKey: chatID) }
    }

    mutating func reconcile(chatID: String, messages: [DirectChatMessage]) {
        if let attempt = pending[chatID], attempt.isConfirmed(by: messages) { confirm(chatID: chatID, attempt: attempt) }
    }
}
