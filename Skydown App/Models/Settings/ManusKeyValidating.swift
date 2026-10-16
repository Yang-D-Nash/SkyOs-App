import Foundation

struct ManusKeyValidationResponse {
    let isValid: Bool
}

@MainActor
protocol ManusKeyValidating {
    func validate(apiKey: String) async throws -> ManusKeyValidationResponse
}

enum ManusKeyValidationStatus: String {
    case unvalidated
    case keyValid = "key_valid"
    case keyInvalid = "key_invalid"
    case awaitingExternalAuth = "awaiting_external_auth"
    case fallbackInternal = "fallback_internal"
    case externalFailed = "external_failed"
}

struct ManusKeyValidationFeedback {
    enum Kind { case success, warning, error }
    let message: String
    let kind: Kind
}
