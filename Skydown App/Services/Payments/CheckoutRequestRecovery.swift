import Foundation
import FirebaseAuth
import FirebaseFunctions

/// Recovers an existing request or explicitly closes an unaccepted V2 request. Never submits a new cart.
@MainActor
final class FirebaseCheckoutRequestRecovery: CheckoutRequestRecovering {
    private let functions: Functions
    init(functions: Functions = Functions.functions(region: "us-central1")) { self.functions = functions }

    func recover(uid: String, requestID: String) async throws -> CheckoutRequestOutcome {
        try await call(uid: uid, requestID: requestID, closing: false)
    }

    func closeWithoutOrder(uid: String, requestID: String) async throws -> CheckoutRequestOutcome {
        try await call(uid: uid, requestID: requestID, closing: true)
    }

    private func call(uid: String, requestID: String, closing: Bool) async throws -> CheckoutRequestOutcome {
        guard Auth.auth().currentUser?.uid == uid, UUID(uuidString: requestID) != nil else {
            throw CheckoutResumeFailure.account
        }
        let result = try await functions.httpsCallable("recoverMerchCheckoutRequest")
            .call(["checkoutRequestID": requestID, "checkoutRequestProtocolVersion": 2,
                   "action": closing ? "close_without_order" : "recover"])
        guard Auth.auth().currentUser?.uid == uid, !Task.isCancelled else { throw CancellationError() }
        guard let data = result.data as? [String: Any], let found = data["found"] as? Bool else {
            throw CheckoutResumeFailure.unverified
        }
        if let state = data["state"] as? String {
            guard found, data["checkoutRequestID"] as? String == requestID.lowercased(),
                  data["checkoutRequestProtocolVersion"] as? Int == 2 else { throw CheckoutResumeFailure.unverified }
            switch state {
            case "closed_without_order":
                guard data["closureVersion"] as? Int == 1 else { throw CheckoutResumeFailure.unverified }
                return .closedWithoutOrder
            case "order_exists" where closing: return .orderExists
            default: throw CheckoutResumeFailure.unverified
            }
        }
        guard !closing else { throw CheckoutResumeFailure.unverified }
        guard found else { return .notFound }
        guard let orderID = data["orderId"] as? String, !orderID.isEmpty, !orderID.contains("/"),
              let rawURL = data["checkoutUrl"] as? String, let url = URL(string: rawURL) else {
            throw CheckoutResumeFailure.unverified
        }
        return .session(HostedCheckoutSession(orderID: orderID, checkoutURL: url, sessionID: data["sessionId"] as? String))
    }
}
