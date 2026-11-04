import Foundation

// The production default symbol is present only to compile the injected store.
// This executable must never initialize a Keychain/Security persistence adapter.
@MainActor final class KeychainCheckoutResumePersistence: CheckoutResumePersisting {
    func load(uid: String) throws -> CheckoutResumeRecord? {
        fatalError("Device persistence is forbidden in memory checkout tests")
    }
    func save(_ record: CheckoutResumeRecord) throws {
        fatalError("Device persistence is forbidden in memory checkout tests")
    }
    func remove(uid: String) throws {
        fatalError("Device persistence is forbidden in memory checkout tests")
    }
}
