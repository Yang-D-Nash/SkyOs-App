import Foundation

/// Future callable transport is injected; default does not initialize Firebase or issue requests.
@MainActor final class OwnerNetReviewGateway: OwnerNetReviewServing {
    typealias Transport = ([String: Any]) async throws -> [String: Any]
    private let enabled: Bool; private let transport: Transport?
    init(enabled: Bool = false, transport: Transport? = nil) { self.enabled = enabled; self.transport = transport }
    private func call<T: Decodable>(_ payload: [String: Any], as type: T.Type) async throws -> T {
        guard enabled, let transport else { throw OwnerNetReviewIssue.unavailable }
        let raw = try await transport(payload)
        return try JSONDecoder().decode(type, from: JSONSerialization.data(withJSONObject: raw))
    }
    func reports() async throws -> OwnerNetReportList {
        guard enabled else { return .init(schemaVersion: 1, status: "unavailable", limitedTo: nil, reports: nil) }
        return try await call(["action": "list"], as: OwnerNetReportList.self)
    }
    func inspect(_ reportKey: String) async throws -> OwnerNetReview { try await call(["action": "inspect", "reportKey": reportKey], as: OwnerNetReview.self) }
    func approve(_ approval: OwnerNetApproval) async throws -> OwnerNetApprovalResult {
        let raw = try JSONSerialization.jsonObject(with: JSONEncoder().encode(approval)) as? [String: Any]
        guard let raw else { throw OwnerNetReviewIssue.invalidResponse }
        return try await call(raw, as: OwnerNetApprovalResult.self)
    }
}
