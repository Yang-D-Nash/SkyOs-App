// Test-only account holder. No Firebase Auth SDK or sign-in calls.
public final class User {
    public let uid: String
    public init(_ uid: String) { self.uid = uid }
}
public final class Auth {
    public static let shared = Auth()
    public static func auth() -> Auth { shared }
    public var currentUser: User?
}
