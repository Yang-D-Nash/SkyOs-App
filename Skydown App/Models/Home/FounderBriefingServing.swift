import Foundation

struct FounderBriefingResponse {
    let privateText: String
    let groupText: String
    let metaLine: String?
}

@MainActor
protocol FounderBriefingServing {
    func request(uid: String, target: String, date: String, requestID: String) async throws -> FounderBriefingResponse
    func refreshClaims() async
    func shouldRefreshClaims(after error: Error) -> Bool
}
