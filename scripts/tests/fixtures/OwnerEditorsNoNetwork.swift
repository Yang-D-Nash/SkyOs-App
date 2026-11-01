import Foundation

// Default adapters are forbidden. Explicit memory services are injected into real stores.
final class FirestoreAdminUserManagementService: AdminUserManagementServicing {
    func observeUsers(_ onChange: @escaping @MainActor (Result<[User], Error>) -> Void) -> () -> Void { fatalError("Network forbidden") }
    func updateUser(_ user: User) async throws { fatalError("Network forbidden") }
}
@MainActor final class FirebaseMembershipOpsService: MembershipOpsServing {
    nonisolated static var currentUID: String? { fatalError("Auth SDK forbidden") }
    func call(_ name: String, payload: [String: Any]) async throws -> [String: Any] { fatalError("Network forbidden") }
}
// The real SDK error classifier is compile-checked separately, not tested by this fixture.
enum MerchOwnerAccessFailure {
    static func isDenied(_ error: Error) -> Bool { (error as NSError).domain == "test.denied" }
}
