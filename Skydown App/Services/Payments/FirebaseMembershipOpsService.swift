import Foundation
import FirebaseAuth
import FirebaseFunctions

@MainActor final class FirebaseMembershipOpsService: MembershipOpsServing {
    nonisolated static var currentUID: String? { Auth.auth().currentUser?.uid }
    private let functions = Functions.functions(region: "us-central1")
    func call(_ name: String, payload: [String: Any]) async throws -> [String: Any] {
        let result = try await functions.invokeCallable(name, payload: payload)
        return result.data as? [String: Any] ?? [:]
    }
}
