import Foundation

@MainActor
private final class MemoryChatService: DirectChatServing {
    var accountChanged: (() -> Void)?
    var delayProfiles = false
    var profileValue: DirectChatProfile? = .init(handle: "test_22", name: "Test")
    var profileCalls = 0
    var inboxCalls = 0
    var profileReads: [CheckedContinuation<DirectChatProfile?, Error>] = []
    func setAccountChangeHandler(_ handler: (() -> Void)?) { accountChanged = handler }
    func profile() async throws -> DirectChatProfile? {
        profileCalls += 1
        if delayProfiles { return try await withCheckedThrowingContinuation { profileReads.append($0) } }
        return profileValue
    }
    func setup(handle: String, name: String) async throws {}
    func inbox(cursor: String?) async throws -> DirectChatPage<DirectChatSummary> { inboxCalls += 1; return .init(items: [], cursor: nil) }
    func request(handle: String) async throws {}
    func messages(chatID: String, cursor: String?) async throws -> DirectChatPage<DirectChatMessage> { .init(items: [], cursor: nil) }
    func send(chatID: String, text: String, messageID: String) async throws -> String { messageID }
    func act(_ action: String, chatID: String, reason: String?) async throws {}
}

@MainActor
private final class MemoryObservation: DirectChatObservation {
    var cancelled = false
    func cancel() { cancelled = true }
}

@MainActor
private final class MemoryChatLive: DirectChatLiveServing {
    // Deliberately retain callbacks after cancellation to simulate queued late responses.
    var inbox: [(Result<DirectChatPage<DirectChatSummary>, Error>) -> Void] = []
    var messages: [(Result<DirectChatPage<DirectChatMessage>, Error>) -> Void] = []
    var tokens: [MemoryObservation] = []
    var failImmediately = false
    func watchInbox(_ receive: @escaping (Result<DirectChatPage<DirectChatSummary>, Error>) -> Void) -> any DirectChatObservation {
        inbox.append(receive)
        let token = MemoryObservation(); tokens.append(token)
        if failImmediately { receive(.failure(CancellationError())) }
        return token
    }
    func watchMessages(chatID: String, receive: @escaping (Result<DirectChatPage<DirectChatMessage>, Error>) -> Void) -> any DirectChatObservation {
        messages.append(receive)
        let token = MemoryObservation(); tokens.append(token); return token
    }
}

@main
struct ChatReconnectStateChecks {
    @MainActor static func main() async {
        let startupService = MemoryChatService()
        let startupLive = MemoryChatLive()
        let startup = DirectChatStore(service: startupService, liveService: startupLive)
        await startup.load()
        precondition(startup.ready && !startup.busy && !startup.inboxLoaded)
        precondition(startupService.profileCalls == 1 && startupService.inboxCalls == 0)
        startup.startLive(); startup.startLive()
        precondition(startupLive.inbox.count == 1 && startup.inboxLoading)
        startupLive.inbox[0](.success(.init(items: [], cursor: nil)))
        precondition(startup.inboxLoaded && !startup.inboxLoading && startup.liveConnected)
        startup.stopLive()
        await startup.refreshInbox()
        precondition(startupService.inboxCalls == 1 && startup.inboxLoaded)
        startupService.profileValue = .init(handle: "test_22", name: "Test", disabled: true)
        await startup.load(); startup.startLive()
        precondition(!startup.inboxLoaded && !startup.liveConnected && startupLive.inbox.count == 1)
        startupService.profileValue = nil
        await startup.load()
        precondition(startup.ready && startup.profile == nil && !startup.inboxLoaded)
        startupService.accountChanged?()
        precondition(!startup.ready && !startup.inboxLoaded && !startup.inboxLoading)
        let manualService = MemoryChatService()
        let manual = DirectChatStore(service: manualService)
        await manual.load()
        precondition(manualService.inboxCalls == 1 && manual.inboxLoaded && manual.ready)
        let epoch = DirectChatAccountEpoch(uid: "A")
        let oldA = epoch.capture(uid: "A")!
        epoch.observe(uid: "B"); epoch.observe(uid: "A")
        precondition(!epoch.accepts(uid: "A", epoch: oldA))
        let newA = epoch.capture(uid: "A")!
        epoch.observe(uid: "A")
        precondition(epoch.accepts(uid: "A", epoch: newA))
        epoch.observe(uid: nil)
        precondition(epoch.capture(uid: "A") == nil)
        epoch.observe(uid: "A")
        precondition(!epoch.accepts(uid: "A", epoch: newA))
        let live = MemoryChatLive()
        let service = MemoryChatService()
        let store = DirectChatStore(service: service, liveService: live)
        let chat = DirectChatSummary(id: "test-chat", peer: .init(handle: "peer_22", name: "Peer"),
            status: "active", incoming: false, updatedAt: Date())
        let page = DirectChatPage(items: [DirectChatMessage(id: "message", text: "Test", own: false, sentAt: Date())], cursor: nil)
        await store.load()
        await store.open(chat)
        store.updateDraft(chatID: chat.id, text: "Unsent draft")
        store.startLive(chat: chat)
        store.startLive(chat: chat)
        precondition(live.inbox.count == 1 && live.messages.count == 1)
        store.stopLive(ifChatID: nil)
        precondition(live.tokens.allSatisfy { !$0.cancelled })
        let firstInbox = live.inbox[0]
        let firstMessages = live.messages[0]
        firstMessages(.success(page))
        precondition(store.liveConnected && store.messages.count == 1)
        firstInbox(.failure(URLError(.notConnectedToInternet)))
        precondition(!store.inboxLoaded && !store.inboxLoading)
        precondition(!store.liveConnected && store.messages.isEmpty && live.tokens.allSatisfy(\.cancelled))
        firstMessages(.success(page))
        precondition(!store.liveConnected && store.messages.isEmpty)
        precondition(store.drafts[chat.id] == "Unsent draft")
        store.startLive(chat: chat)
        live.messages[1](.success(page))
        precondition(store.liveConnected && store.messages.count == 1)
        firstInbox(.failure(URLError(.notConnectedToInternet)))
        precondition(store.liveConnected && store.messages.count == 1)
        live.messages[1](.failure(URLError(.notConnectedToInternet)))
        live.inbox[1](.success(.init(items: [chat], cursor: nil)))
        precondition(!store.liveConnected && store.chats.isEmpty)
        precondition(store.drafts[chat.id] == "Unsent draft")
        store.stopLive()
        live.failImmediately = true
        store.startLive(chat: chat)
        precondition(!store.liveConnected && live.tokens.last?.cancelled == true)
        precondition(store.drafts[chat.id] == "Unsent draft")
        service.accountChanged?()
        precondition(store.profile == nil && store.selectedID == nil && !store.ready)
        precondition(store.messages.isEmpty && store.chats.isEmpty && store.drafts.isEmpty)
        precondition(!store.busy && !store.sending && store.error == nil)
        await store.load()
        precondition(store.ready && store.profile != nil)
        service.delayProfiles = true
        let oldRead = Task { await store.load() }
        while service.profileReads.count < 1 { await Task.yield() }
        service.accountChanged?()
        let newRead = Task { await store.load() }
        while service.profileReads.count < 2 { await Task.yield() }
        service.profileReads[0].resume(returning: .init(handle: "old_a", name: "Old A"))
        await oldRead.value
        precondition(store.profile == nil && store.busy && !store.ready)
        service.profileReads[1].resume(returning: .init(handle: "new_a", name: "New A"))
        await newRead.value
        precondition(store.profile?.handle == "new_a" && store.ready && !store.busy)
        print("Chat startup/reconnect: one profile call, no duplicate initial inbox call/listener, real empty state, manual fallback, disabled/missing profile, scoped navigation, stale replies and account reset passed; production store with memory adapters only.")
    }
}
