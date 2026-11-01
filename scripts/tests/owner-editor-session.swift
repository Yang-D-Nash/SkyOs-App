import Foundation

@MainActor private final class MemoryModeration: ChatModerationServing {
    var changed: (() -> Void)?
    var replies: [CheckedContinuation<DirectChatPage<ChatReport>, Error>] = []
    func setAccessChangeHandler(_ handler: (() -> Void)?) { changed = handler }
    func reports(cursor: String?) async throws -> DirectChatPage<ChatReport> {
        try await withCheckedThrowingContinuation { replies.append($0) }
    }
    func detail(id: String) async throws -> ChatReport { fatalError("Detail not needed in this scenario") }
    func resolve(id: String, revision: Int, decision: String, note: String) async throws {}
}
@MainActor private final class MemoryOperations: ChatOperationsServing {
    var changed: (() -> Void)?
    var replies: [CheckedContinuation<ChatOperationsSnapshot, Error>] = []
    func setAccessChangeHandler(_ handler: (() -> Void)?) { changed = handler }
    func perform(action: String, revision: Int?, policy: [String: Int]?, note: String?) async throws -> ChatOperationsSnapshot {
        try await withCheckedThrowingContinuation { replies.append($0) }
    }
}
@main struct OwnerEditorSessionChecks {
    @MainActor static func snapshot(_ revision: Int) -> ChatOperationsSnapshot {
        .init(revision: revision, enabled: true, moderationReady: true, deletionReady: true, lockdown: false,
            policy: [:], day: "test", actions: nil, sendAttempts: nil, observedAt: Date())
    }
    @MainActor static func main() async {
        let service = MemoryModeration()
        let store = ChatModerationStore(service: service)
        let old = Task { await store.load() }
        while service.replies.count < 1 { await Task.yield() }
        service.changed?()
        let fresh = Task { await store.load() }
        while service.replies.count < 2 { await Task.yield() }
        service.replies[0].resume(returning: .init(items: [], cursor: "old-cursor"))
        await old.value
        precondition(!store.loaded && store.cursor == nil && store.busy)
        service.replies[1].resume(returning: .init(items: [], cursor: nil))
        await fresh.value
        precondition(store.loaded && !store.busy)

        let operations = MemoryOperations()
        let editor = ChatOperationsStore(service: operations)
        let initial = Task { await editor.perform("status") }
        while operations.replies.count < 1 { await Task.yield() }
        operations.replies[0].resume(returning: snapshot(1))
        let initialAccepted = await initial.value
        precondition(initialAccepted)
        let save = Task { await editor.perform("policy", policy: [:], note: "test") }
        while operations.replies.count < 2 { await Task.yield() }
        operations.changed?()
        precondition(editor.snapshot == nil && !editor.busy)
        let reload = Task { await editor.perform("status") }
        while operations.replies.count < 3 { await Task.yield() }
        operations.replies[1].resume(returning: snapshot(2))
        let oldAccepted = await save.value
        precondition(!oldAccepted && editor.snapshot == nil && editor.busy)
        operations.replies[2].resume(returning: snapshot(3))
        let reloaded = await reload.value
        precondition(reloaded && editor.snapshot?.revision == 3 && !editor.busy)
        print("Production owner stores: access reset, stale list/cursor rejection, stale save not reported as success, new request busy protected. Memory services only.")
    }
}
