import Foundation

@MainActor private final class Gate {
    var continuation: CheckedContinuation<Void, Never>?
    func wait() async { await withCheckedContinuation { continuation = $0 } }
    func release() { continuation?.resume(); continuation = nil }
}

@main struct HomeReminderCreationChecks {
    @MainActor static func main() async {
        let date = Date(timeIntervalSince1970: 60000)
        let first = HomeReminderSubmission.next(title: " Name ", dueAt: date, previous: nil)
        precondition(first.title == "Name")
        precondition(HomeReminderSubmission.next(title: "Name", dueAt: date, previous: first).id == first.id)
        precondition(HomeReminderSubmission.next(title: "Other", dueAt: date, previous: first).id != first.id)
        precondition(HomeReminderSubmission.next(title: "Name", dueAt: date.addingTimeInterval(60), previous: first).id != first.id)
        let store = HomeProductivityMutationStore()
        let failed = await store.perform { throw NSError(domain: "Fake", code: 1) }
        precondition(!failed && !store.isSaving && store.errorMessage != nil)
        let cancelled = await store.perform { throw CancellationError() }
        precondition(!cancelled && !store.isSaving && store.errorMessage == nil)
        let gate = Gate()
        let pending = Task { await store.perform { await gate.wait() } }
        for _ in 0..<100 where gate.continuation == nil { await Task.yield() }
        precondition(store.isSaving && gate.continuation != nil)
        var duplicateCalls = 0
        let duplicate = await store.perform { duplicateCalls += 1 }
        precondition(!duplicate && duplicateCalls == 0)
        gate.release()
        let saved = await pending.value
        precondition(saved && !store.isSaving && store.errorMessage == nil)
        print("Reminder Swift memory checks passed: stable intent, edits, failure, cancellation, acknowledged success and duplicate exclusion.")
    }
}
