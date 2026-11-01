import Foundation

@MainActor protocol MembershipOpsServing {
    func call(_ name: String, payload: [String: Any]) async throws -> [String: Any]
}
