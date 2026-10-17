import Foundation
import FirebaseAuth
import FirebaseFirestore

/// Server document, not local cache or a browser-return parameter, determines payment state.
@MainActor
final class FirebaseCheckoutResumeVerification: CheckoutResumeVerifying {
    private let firestore: Firestore
    init(firestore: Firestore = Firestore.firestore()) { self.firestore = firestore }

    func verify(uid: String, orderID: String, sessionID: String?) async throws -> CheckoutResumePaymentState {
        guard Auth.auth().currentUser?.uid == uid, !orderID.isEmpty, !orderID.contains("/") else {
            throw CheckoutResumeFailure.account
        }
        let snapshot = try await firestore.collection("orders").document(orderID).getDocument(source: .server)
        guard Auth.auth().currentUser?.uid == uid, !Task.isCancelled else { throw CancellationError() }
        guard snapshot.exists, !snapshot.metadata.isFromCache, !snapshot.metadata.hasPendingWrites,
              let data = snapshot.data(), data["orderOwnerUid"] as? String == uid else {
            throw CheckoutResumeFailure.unverified
        }
        if let sessionID, data["stripeCheckoutSessionId"] as? String != sessionID {
            throw CheckoutResumeFailure.unverified
        }
        switch data["paymentStatus"] as? String {
        case "confirmed": return .paid
        case "expired", "failed": return .terminalUnpaid
        default: return .unresolved
        }
    }
}
