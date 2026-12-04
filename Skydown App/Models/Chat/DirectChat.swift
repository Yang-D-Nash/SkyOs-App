import Foundation

struct DirectChatProfile {
    let handle: String
    let name: String
    var disabled: Bool = false
}

struct DirectChatSummary: Identifiable {
    let id: String
    let peer: DirectChatProfile
    let status: String
    let incoming: Bool
    let updatedAt: Date
}

struct DirectChatMessage: Identifiable {
    let id: String
    let text: String
    let own: Bool
    let sentAt: Date
}

struct DirectChatPage<Item> {
    let items: [Item]
    let cursor: String?
    /// Same-account device cache, shown at once until the server confirms (Owner 04.12.: „immer instant“).
    var cached = false
}

@MainActor
protocol DirectChatServing {
    func setAccountChangeHandler(_ handler: (() -> Void)?)
    /// The user's own profile remembered on this device; `profile()` refreshes it.
    func cachedProfile() -> DirectChatProfile?
    func profile() async throws -> DirectChatProfile?
    func setup(handle: String, name: String) async throws
    func inbox(cursor: String?) async throws -> DirectChatPage<DirectChatSummary>
    func request(handle: String) async throws
    func messages(chatID: String, cursor: String?) async throws -> DirectChatPage<DirectChatMessage>
    func send(chatID: String, text: String, messageID: String) async throws -> String
    func act(_ action: String, chatID: String, reason: String?) async throws
}

extension DirectChatServing {
    func setAccountChangeHandler(_ handler: (() -> Void)?) {}
    func cachedProfile() -> DirectChatProfile? { nil }
}

/// SDK-free, account-bound observation. Tokens are explicitly removed on background/navigation.
@MainActor
protocol DirectChatObservation: AnyObject { func cancel() }

@MainActor
protocol DirectChatLiveServing {
    func watchInbox(_ receive: @escaping (Result<DirectChatPage<DirectChatSummary>, Error>) -> Void) -> any DirectChatObservation
    func watchMessages(chatID: String,
        receive: @escaping (Result<DirectChatPage<DirectChatMessage>, Error>) -> Void) -> any DirectChatObservation
}
