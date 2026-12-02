import Foundation

struct LocalTestFailure: Error { let reason: String }
func expect(_ value: Bool, _ reason: String = "assertion") throws {
    if !value { throw LocalTestFailure(reason: reason) }
}
func expectFailure(_ operation: () throws -> Void) throws {
    do { try operation() } catch { return }
    throw LocalTestFailure(reason: "expected rejection")
}

@MainActor final class LocalCases {
    private(set) var passed = 0
    private(set) var failures: [String] = []
    private(set) var groups: [String: Int] = [:]
    func run(_ name: String, group: String, _ body: @MainActor () async throws -> Void) async {
        do {
            try await body(); passed += 1; groups[group, default: 0] += 1
            print("PASS \(group): \(name)")
        } catch {
            failures.append(group + ": " + name)
            print("FAIL \(group): \(name)") // Never emit the thrown payload, fixture proof or SDK error.
        }
    }
}

let fixtureNow = Date(timeIntervalSince1970: 1_794_000_000)
func fixtureContext() -> CaptureContext {
    CaptureContext(runID: UUID(uuidString: "00000000-0000-4000-8000-000000000001")!,
                   approvedUntil: fixtureNow.addingTimeInterval(3600))
}
func syntheticReceipt(_ context: CaptureContext = fixtureContext()) -> CapturedReceipt {
    CapturedReceipt(schemaVersion: 1, purpose: "owned_apple_sandbox_receipt", runID: context.runID,
        localAccountID: context.accountID, appAccountToken: context.accountToken, bundleID: SandboxPolicy.bundleID,
        productID: SandboxPolicy.productID, environment: "Sandbox", transactionID: "1001", originalTransactionID: "1000",
        capturedAt: fixtureNow, signedTransaction: "SYNTHETIC.NOT_AN_APPLE_RECEIPT.TEST_ONLY")
}

@MainActor final class LocalRun {
    var now = fixtureNow
    var context = fixtureContext()
    var allowed = true
    func authorize() throws -> CaptureContext {
        if !allowed { throw CaptureFailure.approvalMissing }
        return context
    }
}

@MainActor final class Pause {
    private var continuation: CheckedContinuation<Void, Never>?
    private(set) var reached = false
    func wait() async { await withCheckedContinuation { reached = true; continuation = $0 } }
    func release() { continuation?.resume(); continuation = nil }
}
@MainActor func waitFor(_ condition: () -> Bool) async throws {
    for _ in 0..<2000 { if condition() { return }; await Task.yield() }
    throw LocalTestFailure(reason: "controlled suspension not reached")
}

@MainActor final class FakeStore: SandboxStoreServing {
    var inspectCalls = 0, environmentCalls = 0, existingCalls = 0, purchaseCalls = 0, recoveryCalls = 0, finishCalls = 0
    var inspectHook: (() async throws -> Void)?
    var environmentHook: (() async throws -> Void)?
    var existingHook: (() async throws -> Void)?
    var purchaseHook: ((CaptureContext) async throws -> SandboxPurchaseOutcome)?
    var recoveryHook: ((CaptureContext) async throws -> CapturedReceipt)?
    var finishHook: ((CapturedReceipt) async throws -> Void)?
    var descriptor = SandboxProduct(id: SandboxPolicy.productID, displayPrice: "TEST ONLY")
    func inspect() async throws -> SandboxProduct { inspectCalls += 1; try await inspectHook?(); return descriptor }
    func verifyEnvironment() async throws { environmentCalls += 1; try await environmentHook?() }
    func assertNoExistingSubscription() async throws { existingCalls += 1; try await existingHook?() }
    func purchase(context: CaptureContext) async throws -> SandboxPurchaseOutcome {
        purchaseCalls += 1
        return try await purchaseHook?(context) ?? .captured(syntheticReceipt(context))
    }
    func unfinished(context: CaptureContext) async throws -> CapturedReceipt {
        recoveryCalls += 1
        return try await recoveryHook?(context) ?? syntheticReceipt(context)
    }
    func finish(_ receipt: CapturedReceipt) async throws { finishCalls += 1; try await finishHook?(receipt) }
}

@MainActor final class Harness {
    let run = LocalRun()
    let gateway = FakeStore()
    let attempts = MemoryAttempts()
    let files = FaultFiles()
    func makeStore(sealedAuthorization: Bool = false) -> SandboxCaptureStore {
        let store = SandboxCaptureStore(gateway: gateway, journal: AttemptJournal(storage: attempts),
            evidence: ProtectedReceiptStore(files: files), buildSealed: sealedAuthorization,
            authorization: { [run] in
                if sealedAuthorization { return try SandboxPolicy.authorize() }
                return try run.authorize()
            }, clock: { [run] in run.now })
        store.buyerConfirmed = true
        store.setVisibility(active: true, backgrounded: false)
        return store
    }
}
