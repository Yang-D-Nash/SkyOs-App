import Foundation

/// Ephemeral owner-only review; does not grant budget or store private reports on disk.
@MainActor final class OwnerNetReviewStore {
    private let service: OwnerNetReviewServing
    private let current: () -> OwnerNetReviewContext?
    private let now: () -> Int64
    private var origin: OwnerNetReviewContext?
    private var attempt = UUID(); private var requestID: String?
    private(set) var state = OwnerNetReviewState() { didSet { onChange?(state) } }
    var onChange: ((OwnerNetReviewState) -> Void)?
    init(service: OwnerNetReviewServing, current: @escaping () -> OwnerNetReviewContext?,
         now: @escaping () -> Int64 = { Int64(Date().timeIntervalSince1970 * 1000) }) {
        self.service = service; self.current = current; self.now = now
    }
    func bind(_ context: OwnerNetReviewContext?) { if context != origin { invalidate(); origin = context } }
    func invalidate() { attempt = UUID(); origin = nil; requestID = nil; state = .init() }
    private func begin() -> UUID? {
        guard origin != nil, current() == origin, !state.busy else { return nil }
        attempt = UUID(); return attempt
    }
    private func accepts(_ ticket: UUID) -> Bool { origin != nil && current() == origin && attempt == ticket }
    func load() async {
        guard let ticket = begin() else { return }; state = .init(phase: .loading); requestID = nil
        do {
            let result = try await service.reports()
            guard accepts(ticket) else { return }
            if Task.isCancelled { state.phase = .failed; return }
            guard result.schemaVersion == 1 else { throw OwnerNetReviewIssue.invalidResponse }
            if result.status == "unavailable" { state = .init(phase: .unavailable); return }
            guard result.status == "available", result.limitedTo == 10, let rows = result.reports, rows.count <= 10,
                  rows.allSatisfy({ OwnerNetReview.hashValid($0.reportKey) }), Set(rows.map(\.reportKey)).count == rows.count else { throw OwnerNetReviewIssue.invalidResponse }
            state = .init(phase: .list, reports: rows)
        } catch { if accepts(ticket) { state = .init(phase: .failed) } }
    }
    func inspect(_ key: String) async {
        guard state.reports.contains(where: { $0.reportKey == key }), let ticket = begin() else { return }
        state.review = nil; state.pooled = false; state.notPayout = false; state.phase = .loading; requestID = nil
        do {
            let review = try await service.inspect(key)
            guard accepts(ticket) else { return }
            if Task.isCancelled { state.phase = .failed; return }
            guard review.valid, review.reportKey == key, review.fresh(at: now()) else { throw OwnerNetReviewIssue.invalidResponse }
            state.review = review; state.phase = .review; requestID = UUID().uuidString
        } catch { if accepts(ticket) { state.phase = .failed } }
    }
    func acknowledge(pooled: Bool, notPayout: Bool) {
        guard current() == origin, state.phase == .review else { return }; state.pooled = pooled; state.notPayout = notPayout
    }
    var canApprove: Bool { current() == origin && origin != nil && state.phase == .review && state.pooled && state.notPayout &&
        state.review?.status == "ready" && state.review?.fresh(at: now()) == true }
    func approve() async {
        if state.phase == .review, state.review?.fresh(at: now()) == false {
            state.pooled = false; state.notPayout = false; state.phase = .expired; return
        }
        guard canApprove, let review = state.review, let id = requestID, let payload = OwnerNetApproval(review, requestID: id), let ticket = begin() else { return }
        state.phase = .submitting
        do {
            let result = try await service.approve(payload)
            guard accepts(ticket) else { return }
            guard !Task.isCancelled, result.schemaVersion == 1, result.reportKey == review.reportKey, result.requestId == id,
                  !result.credited, ["approved_for_pooled_financing", "already_approved"].contains(result.status) else { throw OwnerNetReviewIssue.invalidResponse }
            state.pooled = false; state.notPayout = false; state.phase = .confirmed
        } catch { if accepts(ticket) { state.pooled = false; state.notPayout = false; state.phase = .needsCheck } }
    }
}
