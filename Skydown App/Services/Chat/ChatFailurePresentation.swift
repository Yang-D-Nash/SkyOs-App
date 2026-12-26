import Foundation
import FirebaseFunctions

/// User copy is chosen by typed failure, never provided by the remote service.
enum ChatFailurePresentation {
    static func message(for error: Error) -> String {
        let value = error as NSError
        if value.domain == NSURLErrorDomain {
            switch URLError.Code(rawValue: value.code) {
            case .timedOut: return AppLocalized.text("chat.external.timeout", fallback: "The service did not respond in time. Refresh to check the result before retrying.")
            case .notConnectedToInternet, .networkConnectionLost, .cannotFindHost, .cannotConnectToHost:
                return AppLocalized.text("chat.external.unavailable", fallback: "The service is temporarily unavailable.")
            default: break
            }
        }
        if value.domain == FunctionsErrorDomain, let code = FunctionsErrorCode(rawValue: value.code) {
            switch code {
            case .unauthenticated:
                return AppLocalized.text("chat.external.session", fallback: "Your session could not be verified. Open the app again or sign in again.")
            case .permissionDenied:
                return AppLocalized.text("chat.external.denied", fallback: "Your account does not have access to this action.")
            case .unavailable, .unimplemented:
                return AppLocalized.text("chat.external.unavailable", fallback: "The service is temporarily unavailable.")
            case .deadlineExceeded:
                return AppLocalized.text("chat.external.timeout", fallback: "The service did not respond in time. Refresh to check the result before retrying.")
            case .resourceExhausted:
                return AppLocalized.text("chat.external.limit", fallback: "The usage limit has been reached. Try again later.")
            case .aborted, .alreadyExists, .failedPrecondition:
                return AppLocalized.text("chat.external.changed", fallback: "The current state has changed or does not allow this action. Refresh before trying again.")
            case .notFound:
                return AppLocalized.text("chat.external.missing", fallback: "This entry is unavailable. Refresh the list and check your selection.")
            case .invalidArgument:
                return AppLocalized.text("chat.external.invalid", fallback: "Check your input and try again.")
            default: break
            }
        }
        return AppLocalized.text("chat.external.generic", fallback: "The result could not be confirmed. Refresh before repeating the action.")
    }
}
