import Foundation
import FirebaseAuth

@MainActor private final class MemoryFulfillment: ManualMerchFulfillmentRepository {
    var record = ManualMerchFulfillment(revision: 3, supplierReference: "original", productionMinor: 1200)
    var delayLoad = false
    var delaySave = false
    var delayHistory = false
    var delayNotification = false
    var denyHistory = false
    var loadWaiters: [CheckedContinuation<ManualMerchFulfillment, Error>] = []
    var saveWaiters: [CheckedContinuation<Int, Error>] = []
    var historyWaiters: [CheckedContinuation<[ManualMerchFulfillmentHistoryEntry], Error>] = []
    var notificationWaiters: [CheckedContinuation<ManualMerchNotificationStatus?, Error>] = []
    var saves: [ManualMerchFulfillment] = []
    var historyCalls = 0
    var notificationCalls = 0
    func load(orderID: String) async throws -> ManualMerchFulfillment {
        if delayLoad { return try await withCheckedThrowingContinuation { loadWaiters.append($0) } }
        return record
    }
    func save(orderID: String, fulfillment: ManualMerchFulfillment) async throws -> Int {
        saves.append(fulfillment)
        if delaySave { return try await withCheckedThrowingContinuation { saveWaiters.append($0) } }
        return fulfillment.revision + 1
    }
    func history(orderID: String) async throws -> [ManualMerchFulfillmentHistoryEntry] {
        historyCalls += 1
        if delayHistory { return try await withCheckedThrowingContinuation { historyWaiters.append($0) } }
        if denyHistory { throw NSError(domain: "test.owner.denied", code: 1) }
        return []
    }
    func notificationStatus(orderID: String) async throws -> ManualMerchNotificationStatus? {
        notificationCalls += 1
        if delayNotification { return try await withCheckedThrowingContinuation { notificationWaiters.append($0) } }
        return nil
    }
}

@main struct ManualFulfillmentStoreRecoveryChecks {
    @MainActor static func main() async {
        Auth.auth().currentUser = User("owner")

        // Primary receipt is usable while history hangs; old history/finally cannot affect the new save.
        let source = MemoryFulfillment(); source.delayHistory = true
        let store = ManualMerchFulfillmentStore(orderID: "order", repository: source)
        let firstLoad = Task { await store.load() }
        while source.historyWaiters.count < 1 { await Task.yield() }
        precondition(store.loaded && !store.busy && store.historyBusy && store.revision == 3)
        store.status = "ordered"; store.supplierReference = "supplier-1"
        let saving = Task { await store.save() }
        while source.historyWaiters.count < 2 { await Task.yield() }
        while source.notificationCalls < 2 { await Task.yield() }
        precondition(!store.busy && store.revision == 4 && store.feedbackKind == .success)
        source.historyWaiters[0].resume(throwing: NSError(domain: "test.owner.denied", code: 1))
        await firstLoad.value
        precondition(!store.invalidated && store.historyBusy && store.historyMessage == nil)
        precondition(store.feedbackKind == .success && source.notificationCalls == 2)
        source.historyWaiters[1].resume(returning: [.init(id: "4", revision: 4, status: "ordered", actor: "owner", date: nil, reference: "supplier-1", tracking: "")])
        await saving.value
        precondition(!store.historyBusy && store.history.first?.revision == 4 && store.feedbackKind == .success)

        // An old status read may not repaint a newer revision or release a newer status request.
        let statusSource = MemoryFulfillment(); statusSource.delayNotification = true
        let statusStore = ManualMerchFulfillmentStore(orderID: "status", repository: statusSource)
        let statusLoad = Task { await statusStore.load() }
        while statusSource.notificationWaiters.count < 1 { await Task.yield() }
        precondition(statusStore.loaded && !statusStore.busy)
        statusStore.supplierReference = "updated"
        let freshStatus = Task { await statusStore.save() }
        while statusSource.notificationWaiters.count < 2 { await Task.yield() }
        statusSource.notificationWaiters[0].resume(returning: .init(status: "done", email: "sent", push: "sent"))
        await statusLoad.value
        precondition(statusStore.notificationBusy && !statusStore.notificationSummary.contains("an Anbieter"))
        statusSource.notificationWaiters[1].resume(returning: .init(status: "done", email: "failed", push: "failed"))
        await freshStatus.value
        precondition(!statusStore.notificationBusy && statusStore.notificationSummary.contains("fehlgeschlagen"))
        precondition(statusStore.feedbackKind == .success && statusStore.revision == 4)

        // Explicit reload may replace its starting draft, but never later edits.
        let draftSource = MemoryFulfillment()
        let draftStore = ManualMerchFulfillmentStore(orderID: "draft", repository: draftSource)
        await draftStore.load(); draftStore.trackingNumber = "before"
        draftSource.delayLoad = true
        let delayedLoad = Task { await draftStore.load() }
        while draftSource.loadWaiters.count < 1 { await Task.yield() }
        draftStore.trackingNumber = "newer"
        draftSource.loadWaiters[0].resume(returning: .init(revision: 99, trackingNumber: "server"))
        await delayedLoad.value
        precondition(draftStore.trackingNumber == "newer" && draftStore.revision == 3 && !draftStore.loaded)
        precondition(draftStore.hasUnsavedChanges && draftStore.message?.contains("Neuere Eingaben") == true)
        await draftStore.save(); precondition(draftSource.saves.isEmpty)
        draftSource.delayLoad = false
        draftSource.record = .init(revision: 99, trackingNumber: "server")
        await draftStore.load()
        precondition(draftStore.loaded && draftStore.revision == 99 && draftStore.trackingNumber == "server")

        // Cancellation without a write receipt retains the draft and blocks blind replay.
        let ambiguousSource = MemoryFulfillment()
        let ambiguous = ManualMerchFulfillmentStore(orderID: "ambiguous", repository: ambiguousSource)
        await ambiguous.load(); ambiguous.supplierReference = "keep-me"; ambiguousSource.delaySave = true
        let uncertainSave = Task { await ambiguous.save() }
        while ambiguousSource.saveWaiters.count < 1 { await Task.yield() }
        await ambiguous.save(); precondition(ambiguousSource.saves.count == 1)
        uncertainSave.cancel(); ambiguousSource.saveWaiters[0].resume(throwing: CancellationError())
        await uncertainSave.value
        precondition(!ambiguous.loaded && !ambiguous.busy && ambiguous.supplierReference == "keep-me")
        precondition(ambiguous.message?.contains("Speicherbestätigung unterbrochen") == true)
        await ambiguous.save(); precondition(ambiguousSource.saves.count == 1)

        // A real successful write receipt is not lost merely because the caller was cancelled.
        let receiptSource = MemoryFulfillment()
        let receipt = ManualMerchFulfillmentStore(orderID: "receipt", repository: receiptSource)
        await receipt.load(); receipt.supplierReference = "confirmed"; receiptSource.delaySave = true
        let historyBeforeSave = receiptSource.historyCalls
        let confirmedSave = Task { await receipt.save() }
        while receiptSource.saveWaiters.count < 1 { await Task.yield() }
        confirmedSave.cancel(); receiptSource.saveWaiters[0].resume(returning: 4)
        await confirmedSave.value
        precondition(receipt.loaded && !receipt.busy && receipt.revision == 4 && receipt.feedbackKind == .success)
        precondition(!receipt.hasUnsavedChanges && receiptSource.historyCalls == historyBeforeSave)

        // A cancelled noncooperative read does not overwrite a draft or masquerade as a fresh load.
        let cancelledSource = MemoryFulfillment()
        let cancelled = ManualMerchFulfillmentStore(orderID: "cancelled", repository: cancelledSource)
        await cancelled.load(); cancelled.trackingNumber = "local"; cancelledSource.delayLoad = true
        let cancelledLoad = Task { await cancelled.load() }
        while cancelledSource.loadWaiters.count < 1 { await Task.yield() }
        cancelledLoad.cancel(); cancelledSource.loadWaiters[0].resume(returning: .init(revision: 20, trackingNumber: "remote"))
        await cancelledLoad.value
        precondition(cancelled.trackingNumber == "local" && cancelled.revision == 3 && !cancelled.loaded && !cancelled.busy)
        precondition(cancelled.message?.contains("Abgleich unterbrochen") == true)

        // Canonical owner revision rejects the same UID after an A→B→A/rights lifetime change.
        let staleSource = MemoryFulfillment(); staleSource.delayLoad = true
        let stale = ManualMerchFulfillmentStore(orderID: "stale", repository: staleSource)
        let obsoleteLoad = Task { await stale.load() }
        while staleSource.loadWaiters.count < 1 { await Task.yield() }
        OwnerSessionContext.invalidate()
        staleSource.loadWaiters[0].resume(returning: .init(revision: 50, supplierReference: "must-not-return"))
        await obsoleteLoad.value
        precondition(stale.invalidated && !stale.loaded && !stale.busy && stale.revision == 0 && stale.supplierReference.isEmpty)

        let deniedSource = MemoryFulfillment(); deniedSource.denyHistory = true
        let denied = ManualMerchFulfillmentStore(orderID: "denied", repository: deniedSource)
        await denied.load()
        precondition(denied.invalidated && !denied.loaded && denied.savedEditSnapshot == nil)
        print("Manual fulfillment actual-store checks passed: primary receipts, stale auxiliary/finally fences, draft preservation, cancellation, duplicate save, owner reset and access denial. Memory adapters/Auth shim only.")
    }
}
