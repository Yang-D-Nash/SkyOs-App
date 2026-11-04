import Foundation
import FirebaseAuth
import FirebaseFirestore

@main
struct TaskAccountIsolationChecks {
    @MainActor static func main() async throws {
        let transport = Firestore()
        let store = TaskStore(firestore: transport)
        Auth.auth().currentUser = User("A")
        store.observeTasks(for: "A")
        let oldCallback = transport.callbacks[0]
        Auth.auth().currentUser = User("B")
        store.observeTasks(for: "B")
        oldCallback(QuerySnapshot([.init(id: "private-A", fields: ["title": "Old private task"])]), nil)
        for _ in 0..<4 { await Task.yield() }
        precondition(store.tasks.isEmpty && store.lastErrorMessage == nil)
        Auth.auth().currentUser = User("A")
        store.observeTasks(for: "A")
        oldCallback(QuerySnapshot([.init(id: "old-A", fields: ["title": "Old A generation"])]), nil)
        for _ in 0..<4 { await Task.yield() }
        precondition(store.tasks.isEmpty)
        transport.callbacks.last?(QuerySnapshot([.init(id: "fresh", fields: ["title": "Current task"])]), nil)
        for _ in 0..<4 { await Task.yield() }
        precondition(store.tasks.map(\.id) == ["fresh"])

        transport.delayReads = true
        let oldRead = Task { await store.refresh() }
        while transport.reads.isEmpty { await Task.yield() }
        Auth.auth().currentUser = User("B"); store.observeTasks(for: "B")
        Auth.auth().currentUser = User("A"); store.observeTasks(for: "A")
        let newRead = Task { await store.refresh() }
        while transport.reads.count < 2 { await Task.yield() }
        transport.reads[0].resume(returning: QuerySnapshot([.init(id: "stale-read", fields: ["title": "Old read"])]))
        await oldRead.value
        precondition(store.tasks.isEmpty)
        transport.reads[1].resume(returning: QuerySnapshot([.init(id: "new-read", fields: ["title": "Fresh read"])]))
        await newRead.value
        precondition(store.tasks.map(\.id) == ["new-read"])

        Auth.auth().currentUser = nil
        var refused = false
        do { try await store.create(title: "Must not write") } catch { refused = true }
        precondition(refused && transport.writes.isEmpty)
        refused = false
        do { try await store.markCompleted(taskID: "task") } catch { refused = true }
        precondition(refused && transport.writes.isEmpty)
        store.observeTasks(for: nil)
        precondition(store.tasks.isEmpty && store.lastErrorMessage == nil)
        print("TaskStore: production store + model with memory transport passed late listeners, A→B→A reads, signed-out mutation rejection and state clearing. No Firebase SDK/IO.")
    }
}
