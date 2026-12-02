import Foundation
import FirebaseFunctions

protocol MembershipPurchaseAdmissionServing {
    func inspect(accountID: String) async throws -> MembershipRecoveryAdmission?
    func reserve(_ intent: MembershipPurchaseIntent) async throws
    func cancel(_ intent: MembershipPurchaseIntent) async throws
}

struct FirebaseMembershipPurchaseAdmission: MembershipPurchaseAdmissionServing {
    private let functions = Functions.functions(region: "us-central1")
    func inspect(accountID: String) async throws -> MembershipRecoveryAdmission? {
        let result = try await functions.invokeCallable("aiSubscriptionPurchaseGate", payload: ["action": "inspect", "accountID": accountID])
        guard let data = result.data as? [String: Any], let responseID = data["accountID"] as? String,
              responseID.utf16.elementsEqual(accountID.utf16), let raw = data["admission"] else { throw AISubscriptionSyncError.invalidResponse }
        if raw is NSNull { return nil }
        guard let value = raw as? [String: Any], let status = value["status"] as? String, ["reserved", "confirmed", "canceled"].contains(status),
              let provider = value["provider"] as? String, ["app_store", "play_store", "stripe"].contains(provider),
              let productID = value["productID"] as? String, !productID.isEmpty else { throw AISubscriptionSyncError.accountReview }
        return .init(status: status, provider: provider, productID: productID)
    }
    func reserve(_ intent: MembershipPurchaseIntent) async throws {
        let result = try await functions.invokeCallable("aiSubscriptionPurchaseGate", payload: intent.payload.merging(["action": "reserve"]) { _, new in new })
        guard let data = result.data as? [String: Any], intent.accepts(data) else { throw AISubscriptionSyncError.accountReview }
    }
    func cancel(_ intent: MembershipPurchaseIntent) async throws {
        let result = try await functions.invokeCallable("aiSubscriptionPurchaseGate", payload: ["action": "cancel", "accountID": intent.accountID, "requestID": intent.requestID])
        guard let data = result.data as? [String: Any], data["canceled"] as? Bool == true else { throw AISubscriptionSyncError.accountReview }
    }
}
