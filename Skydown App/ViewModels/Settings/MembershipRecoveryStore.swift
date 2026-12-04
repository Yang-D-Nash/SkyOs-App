import Foundation

// SDK-free state/orchestration. Called on the main actor; transport remains injected.
@MainActor final class MembershipRecoveryStore {
    private let service: MembershipRecoveryServing
    private let current: () -> MembershipRecoveryContext?
    private let binding: (String) throws -> String
    private let configured: () -> Set<String>
    private let provider: String
    private let now: () -> TimeInterval
    private var gate = MembershipOperationGate()
    private var origin: MembershipRecoveryContext?
    private var lastAttempt: TimeInterval?
    private var cachedProofs: [String]?
    private var cachedAt: TimeInterval?
    private var rerun = false
    private(set) var state = MembershipRecoveryState() { didSet { onChange?(state) } }
    var onChange: ((MembershipRecoveryState) -> Void)?
    init(service: MembershipRecoveryServing, current: @escaping () -> MembershipRecoveryContext?, binding: @escaping (String) throws -> String,
         configured: @escaping () -> Set<String>, provider: String, now: @escaping () -> TimeInterval = { Date().timeIntervalSince1970 }) {
        self.service = service; self.current = current; self.binding = binding; self.configured = configured; self.provider = provider; self.now = now
    }
    private func key(_ c: MembershipRecoveryContext) -> String { c.accountID + "|" + c.revision }
    func invalidate() {
        gate.invalidate(); origin = nil; lastAttempt = nil; cachedProofs = nil; cachedAt = nil; rerun = false; state = .init()
    }
    func beginPurchase() -> MembershipOperationGate.Ticket? {
        guard let c = current(), c == origin, !state.blocksPurchase, let ticket = gate.begin(context: key(c), id: UUID().uuidString) else { return nil }
        state = .init(phase: .checking); return ticket
    }
    func beginRestore() -> MembershipOperationGate.Ticket? {
        guard let c = current() else { return nil }
        if origin != c { invalidate(); origin = c }
        guard let ticket = gate.begin(context: key(c), id: UUID().uuidString) else { return nil }
        state = .init(phase: .checking); return ticket
    }
    func endPurchase(_ ticket: MembershipOperationGate.Ticket) {
        if gate.end(ticket), state.phase != .confirmed { lastAttempt = nil; state = .init(phase: .unresolved) }
    }
    func recordVerified(_ ticket: MembershipOperationGate.Ticket, proofs: [String], result: MembershipRecoveryConfirmation) {
        guard let c = current(), c == origin, gate.accepts(ticket, context: key(c)), result.status == "active", result.provider == provider,
              ["creator", "studio"].contains(result.plan ?? ""), !proofs.isEmpty, !proofs.contains(where: \.isEmpty) else { return }
        cachedProofs = proofs.sorted(); cachedAt = now(); lastAttempt = now(); state = .init(phase: .confirmed)
    }
    func resume(_ reason: MembershipRecoveryReason = .automatic) async {
        guard let c = current() else { invalidate(); return }
        if origin != c { invalidate(); origin = c }
        guard gate.active == nil else { if reason == .event || reason == .foreground { rerun = true }; return }
        rerun = false
        if reason == .automatic, let lastAttempt, (0..<30).contains(now() - lastAttempt) { return }
        if reason == .foreground, state.phase == .none, let lastAttempt, (0..<300).contains(now() - lastAttempt) { return }
        guard let ticket = gate.begin(context: key(c), id: UUID().uuidString) else { return }
        lastAttempt = now(); state = .init(phase: .checking)
        func requireCurrent() throws {
            guard !Task.isCancelled, current() == c, gate.accepts(ticket, context: key(c)) else { throw CancellationError() }
        }
        func publish(_ phase: MembershipRecoveryPhase) throws { try requireCurrent(); state = .init(phase: phase) }
        defer {
            if gate.end(ticket), rerun, current() == c, !Task.isCancelled {
                rerun = false
                Task { [weak self] in guard let self, self.current() == c else { return }; await self.resume(.event) }
            }
        }
        do {
            var inspectionFailed = false
            let admission: MembershipRecoveryAdmission?
            do { admission = try await service.inspect(accountID: c.accountID) }
            catch { if error is CancellationError || Task.isCancelled { throw CancellationError() }; inspectionFailed = true; admission = nil }
            try requireCurrent()
            if inspectionFailed { try publish(.retry); return }
            let receipts = try await service.owned(); try requireCurrent()
            if receipts.contains(where: { first in receipts.contains { $0.proof == first.proof && $0.productID == first.productID && $0 != first } }) {
                try publish(.review); return
            }
            // StoreKit can supply current and unfinished receipts together. Server resolves the verified bundle, not list order.
            let owned = receipts.reduce(into: [MembershipRecoveryReceipt]()) { rows, r in
                if !rows.contains(where: { $0.proof == r.proof && $0.productID == r.productID }) { rows.append(r) }
            }
            if let admission, admission.provider != provider, admission.status == "reserved" || !owned.isEmpty { try publish(.review); return }
            let ids = configured(), expected = try binding(c.accountID)
            if owned.contains(where: { !ids.contains($0.productID) || $0.proof.isEmpty || $0.binding != expected }) { try publish(.review); return }
            if owned.contains(where: \.pending) { try publish(.pending); return }
            if owned.isEmpty {
                try publish(admission?.status == "reserved" ? .unresolved : .none); return
            }
            let proofs = owned.map(\.proof).sorted()
            if reason != .manual, proofs == cachedProofs, let cachedAt, (0..<30).contains(now() - cachedAt) { try publish(.confirmed); return }
            let result = try await service.sync(owned, accountID: c.accountID); try requireCurrent()
            if result.status == "active", result.provider == provider, ["creator", "studio"].contains(result.plan ?? "") {
                try await service.refresh(context: c); try requireCurrent()
                cachedProofs = proofs; cachedAt = now(); try publish(.confirmed)
            } else { try publish(result.status == "pending" ? .pending : .unresolved) }
        } catch {
            if current() == c, gate.accepts(ticket, context: key(c)) { state = .init(phase: error is MembershipRecoveryIssue ? .review : .retry) }
        }
    }
}
