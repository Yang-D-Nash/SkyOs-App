import Foundation

/// Actual notification store with in-memory replies only; no provider or database initialization.
@MainActor
private final class MemoryNotificationService: AppNotificationServing {
    struct Failure: LocalizedError { var errorDescription: String? { "Simulated response failure" } }
    let item = AppNotificationItem(id: "event", title: "Update", body: "Details", category: "orders",
        reference: "order", createdAt: Date(timeIntervalSince1970: 1), read: false)
    var page: AppNotificationPage { .init(items: [item], preferences: ["chats": false, "orders": false, "support": false], revision: 1, enabled: true, before: "next") }
    var delayLoads = false
    var loads: [CheckedContinuation<AppNotificationPage, Error>] = []
    var loadCount = 0
    var resolveCount = 0
    var readCount = 0
    var failResolve = false
    var failRead = false
    var delayResolve = false
    var resolveWaiter: CheckedContinuation<AppNotificationTarget, Error>?
    var delaySave = false
    var saveWaiter: CheckedContinuation<Int, Error>?
    func load(before: String?) async throws -> AppNotificationPage {
        loadCount += 1
        if delayLoads { return try await withCheckedThrowingContinuation { loads.append($0) } }
        return page
    }
    func save(preferences: [String: Bool], revision: Int) async throws -> Int {
        if delaySave { return try await withCheckedThrowingContinuation { saveWaiter = $0 } }
        return revision + 1
    }
    func resolve(id: String) async throws -> AppNotificationTarget {
        resolveCount += 1
        if failResolve { throw Failure() }
        if delayResolve { return try await withCheckedThrowingContinuation { resolveWaiter = $0 } }
        return .init(type: "order", reference: "order", chat: nil)
    }
    func markRead(id: String) async throws { readCount += 1; if failRead { throw Failure() } }
}

@main
struct NotificationInboxRecoveryChecks {
    @MainActor static func main() async {
        let source = MemoryNotificationService()
        let store = AppNotificationStore(service: source)
        await store.load()
        source.failRead = true
        let unconfirmedRead = await store.open(id: "event")
        precondition(unconfirmedRead == nil && store.readWarning != nil && !store.items[0].read)
        precondition(store.takePendingTarget()?.reference == "order" && store.takePendingTarget() == nil)
        precondition(source.resolveCount == 1 && source.readCount == 1)
        source.failRead = false
        let opened = await store.open(id: "event")
        precondition(opened?.reference == "order" && store.items[0].read && store.readWarning == nil)

        let denied = MemoryNotificationService()
        denied.failResolve = true
        let deniedStore = AppNotificationStore(service: denied)
        let unavailable = await deniedStore.open(id: "event")
        precondition(unavailable == nil && deniedStore.error != nil && denied.readCount == 0)
        precondition(deniedStore.takePendingTarget() == nil)

        let delayed = MemoryNotificationService()
        delayed.delayLoads = true
        let fenced = AppNotificationStore(service: delayed)
        var canonicalSession = UUID()
        let initialSession = canonicalSession
        fenced.bindSession(id: initialSession, isCurrent: { canonicalSession == initialSession })
        let old = Task { await fenced.load() }
        while delayed.loads.count < 1 { await Task.yield() }
        canonicalSession = UUID()
        fenced.invalidate()
        let nextSession = canonicalSession
        fenced.bindSession(id: nextSession, isCurrent: { canonicalSession == nextSession })
        let fresh = Task { await fenced.load() }
        while delayed.loads.count < 2 { await Task.yield() }
        delayed.loads[0].resume(throwing: MemoryNotificationService.Failure())
        await old.value
        precondition(fenced.busy && fenced.error == nil && fenced.items.isEmpty)
        delayed.loads[1].resume(returning: delayed.page)
        await fresh.value
        precondition(fenced.loaded && !fenced.busy && fenced.items.count == 1)
        delayed.failRead = true
        _ = await fenced.open(id: "event")
        canonicalSession = UUID() // A → B → A uses a new login identity even if the UID is the same.
        precondition(!fenced.isCurrentSession && fenced.takePendingTarget() == nil)
        fenced.invalidate()
        let callsBeforeRetirement = delayed.loadCount
        await fenced.load()
        precondition(delayed.loadCount == callsBeforeRetirement && fenced.items.isEmpty)

        let staleOpenSource = MemoryNotificationService()
        staleOpenSource.delayResolve = true
        let staleOpenStore = AppNotificationStore(service: staleOpenSource)
        let oldOpen = Task { await staleOpenStore.open(id: "event") }
        while staleOpenSource.resolveWaiter == nil { await Task.yield() }
        staleOpenStore.invalidate()
        staleOpenSource.resolveWaiter?.resume(returning: .init(type: "order", reference: "old", chat: nil))
        let staleTarget = await oldOpen.value
        precondition(staleTarget == nil && staleOpenSource.readCount == 0 && staleOpenStore.readWarning == nil)

        let preferenceSource = MemoryNotificationService()
        let preferences = AppNotificationStore(service: preferenceSource)
        await preferences.load()
        preferences.preferences["chats"] = true
        let readCountBeforeDraft = preferenceSource.loadCount
        await preferences.load()
        precondition(preferences.hasUnsavedPreferences && preferenceSource.loadCount == readCountBeforeDraft)
        await preferences.load(more: true)
        precondition(preferences.preferences["chats"] == true && preferences.hasUnsavedPreferences)
        preferenceSource.delaySave = true
        let saving = Task { await preferences.save() }
        while preferenceSource.saveWaiter == nil { await Task.yield() }
        preferences.preferences["orders"] = true
        preferenceSource.saveWaiter?.resume(returning: 2)
        await saving.value
        precondition(preferences.preferences["orders"] == true && preferences.hasUnsavedPreferences)
        print("Notification inbox: memory-only actual-store recovery, one-shot warning target, generation/ABA, old-finally and preference draft checks passed.")
    }
}
