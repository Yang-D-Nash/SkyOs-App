import Foundation

/// Synchronous device-record boundary. Generation fences are not cross-file atomicity or fsync.
@MainActor
final class CheckoutResumeRecordStore {
    private(set) var record: CheckoutResumeRecord?
    private(set) var uid: String?
    private(set) var generation = UUID()
    private var writeID: UUID?
    private let persistence: any CheckoutResumePersisting

    init(persistence: any CheckoutResumePersisting) { self.persistence = persistence }

    @discardableResult
    func begin(uid: String?) -> UUID {
        generation = UUID()
        writeID = nil
        self.uid = uid
        record = nil
        return generation
    }

    func load(generation expected: UUID) throws -> CheckoutResumeRecord? {
        guard generation == expected else { throw CheckoutResumeFailure.account }
        guard let uid else { return nil }
        let loaded = try persistence.load(uid: uid)
        guard generation == expected, self.uid == uid,
              loaded == nil || loaded?.ownerUID == uid else { throw CheckoutResumeFailure.account }
        record = loaded
        return loaded
    }

    func save(_ updated: CheckoutResumeRecord) throws {
        guard uid == updated.ownerUID, writeID == nil else { throw CheckoutResumeFailure.account }
        let identity = generation
        let operation = UUID()
        writeID = operation
        defer { if writeID == operation { writeID = nil } }
        try persistence.save(updated)
        guard generation == identity, uid == updated.ownerUID, writeID == operation else {
            throw CheckoutResumeFailure.account
        }
        record = updated
    }

    func remove(uid: String) {
        do { try persistence.remove(uid: uid) }
        catch { skydownDebugLog("Checkout local deletion cleanup could not complete.") }
    }
}
