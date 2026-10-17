import Foundation
import FirebaseAuth
import FirebaseFunctions

/// Explicit recovery of an existing server request; does not submit a new cart or change payment state.
@MainActor
final class FirebaseCheckoutRequestRecovery: CheckoutRequestRecovering {
    private let functions: Functions
    init(functions: Functions = Functions.functions(region: "us-central1")) { self.functions = functions }

    func recover(uid: String, requestID: String) async throws -> HostedCheckoutSession? {
        guard Auth.auth().currentUser?.uid == uid, UUID(uuidString: requestID) != nil else {
            throw CheckoutResumeFailure.account
        }
        let result = try await functions.httpsCallable("recoverMerchCheckoutRequest")
            .call(["checkoutRequestID": requestID])
        guard Auth.auth().currentUser?.uid == uid, !Task.isCancelled else { throw CancellationError() }
        guard let data = result.data as? [String: Any], let found = data["found"] as? Bool else {
            throw CheckoutResumeFailure.unverified
        }
        guard found else { return nil }
        guard let orderID = data["orderId"] as? String, !orderID.isEmpty, !orderID.contains("/"),
              let rawURL = data["checkoutUrl"] as? String, let url = URL(string: rawURL) else {
            throw CheckoutResumeFailure.unverified
        }
        return HostedCheckoutSession(orderID: orderID, checkoutURL: url, sessionID: data["sessionId"] as? String)
    }
}
