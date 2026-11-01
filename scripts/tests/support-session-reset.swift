import Foundation

@MainActor
private final class MemorySupport: SupportRequestServing, SupportConversationServing {
    var changed: (() -> Void)?
    var delayed = false
    var lists: [CheckedContinuation<[SupportRequestItem], Error>] = []
    func setAccountChangeHandler(_ handler: (() -> Void)?) { changed = handler }
    func list(queue: Bool, assigned: Bool) async throws -> [SupportRequestItem] {
        if delayed { return try await withCheckedThrowingContinuation { lists.append($0) } }
        return [SupportRequestItem(id: "ticket", title: "Private title", body: "Private body", status: "requested",
            liveRequested: false, revision: 1, createdAt: Date())]
    }
    func create(id: String, title: String, body: String, live: Bool) async throws {}
    func change(action: String, item: SupportRequestItem, targetUid: String?) async throws {}
    func messages(id: String, cursor: Int?) async throws -> SupportConversationPage {
        .init(messages: [.init(id: "message", text: "Private text", own: true, sentAt: Date())],
              cursor: 10, status: "in_progress", canSend: true)
    }
    func send(id: String, messageID: String, text: String) async throws {}
}

@main
struct SupportSessionResetChecks {
    @MainActor static func main() async {
        let service = MemorySupport()
        let requests = SupportRequestStore(service: service, queue: false)
        await requests.load()
        precondition(requests.loaded && requests.items.count == 1)
        let oldItems = requests.items
        service.changed?()
        precondition(!requests.loaded && requests.items.isEmpty && !requests.busy)
        service.delayed = true
        let old = Task { await requests.load() }
        while service.lists.count < 1 { await Task.yield() }
        service.changed?()
        let fresh = Task { await requests.load() }
        while service.lists.count < 2 { await Task.yield() }
        service.lists[0].resume(returning: oldItems)
        await old.value
        precondition(requests.items.isEmpty && requests.busy && !requests.loaded)
        service.lists[1].resume(returning: [])
        await fresh.value
        precondition(requests.loaded && !requests.busy && requests.items.isEmpty)

        let conversationService = MemorySupport()
        let conversation = SupportConversationStore(id: "ticket", service: conversationService)
        await conversation.load()
        precondition(conversation.canSend && conversation.messages.count == 1)
        conversationService.changed?()
        precondition(!conversation.canSend && conversation.messages.isEmpty && conversation.cursor == nil)
        precondition(conversation.status.isEmpty && conversation.error == nil && !conversation.busy)
        await conversation.load()
        precondition(conversation.canSend && conversation.messages.count == 1)
        print("Support production stores: private reset, reuse, stale list rejection and busy isolation passed with memory services.")
    }
}
