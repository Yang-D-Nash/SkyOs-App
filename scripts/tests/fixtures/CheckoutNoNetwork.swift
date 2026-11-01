import Foundation

// Only satisfy the production store's default factory symbols. Tests inject all
// dependencies; accidentally using a default immediately fails instead of using IO.
@MainActor final class FirebaseCheckoutResumeVerification: CheckoutResumeVerifying {
    func verify(uid: String, orderID: String, sessionID: String?) async throws -> CheckoutResumePaymentState {
        fatalError("Network verification is forbidden in local checkout tests")
    }
}
@MainActor final class FirebaseCheckoutRequestRecovery: CheckoutRequestRecovering {
    func recover(uid: String, requestID: String) async throws -> CheckoutRequestOutcome {
        fatalError("Network recovery is forbidden in local checkout tests")
    }
    func closeWithoutOrder(uid: String, requestID: String) async throws -> CheckoutRequestOutcome {
        fatalError("Network closure is forbidden in local checkout tests")
    }
}
extension Notification.Name {
    static let skydownAccountDeletionConfirmed = Notification.Name("local-test-account-deletion")
}
func skydownDebugLog(_ items: Any...) {}
