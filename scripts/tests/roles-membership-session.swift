import Foundation

private final class MemoryRoles: AdminUserManagementServicing {
    var callbacks: [@MainActor (Result<[User], Error>) -> Void] = []
    var stopped = 0
    var saves: [CheckedContinuation<Void, Error>] = []
    func observeUsers(_ onChange: @escaping @MainActor (Result<[User], Error>) -> Void) -> () -> Void {
        callbacks.append(onChange)
        return { self.stopped += 1 }
    }
    func updateUser(_ user: User) async throws {
        try await withCheckedThrowingContinuation { saves.append($0) }
    }
}
@MainActor private final class MemoryMembership: MembershipOpsServing {
    var held = Set<String>()
    var pending: [String: [CheckedContinuation<[String: Any], Error>]] = [:]
    var calls: [String] = []
    func call(_ name: String, payload: [String: Any]) async throws -> [String: Any] {
        calls.append(name)
        if held.contains(name) {
            return try await withCheckedThrowingContinuation { pending[name, default: []].append($0) }
        }
        return ["marker": "current"]
    }
}
@main struct RolesMembershipSessionChecks {
    @MainActor static func user(_ id: String) -> User {
        var value = User(email: "\(id)@example.invalid", username: id, registrationDate: Date())
        value.id = id; return value
    }
    @MainActor static func main() async {
        let source = MemoryRoles()
        let roles = AdminUserManagementStore(service: source)
        roles.configureObservation(isAdmin: true)
        source.callbacks[0](.success([user("A")]))
        precondition(roles.users.count == 1)
        let oldSave = Task { () -> Bool in
            do { try await roles.save(user("target")); return false }
            catch { return error is CancellationError }
        }
        while source.saves.count < 1 { await Task.yield() }
        OwnerSessionContext.invalidate()
        OwnerSessionContext.invalidate()
        precondition(roles.users.isEmpty && source.stopped == 1)
        roles.configureObservation(isAdmin: true)
        source.callbacks[1](.success([user("current")]))
        source.callbacks[0](.success([user("old private user")]))
        source.saves[0].resume(returning: ())
        let oldRejected = await oldSave.value
        precondition(oldRejected && roles.users.first?.id == "current")
        source.callbacks[0](.failure(NSError(domain: "old error", code: 1)))
        precondition(roles.lastErrorMessage == nil)
        roles.configureObservation(isAdmin: false)
        precondition(roles.users.isEmpty && source.stopped == 2)

        let memory = MemoryMembership()
        var uid: String? = "A"
        let store = MembershipOpsCommandCenterStore(service: memory, currentUID: { uid })
        memory.held.insert("getAiMembershipDashboard")
        let oldRefresh = Task { await store.refreshAll() }
        while memory.pending["getAiMembershipDashboard", default: []].count < 1 { await Task.yield() }
        uid = "B"; OwnerSessionContext.invalidate()
        uid = "A"; OwnerSessionContext.invalidate()
        precondition(store.dashboard.isEmpty && !store.isLoading)
        let newRefresh = Task { await store.refreshAll() }
        while memory.pending["getAiMembershipDashboard", default: []].count < 2 { await Task.yield() }
        memory.pending["getAiMembershipDashboard"]![0].resume(returning: ["private": "old A"])
        await oldRefresh.value
        precondition(store.dashboard.isEmpty && store.isLoading && store.lastErrorMessage == nil)
        memory.pending["getAiMembershipDashboard"]![1].resume(returning: ["private": "new A"])
        await newRefresh.value
        precondition(store.dashboard["private"] as? String == "new A" && !store.isLoading)
        memory.held.insert("setMembershipHygieneControls")
        let save = Task { await store.saveHygieneControls(values: ["test": 1], resetToDefaults: false) }
        while memory.pending["setMembershipHygieneControls", default: []].isEmpty { await Task.yield() }
        OwnerSessionContext.invalidate()
        memory.pending["setMembershipHygieneControls"]![0].resume(returning: ["private": "stale save"])
        let saved = await save.value
        precondition(store.hygiene.isEmpty && store.dashboard.isEmpty)
        if case .success = saved { preconditionFailure("Stale save reported as success") }
        precondition(memory.calls.filter { $0 == "setMembershipHygieneControls" }.count == 1)
        uid = nil
        let count = memory.calls.count
        let loggedOut = await store.loadTimeline(range: "30d")
        if case .success = loggedOut { preconditionFailure("Unauthenticated call accepted") }
        precondition(memory.calls.count == count)
        print("Production role and membership stores passed: stale listeners/save, A-B-A dashboard, new busy isolation, hygiene reset, no stale success, no duplicate dispatch, logout before call. Memory adapters only; no SDK/server authorization proof.")
    }
}
