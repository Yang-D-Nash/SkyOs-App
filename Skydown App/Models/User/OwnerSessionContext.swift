import Foundation

/// Local lifetime boundary for privileged editor state, never a permission grant.
@MainActor enum OwnerSessionContext {
    private(set) static var revision: UInt64 = 0
    private static let changed = Notification.Name("skydown.ownerSessionContextChanged")
    static func invalidate() {
        revision &+= 1
        NotificationCenter.default.post(name: changed, object: nil)
    }
    static func observe(_ handler: @escaping @MainActor () -> Void) -> NSObjectProtocol {
        NotificationCenter.default.addObserver(forName: changed, object: nil, queue: .main) { _ in
            MainActor.assumeIsolated { handler() }
        }
    }
}
