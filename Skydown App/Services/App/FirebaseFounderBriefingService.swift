import Foundation
import FirebaseFunctions

/// Firebase transport only. Session ownership and presentation remain with the caller.
struct FirebaseFounderBriefingService: FounderBriefingServing {
    // No SDK instance/state is created until a request. Safe as an injected default.
    nonisolated init() {}

    func request(uid: String, target: String, date: String, requestID: String) async throws -> FounderBriefingResponse {
        let payload: [String: Any] = [
            "trigger": "home_founder_briefing",
            "source": "ios_home_owner_buttons",
            "automationScope": "owner",
            "data": ["uid": uid, "mode": "briefing", "briefingTarget": target,
                     "date": date, "requestId": requestID, "isOwner": true],
        ]
        let result = try await Functions.functions(region: "us-central1")
            .invokeCallable("triggerWorkflowAutomation", payload: payload)
        return try FounderBriefingResponseParser.decode(result.data, target: target)
    }

    func refreshClaims() async {
        _ = try? await Functions.functions(region: "us-central1")
            .invokeCallable("syncCurrentUserClaims", payload: [:])
    }

    func shouldRefreshClaims(after error: Error) -> Bool {
        let error = error as NSError
        guard error.domain == FunctionsErrorDomain,
              let code = FunctionsErrorCode(rawValue: error.code) else { return false }
        return code == .permissionDenied || code == .unauthenticated
    }
}
