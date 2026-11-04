import Foundation

// Compile as the test-only FirebaseAuth module. No SDK, login or network initialization.
public typealias AuthStateDidChangeListenerHandle = UUID
public final class User {
    public let uid: String
    public init(_ uid: String) { self.uid = uid }
}
public final class Auth {
    private static let instance = Auth()
    public static func auth() -> Auth { instance }
    private var listeners: [UUID: (Auth, User?) -> Void] = [:]
    public var currentUser: User? {
        didSet { for listener in Array(listeners.values) { listener(self, currentUser) } }
    }
    public func addStateDidChangeListener(_ listener: @escaping (Auth, User?) -> Void) -> AuthStateDidChangeListenerHandle {
        let id = UUID(); listeners[id] = listener; listener(self, currentUser); return id
    }
    public func removeStateDidChangeListener(_ handle: AuthStateDidChangeListenerHandle) { listeners[handle] = nil }
}
