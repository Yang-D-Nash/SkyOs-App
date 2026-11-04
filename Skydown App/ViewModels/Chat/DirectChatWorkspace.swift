import Foundation
import Combine

/// One account/login-scoped RAM workspace. Construction is lazy; this owner never starts chat IO.
@MainActor
final class DirectChatWorkspace: ObservableObject {
    @Published private var retainedStore: DirectChatStore?
    @Published private(set) var accountRevision: UInt64 = 0
    private var userID: String?
    private var epoch: UUID?
    private struct Identity: Equatable { let uid: String; let epoch: UUID }
    private var retainedIdentity: Identity?
    private var changingAccount = false
    private var preparing = false
    private let factory: (String) -> DirectChatStore
    private var accountObservation: AnyCancellable?

    init(factory: @escaping (String) -> DirectChatStore) { self.factory = factory }

    /// The composition root supplies an atomic post-mutation account event on the main actor.
    /// No scheduling hop: an account change must revoke retained private data synchronously.
    func bindAccounts(_ accounts: AnyPublisher<(userID: String?, epoch: UUID), Never>) {
        accountObservation = accounts.sink { [weak self] account in
            self?.bindAccount(uid: account.userID, epoch: account.epoch)
        }
    }

    func bindAccount(uid: String?, epoch: UUID) {
        guard userID != uid || self.epoch != epoch else { return }
        changingAccount = true
        defer { changingAccount = false }
        retainedIdentity = nil
        userID = uid
        self.epoch = epoch
        let previous = retainedStore
        retainedStore = nil
        previous?.retire()
        accountRevision &+= 1
    }

    func store(uid: String, epoch: UUID) -> DirectChatStore? {
        guard matches(uid: uid, epoch: epoch), retainedIdentity == Identity(uid: uid, epoch: epoch) else { return nil }
        return retainedStore
    }

    /// Opening a view may prepare the current account; a stale view must never rebind its old one.
    @discardableResult
    func prepare(uid: String, epoch: UUID) -> DirectChatStore? {
        guard matches(uid: uid, epoch: epoch) else { return nil }
        if let existing = store(uid: uid, epoch: epoch) { return existing }
        guard !preparing else { return nil }
        preparing = true
        defer { preparing = false }
        let candidate = factory(uid)
        guard matches(uid: uid, epoch: epoch) else {
            candidate.retire()
            return nil
        }
        retainedIdentity = Identity(uid: uid, epoch: epoch)
        retainedStore = candidate
        return candidate
    }

    private func matches(uid: String, epoch: UUID) -> Bool {
        !changingAccount && !uid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && userID == uid && self.epoch == epoch
    }
}
