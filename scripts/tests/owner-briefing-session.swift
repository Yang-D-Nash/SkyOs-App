import Foundation

// Localization fixture only; workflow/state implementation below is the real store.
enum AppLocalized { static func text(_ key: String, fallback: String) -> String { fallback } }
@MainActor private final class MemoryBriefing: FounderBriefingServing {
    var replies: [CheckedContinuation<FounderBriefingResponse, Error>] = []
    func request(uid: String, target: String, date: String, requestID: String) async throws -> FounderBriefingResponse {
        try await withCheckedThrowingContinuation { replies.append($0) }
    }
    func refreshClaims() async {}
    func shouldRefreshClaims(after error: Error) -> Bool { false }
}
@main struct OwnerBriefingSessionChecks {
    @MainActor static func main() async {
        let service = MemoryBriefing()
        let store = HomeFounderBriefingStore(service: service)
        var epoch = 1
        let old = Task { await store.run(mode: .privateBriefing, uid: "A", isOwner: true, sessionIsCurrent: { epoch == 1 }) }
        while service.replies.count < 1 { await Task.yield() }
        epoch = 2; store.invalidate()
        epoch = 3
        let fresh = Task { await store.run(mode: .privateBriefing, uid: "A", isOwner: true, sessionIsCurrent: { epoch == 3 }) }
        while service.replies.count < 2 { await Task.yield() }
        service.replies[0].resume(returning: .init(privateText: "Old private report", groupText: "", metaLine: nil))
        await old.value
        precondition(store.presentation == nil && store.modeInFlight != nil)
        service.replies[1].resume(returning: .init(privateText: "Current report", groupText: "", metaLine: nil))
        await fresh.value
        precondition(store.presentation?.body == "Current report" && store.modeInFlight == nil)
        store.invalidate()
        await store.run(mode: .privateBriefing, uid: "A", isOwner: false, sessionIsCurrent: { true })
        precondition(service.replies.count == 2 && store.presentation == nil && store.errorMessage != nil)
        print("Owner production store: old A report rejected, new A busy protected, current report accepted, non-owner makes no request.")
    }
}
