import Foundation
import FirebaseAuth
import FirebaseFunctions

/// Lifecycle/denial handling for owner-only chat APIs. Server authorization remains final.
@MainActor final class FirebaseOwnerAccessBinding {
    private let uid: String
    private let epoch: DirectChatAccountEpoch
    private var authHandle: AuthStateDidChangeListenerHandle?
    private var denialObserver: NSObjectProtocol?
    private static let denied = Notification.Name("skydown.ownerChatAccessDenied")
    var onChange: (() -> Void)?
    init(uid: String) {
        self.uid = uid
        let epoch = DirectChatAccountEpoch(uid: Auth.auth().currentUser?.uid)
        self.epoch = epoch
        authHandle = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            if epoch.observe(uid: user?.uid) { Task { @MainActor [weak self] in self?.onChange?() } }
        }
        denialObserver = NotificationCenter.default.addObserver(forName: Self.denied, object: nil, queue: .main) { [weak self] note in
            let deniedUID = note.object as? String
            Task { @MainActor [weak self] in guard let self, deniedUID == self.uid else { return }; self.onChange?() }
        }
    }
    deinit {
        if let authHandle { Auth.auth().removeStateDidChangeListener(authHandle) }
        if let denialObserver { NotificationCenter.default.removeObserver(denialObserver) }
    }
    func capture() throws -> Int {
        guard Auth.auth().currentUser?.uid == uid, let value = epoch.capture(uid: uid) else { throw CancellationError() }
        return value
    }
    func validate(_ captured: Int) throws {
        guard !Task.isCancelled, Auth.auth().currentUser?.uid == uid,
              epoch.accepts(uid: uid, epoch: captured) else { throw CancellationError() }
    }
    func rethrowFailure(_ error: Error, captured: Int) throws -> Never {
        try validate(captured)
        let value = error as NSError
        if value.domain == FunctionsErrorDomain,
           let code = FunctionsErrorCode(rawValue: value.code), code == .permissionDenied || code == .unauthenticated {
            NotificationCenter.default.post(name: Self.denied, object: uid)
            throw CancellationError()
        }
        throw error
    }
}
