import Foundation
import Combine

@MainActor
private final class WorkspaceMemoryChat: DirectChatServing {
    var profileCalls = 0
    var inboxCalls = 0
    var delayProfile = false
    var profileReads: [CheckedContinuation<DirectChatProfile?, Error>] = []
    func profile() async throws -> DirectChatProfile? {
        profileCalls += 1
        if delayProfile { return try await withCheckedThrowingContinuation { profileReads.append($0) } }
        return .init(handle: "memory_user", name: "Memory user")
    }
    func setup(handle: String, name: String) async throws {}
    func inbox(cursor: String?) async throws -> DirectChatPage<DirectChatSummary> {
        inboxCalls += 1
        return .init(items: [], cursor: nil)
    }
    func request(handle: String) async throws {}
    func messages(chatID: String, cursor: String?) async throws -> DirectChatPage<DirectChatMessage> { .init(items: [], cursor: nil) }
    func send(chatID: String, text: String, messageID: String) async throws -> String { messageID }
    func act(_ action: String, chatID: String, reason: String?) async throws {}
}

@main struct DirectChatWorkspaceChecks {
    @MainActor static func main() async {
        let initialEpoch = UUID(), firstEpoch = UUID(), nextEpoch = UUID(), thirdEpoch = UUID()
        let accounts = CurrentValueSubject<(userID: String?, epoch: UUID), Never>((nil, initialEpoch))
        var services: [WorkspaceMemoryChat] = []
        let workspace = DirectChatWorkspace { _ in
            let service = WorkspaceMemoryChat(); services.append(service)
            return DirectChatStore(service: service)
        }
        workspace.bindAccounts(accounts.eraseToAnyPublisher())
        precondition(services.isEmpty)
        precondition(workspace.prepare(uid: "A", epoch: firstEpoch) == nil)
        accounts.send(("A", firstEpoch))
        precondition(services.isEmpty) // Binding never creates a transport or performs IO.
        let first = workspace.prepare(uid: "A", epoch: firstEpoch)!
        precondition(services.count == 1 && services[0].profileCalls == 0)
        await first.load()
        first.updateDraft(chatID: "chat", text: "Unsent private draft")
        first.stopLive() // Closing a native chat stops observations, not the RAM workspace.
        precondition(workspace.prepare(uid: "A", epoch: firstEpoch) === first)
        precondition(first.profile?.handle == "memory_user" && first.drafts["chat"] != nil)
        precondition(services[0].profileCalls == 1 && services[0].inboxCalls == 1)
        let firstRevision = workspace.accountRevision
        accounts.send(("A", firstEpoch))
        precondition(workspace.accountRevision == firstRevision)
        precondition(workspace.store(uid: "A", epoch: firstEpoch) === first)

        var exposedDuringTransition = false
        let transitionObservation = workspace.objectWillChange.sink {
            // @Published emits in willSet. A synchronous observer must never see the old store under the new pair.
            if workspace.store(uid: "A", epoch: nextEpoch) != nil { exposedDuringTransition = true }
            if workspace.prepare(uid: "A", epoch: nextEpoch) != nil { exposedDuringTransition = true }
        }
        accounts.send(("A", nextEpoch)) // Same UID, new login: immediate private-data revocation.
        transitionObservation.cancel()
        precondition(!exposedDuringTransition)
        precondition(first.profile == nil && first.drafts.isEmpty && !first.ready)
        precondition(workspace.store(uid: "A", epoch: firstEpoch) == nil)
        precondition(workspace.prepare(uid: "A", epoch: firstEpoch) == nil)
        precondition(services.count == 1)
        await first.loadIfNeeded()
        first.updateDraft(chatID: "chat", text: "Late retired view")
        precondition(services[0].profileCalls == 1 && first.drafts.isEmpty)
        let second = workspace.prepare(uid: "A", epoch: nextEpoch)!
        precondition(second !== first && services.count == 2)
        second.updateDraft(chatID: "chat", text: "Second login")
        let bEpoch = UUID()
        accounts.send(("B", bEpoch))
        precondition(second.drafts.isEmpty && workspace.prepare(uid: "A", epoch: nextEpoch) == nil)
        precondition(services.count == 2) // Never-opened B has no service or chat reads.
        accounts.send(("A", thirdEpoch))
        let third = workspace.prepare(uid: "A", epoch: thirdEpoch)!
        precondition(third !== first && third !== second && services.count == 3)
        third.updateDraft(chatID: "chat", text: "Third login")
        accounts.send((nil, UUID()))
        precondition(third.drafts.isEmpty && workspace.store(uid: "A", epoch: thirdEpoch) == nil)
        precondition(workspace.prepare(uid: "A", epoch: thirdEpoch) == nil)

        await delayedProfileCannotRestoreRevokedAccount()
        reentrantFactoryCannotPublishRevokedStore()
        print("DirectChatWorkspace: lazy opening, same-login RAM reuse, synchronous logout/UID/epoch revocation, stale prepare, late profile and reentrant factory checks passed. Memory transports only.")
    }

    @MainActor private static func delayedProfileCannotRestoreRevokedAccount() async {
        let service = WorkspaceMemoryChat(); service.delayProfile = true
        let workspace = DirectChatWorkspace { _ in DirectChatStore(service: service) }
        let aEpoch = UUID()
        workspace.bindAccount(uid: "A", epoch: aEpoch)
        let previous = workspace.prepare(uid: "A", epoch: aEpoch)!
        let pending = Task { await previous.load() }
        while service.profileReads.isEmpty { await Task.yield() }
        workspace.bindAccount(uid: "B", epoch: UUID())
        service.profileReads[0].resume(returning: .init(handle: "old_private", name: "Old account"))
        await pending.value
        precondition(previous.profile == nil && !previous.ready)
        precondition(workspace.store(uid: "A", epoch: aEpoch) == nil)
    }

    @MainActor private static func reentrantFactoryCannotPublishRevokedStore() {
        weak var owner: DirectChatWorkspace?
        var candidate: DirectChatStore?
        let bEpoch = UUID()
        let workspace = DirectChatWorkspace { _ in
            let store = DirectChatStore(service: WorkspaceMemoryChat())
            store.updateDraft(chatID: "chat", text: "Must clear")
            candidate = store
            owner?.bindAccount(uid: "B", epoch: bEpoch)
            return store
        }
        owner = workspace
        let aEpoch = UUID()
        workspace.bindAccount(uid: "A", epoch: aEpoch)
        precondition(workspace.prepare(uid: "A", epoch: aEpoch) == nil)
        precondition(candidate?.drafts.isEmpty == true)
        precondition(workspace.store(uid: "B", epoch: bEpoch) == nil)
    }
}
