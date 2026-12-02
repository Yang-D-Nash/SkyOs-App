import Foundation

@MainActor private final class MemoryModeration: ChatModerationServing {
    var changed: (() -> Void)?
    var failList = false
    var delayWrite = false
    var waiter: CheckedContinuation<Void, Error>?
    var writes: [(String, Int, String)] = []
    func setAccessChangeHandler(_ handler: (() -> Void)?) { changed = handler }
    func reports(cursor: String?) async throws -> DirectChatPage<ChatReport> {
        if failList { throw NSError(domain: "memory-list", code: 1) }
        return .init(items: [], cursor: nil)
    }
    func detail(id: String) async throws -> ChatReport { report(id) }
    func resolve(id: String, revision: Int, decision: String, note: String) async throws {
        writes.append((id, revision, note))
        if delayWrite { try await withCheckedThrowingContinuation { waiter = $0 } }
    }
    func report(_ id: String, revision: Int = 3) -> ChatReport {
        .init(id: id, reason: "Test", status: "open", createdAt: Date(timeIntervalSince1970: 1), revision: revision, decision: nil, note: nil, excerpt: [])
    }
}

@main struct ModerationWriteChecks {
    @MainActor static func main() async {
        let source = MemoryModeration(), store: ChatModerationStore
        store = ChatModerationStore(service: source)
        await store.open(id: "first")
        precondition(store.detail?.id == "first")
        let wrong = await store.resolve(report: source.report("first", revision: 2), decision: "dismiss", note: "checked")
        precondition(!wrong && source.writes.isEmpty)
        let blank = await store.resolve(report: source.report("first"), decision: "dismiss", note: " ")
        precondition(!blank && source.writes.isEmpty)
        source.delayWrite = true; source.failList = true
        let saving = Task { await store.resolve(report: source.report("first"), decision: "dismiss", note: "checked") }
        while source.waiter == nil { await Task.yield() }
        let duplicate = await store.resolve(report: source.report("first"), decision: "dismiss", note: "checked")
        precondition(!duplicate && source.writes.count == 1)
        source.waiter?.resume(); source.waiter = nil
        let acknowledged = await saving.value
        precondition(acknowledged && store.resolutionConfirmed && store.detail == nil && store.error != nil && !store.busy)
        await store.load()
        precondition(!store.resolutionConfirmed)

        let delayed = MemoryModeration(), scoped: ChatModerationStore
        scoped = ChatModerationStore(service: delayed)
        await scoped.open(id: "old"); delayed.delayWrite = true
        let old = Task { await scoped.resolve(report: delayed.report("old"), decision: "suspend", note: "old note") }
        while delayed.waiter == nil { await Task.yield() }
        delayed.changed?()
        await scoped.open(id: "new")
        delayed.waiter?.resume(); delayed.waiter = nil
        let stale = await old.value
        precondition(!stale && !scoped.resolutionConfirmed && scoped.detail?.id == "new" && !scoped.busy)
        precondition(scoped.accessRevision == 1 && delayed.writes.count == 1)
        print("Moderation actual-store checks passed: frozen revision, invalid note, duplicate save, receipt before failed refresh and stale account response. Memory transport only.")
    }
}
