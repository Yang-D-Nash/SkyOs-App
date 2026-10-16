import Foundation
import FirebaseFunctions

struct FirebaseManusKeyValidator: ManusKeyValidating {
    nonisolated init() {}

    func validate(apiKey: String) async throws -> ManusKeyValidationResponse {
        let result = try await Functions.functions(region: "us-central1").invokeCallable(
            "validateManusApiKey", payload: ["apiKey": apiKey]
        )
        guard let payload = result.data as? [String: Any],
              let valid = payload["valid"] as? Bool else {
            throw CocoaError(.coderReadCorrupt)
        }
        // Do not forward provider messages that might contain credentials.
        return ManusKeyValidationResponse(isValid: valid)
    }
}
