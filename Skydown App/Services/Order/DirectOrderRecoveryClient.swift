import Foundation
import FirebaseAuth
import FirebaseFunctions

/// Reads only device data until the user explicitly confirms resending the original intent.
enum DirectOrderRecoveryClient {
    static func saved(owner: String) throws -> DirectOrderIntent? {
        guard Auth.auth().currentUser?.uid == owner else { throw DirectOrderJournalFailure.invalidOwner }
        let saved = try KeychainDirectOrderJournal().load(owner: owner)
        guard saved == nil || saved?.owner == owner else { throw DirectOrderJournalFailure.invalidOwner }
        return saved
    }
    static func payload(_ intent: DirectOrderIntent) throws -> [String: Any] { try DirectOrderRecoverySelection.payload(intent) }
    static func summary(_ intent: DirectOrderIntent) throws -> String { try DirectOrderRecoverySelection.summary(intent) }
    static func matches(_ intent: DirectOrderIntent, cart: [CartItem]) throws -> Bool { try DirectOrderRecoverySelection.matches(intent, cart: cart) }
    static func resume(_ intent: DirectOrderIntent) async throws -> String {
        try Task.checkCancellation()
        guard try saved(owner: intent.owner) == intent else { throw DirectOrderJournalFailure.conflictingIntent }
        var data = try payload(intent)
        data["directOrderRequestID"] = intent.requestID.uuidString.lowercased()
        let result = try await Functions.functions(region: "us-central1").invokeCallable("submitMerchOrder", payload: data)
        guard Auth.auth().currentUser?.uid == intent.owner,
              let receipt = result.data as? [String: Any], let order = receipt["orderId"] as? String, !order.isEmpty else {
            throw DirectOrderJournalFailure.conflictingIntent
        }
        guard try order == KeychainDirectOrderJournal.expectedOrderID(owner: intent.owner, requestID: intent.requestID) else {
            throw DirectOrderJournalFailure.conflictingIntent
        }
        return order
    }
}
