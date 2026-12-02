import Foundation

/// Atomic local one-shot reservation. No delete/reset API, synchronisation or token minting.
struct AttemptJournal: SandboxAttemptJournaling {
    private let service = "com.skydown.sandbox-receipt-client.attempt.v1"
    let storage: any AttemptStorage

    func isReserved(_ context: CaptureContext) throws -> Bool {
        switch storage.lookup(service: service, account: context.runID.uuidString) {
        case .found: return true
        case .missing: return false
        case .unavailable: throw CaptureFailure.storageUnavailable
        }
    }

    func reserve(_ context: CaptureContext) throws {
        switch storage.insert(service: service, account: context.runID.uuidString, data: Data("reserved-before-storekit-v1".utf8)) {
        case .inserted: return
        case .duplicate: throw CaptureFailure.attemptAlreadyReserved
        case .unavailable: throw CaptureFailure.storageUnavailable
        }
    }
}
