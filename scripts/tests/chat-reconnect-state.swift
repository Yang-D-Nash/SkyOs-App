import Foundation

@MainActor
private final class MemoryChatService: DirectChatServing {
    var accountChanged: (() -> Void)?
    var delayProfiles = false
    var profileValue: DirectChatProfile? = .init(handle: "test_22", name: "Test")
    var profileCalls = 0
    var inboxCalls = 0
    var messageCalls = 0
    var mutationCalls = 0
    var profileReads: [CheckedContinuation<DirectChatProfile?, Error>] = []
    func setAccountChangeHandler(_ handler: (() -> Void)?) { accountChanged = handler }
    func profile() async throws -> DirectChatProfile? {
        profileCalls += 1
        if delayProfiles { return try await withCheckedThrowingContinuation { profileReads.append($0) } }
        return profileValue
    }
    func setup(handle: String, name: String) async throws { mutationCalls += 1 }
    func inbox(cursor: String?) async throws -> DirectChatPage<DirectChatSummary> { inboxCalls += 1; return .init(items: [], cursor: nil) }
    func request(handle: String) async throws { mutationCalls += 1 }
    func messages(chatID: String, cursor: String?) async throws -> DirectChatPage<DirectChatMessage> {
        messageCalls += 1
        return .init(items: [], cursor: nil)
    }
    func send(chatID: String, text: String, messageID: String) async throws -> String { mutationCalls += 1; return messageID }
    func act(_ action: String, chatID: String, reason: String?) async throws { mutationCalls += 1 }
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
        // SwiftUI onAppear and task are not ordered: a premature connect must not
        // reserve a message-less scope which deduplication mistakes for connected.
        let orderService = MemoryChatService(), orderLive = MemoryChatLive()
        let orderStore = DirectChatStore(service: orderService, liveService: orderLive)
        await orderStore.loadIfNeeded()
        orderStore.startLive(chat: chat)
        precondition(orderLive.inbox.isEmpty && orderLive.messages.isEmpty)
        await orderStore.open(chat)
        precondition(orderStore.selectedID == chat.id && !orderStore.busy)
        precondition(orderLive.inbox.count == 1 && orderLive.messages.count == 1)
        precondition(orderService.messageCalls == 0)
        orderLive.messages[0](.success(page))
        await orderStore.open(chat); orderStore.startLive(chat: chat)
        precondition(orderStore.messages.count == 1 && orderLive.messages.count == 1)
        precondition(orderService.messageCalls == 0)
        orderStore.stopLive()
        await orderStore.loadIfNeeded()
        precondition(orderService.profileCalls == 1 && orderStore.ready)
        await orderStore.open(chat)
        precondition(orderLive.messages.count == 2 && orderStore.messages.count == 1)
        await orderStore.refreshMessages(chat)
        precondition(orderService.messageCalls == 1)
        await orderStore.open(chat, older: true)
        precondition(orderService.messageCalls == 2)
        let other = DirectChatSummary(id: "other", peer: chat.peer, status: "active", incoming: false, updatedAt: Date())
        await orderStore.open(other)
        precondition(orderStore.selectedID == other.id && orderStore.messages.isEmpty)
        orderLive.messages[0](.success(page))
        precondition(orderStore.messages.isEmpty)
        orderService.accountChanged?()
        precondition(!orderStore.ready && orderStore.messages.isEmpty && orderStore.profile == nil)
        await orderStore.loadIfNeeded()
        precondition(orderService.profileCalls == 1 && !orderStore.ready)
        orderStore.updateDraft(chatID: chat.id, text: "Stale route")
        await orderStore.open(chat)
        await orderStore.setup(handle: "stale_22", name: "Stale")
        let lateSend = await orderStore.send(chat: chat, text: "Must not write")
        let lateAct = await orderStore.act("block", chat: chat)
        let lateRequest = await orderStore.request(handle: "peer_22")
        precondition(!lateSend && !lateAct && !lateRequest && orderService.mutationCalls == 0)
        precondition(orderStore.drafts.isEmpty && orderStore.selectedID == nil)
        orderStore.stopLive()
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
        precondition(!store.ready && store.profile == nil)
        let delayed = MemoryChatService(); delayed.delayProfiles = true
        let oldStore = DirectChatStore(service: delayed)
        let oldRead = Task { await oldStore.load() }
        while delayed.profileReads.isEmpty { await Task.yield() }
        delayed.accountChanged?()
        await oldStore.loadIfNeeded()
        precondition(delayed.profileCalls == 1)
        let newStore = DirectChatStore(service: delayed)
        let newRead = Task { await newStore.load() }
        while delayed.profileReads.count < 2 { await Task.yield() }
        delayed.profileReads[0].resume(returning: .init(handle: "old_a", name: "Old A"))
        await oldRead.value
        precondition(oldStore.profile == nil && !oldStore.busy && !oldStore.ready && newStore.busy)
        delayed.profileReads[1].resume(returning: .init(handle: "new_a", name: "New A"))
        await newRead.value
        precondition(newStore.profile?.handle == "new_a" && newStore.ready && !newStore.busy)
        print("Chat startup/reconnect: both appearance/selection orders, no duplicate initial message call, retained same-login return, explicit refresh/older, stale callbacks, one profile call, inbox fallback, disabled/missing profile and account reset passed; production store with memory adapters only.")
    }
}
