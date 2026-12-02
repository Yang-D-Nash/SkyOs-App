import FirebaseAuth

struct ProductionPackageAccount: Equatable {
    let uid: String
    let verified: Bool
}

@MainActor
final class ProductionPackageSession {
    private var listener: AuthStateDidChangeListenerHandle?

    var current: ProductionPackageAccount? {
        Auth.auth().currentUser.map { ProductionPackageAccount(uid: $0.uid, verified: $0.isEmailVerified) }
    }

    func observe(_ change: @escaping @MainActor (String?) -> Void) {
        stop()
        listener = Auth.auth().addStateDidChangeListener { _, user in
            let uid = user?.uid
            Task { @MainActor in change(uid) }
        }
    }

    func stop() {
        if let listener { Auth.auth().removeStateDidChangeListener(listener) }
        listener = nil
    }
}
