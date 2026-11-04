import Foundation

/// Local cancellation fence; Firestore Rules still authorize every attempted write.
final class ArtistPageMutationLease: @unchecked Sendable {
    private let lock = NSLock()
    private var valid = true

    func invalidate() {
        lock.lock(); defer { lock.unlock() }
        valid = false
    }

    func check() throws {
        lock.lock(); defer { lock.unlock() }
        guard valid else { throw CancellationError() }
    }
}
