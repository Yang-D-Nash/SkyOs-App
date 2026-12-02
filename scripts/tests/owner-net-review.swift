import Foundation

struct OwnerNetFixture: Decodable { let review: OwnerNetReview; let list: OwnerNetReportList }
enum OwnerNetFakeError: Error { case failure }
@MainActor final class OwnerNetGate {
    var continuation: CheckedContinuation<Void, Never>?
    func wait() async { await withCheckedContinuation { continuation = $0 } }
    func finish() { continuation?.resume(); continuation = nil }
}
@MainActor final class OwnerNetMemory: OwnerNetReviewServing {
    let fixture: OwnerNetFixture
    var reads = 0, inspections = 0, approvals = 0
    var fails = false, wrongReply = false
    var listGate: OwnerNetGate?, approveGate: OwnerNetGate?
    var last: OwnerNetApproval?
    init(_ f: OwnerNetFixture) { fixture = f }
    func reports() async throws -> OwnerNetReportList { reads += 1; await listGate?.wait(); if fails { throw OwnerNetFakeError.failure }; return fixture.list }
    func inspect(_ key: String) async throws -> OwnerNetReview { inspections += 1; if fails { throw OwnerNetFakeError.failure }; return fixture.review }
    func approve(_ approval: OwnerNetApproval) async throws -> OwnerNetApprovalResult {
        approvals += 1; last = approval; await approveGate?.wait(); if fails { throw OwnerNetFakeError.failure }
        return .init(schemaVersion: 1, status: "approved_for_pooled_financing", reportKey: approval.reportKey,
                     requestId: wrongReply ? "wrong-request" : approval.requestId, credited: false)
    }
}
@main struct OwnerNetChecks {
    @MainActor static func main() async throws {
        let f = try JSONDecoder().decode(OwnerNetFixture.self, from: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1])))
        var checks = 0
        func check(_ value: Bool, _ message: String) { precondition(value, message); checks += 1 }
        check(f.review.valid, "actual server projection decodes and validates")
        check(f.review.remainingEurMicros == 5880000, "micros not cents or floating totals")
        var invalid = f.review; invalid.remainingEurMicros = 0; check(!invalid.valid, "arithmetic mismatch closed")
        invalid = f.review; invalid.products = invalid.products + invalid.products; check(!invalid.valid, "duplicate SKU closed")
        invalid = f.review; invalid.reportNetEurMicros = 9_007_199_254_740_992; check(!invalid.valid, "beyond JS safe integer closed")
        var transports = 0
        let disabled = OwnerNetReviewGateway(transport: { _ in transports += 1; return [:] })
        check(try await disabled.reports().status == "unavailable", "default off")
        do { _ = try await disabled.inspect(f.review.reportKey); preconditionFailure("disabled inspect") } catch {}
        check(transports == 0, "no IO when disabled")
        let gateway = OwnerNetReviewGateway(enabled: true, transport: { payload in
            transports += 1
            switch payload["action"] as? String {
            case "list": return try JSONSerialization.jsonObject(with: JSONEncoder().encode(f.list)) as! [String: Any]
            case "inspect":
                check(payload["reportKey"] as? String == f.review.reportKey, "gateway preserves report")
                return try JSONSerialization.jsonObject(with: JSONEncoder().encode(f.review)) as! [String: Any]
            default:
                check(payload["policyHash"] as? String == f.review.policyHash && payload["acknowledgeNotBankPayout"] as? Bool == true, "gateway preserves confirmations and exact hash")
                return ["schemaVersion": 1, "status": "approved_for_pooled_financing", "reportKey": f.review.reportKey, "requestId": payload["requestId"]!, "credited": false]
            }
        })
        let gatewayContext = OwnerNetReviewContext(uid: "A", epoch: 0)
        let gatewayStore = OwnerNetReviewStore(service: gateway, current: { gatewayContext }, now: { f.review.reviewedAtMillis })
        gatewayStore.bind(gatewayContext); await gatewayStore.load(); await gatewayStore.inspect(f.review.reportKey)
        gatewayStore.acknowledge(pooled: true, notPayout: true); await gatewayStore.approve()
        check(gatewayStore.state.phase == .confirmed && transports == 3, "injected gateway end-to-end without Firebase")
        let context = OwnerNetReviewContext(uid: "A", epoch: 1)
        var current: OwnerNetReviewContext? = context; var now = f.review.reviewedAtMillis
        func make(_ io: OwnerNetMemory) -> OwnerNetReviewStore { .init(service: io, current: { current }, now: { now }) }
        let io = OwnerNetMemory(f), store = make(io); store.bind(current)
        await store.load(); check(store.state.phase == .list && store.state.reports.count == 1, "list loaded")
        await store.inspect("other"); check(io.inspections == 0, "only selected listed report inspected")
        await store.inspect(f.review.reportKey); check(store.state.phase == .review && !store.canApprove, "unchecked fresh review")
        store.acknowledge(pooled: true, notPayout: false); check(!store.canApprove, "both confirmations required")
        store.acknowledge(pooled: true, notPayout: true); check(store.canApprove, "explicit confirmation")
        let gate = OwnerNetGate(); io.approveGate = gate
        let submit = Task { await store.approve() }
        while gate.continuation == nil { await Task.yield() }
        await store.approve(); check(io.approvals == 1 && store.state.phase == .submitting, "double tap blocked")
        gate.finish(); await submit.value
        check(store.state.phase == .confirmed && !store.canApprove, "only correlated server response confirms")
        let payload = try JSONSerialization.jsonObject(with: JSONEncoder().encode(io.last!)) as! [String: Any]
        check(payload["action"] as? String == "approve" && payload["actorUid"] == nil && payload["netEurMicros"] == nil, "command carries exact approval, not actor or money")
        check(payload["policyHash"] as? String == f.review.policyHash, "policy review hash preserved")
        await store.inspect(f.review.reportKey); store.acknowledge(pooled: true, notPayout: true)
        io.fails = true; io.approveGate = nil; await store.approve()
        check(store.state.phase == .needsCheck && !store.state.pooled, "uncertain outcome requires inspection")
        await store.approve(); check(io.approvals == 2, "no blind mutation retry")
        io.fails = false; await store.inspect(f.review.reportKey); store.acknowledge(pooled: true, notPayout: true)
        now += 300000; await store.approve(); check(store.state.phase == .expired && io.approvals == 2, "expired review not submitted")
        now = f.review.reviewedAtMillis; await store.inspect(f.review.reportKey); store.acknowledge(pooled: true, notPayout: true)
        io.wrongReply = true; await store.approve(); check(store.state.phase == .needsCheck, "foreign reply cannot confirm")
        let oldIO = OwnerNetMemory(f), delayed = make(oldIO), oldGate = OwnerNetGate(); oldIO.listGate = oldGate; delayed.bind(current)
        let load = Task { await delayed.load() }; while oldGate.continuation == nil { await Task.yield() }
        current = .init(uid: "B", epoch: 2); delayed.bind(current)
        current = .init(uid: "A", epoch: 3); delayed.bind(current); oldGate.finish(); await load.value
        check(delayed.state.reports.isEmpty && delayed.state.phase == .idle, "A-B-A ignores old private list")
        let cancelledIO = OwnerNetMemory(f), cancelled = make(cancelledIO), cancelGate = OwnerNetGate(); cancelledIO.listGate = cancelGate; cancelled.bind(current)
        let cancelTask = Task { await cancelled.load() }; while cancelGate.continuation == nil { await Task.yield() }
        cancelTask.cancel(); cancelGate.finish(); await cancelTask.value
        check(cancelled.state.phase == .failed && !cancelled.state.busy, "cancellation not endless loading")
        let lateIO = OwnerNetMemory(f), late = make(lateIO); late.bind(current); await late.load(); await late.inspect(f.review.reportKey)
        late.acknowledge(pooled: true, notPayout: true); let lateGate = OwnerNetGate(); lateIO.approveGate = lateGate
        let saving = Task { await late.approve() }; while lateGate.continuation == nil { await Task.yield() }
        current = nil; late.bind(nil); lateGate.finish(); await saving.value
        check(late.state.review == nil && late.state.phase == .idle, "lost owner cannot receive old success or private report")
        print("Owner net review: \(checks) Swift assertions passed; simulated transport only.")
    }
}
