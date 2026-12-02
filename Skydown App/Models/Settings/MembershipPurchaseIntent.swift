import Foundation
import CoreFoundation

// A launch admission is NOT a receipt or an entitlement. Replayed/partial responses never launch a store.
struct MembershipPurchaseIntent: Equatable {
    let accountID: String
    let requestID: String
    let provider: String
    let plan: String
    let period: String
    let productID: String
    var payload: [String: String] {
        ["accountID": accountID, "requestID": requestID, "provider": provider, "plan": plan, "period": period, "productID": productID]
    }
    func accepts(_ response: [String: Any]) -> Bool {
        guard let launch = response["launchAllowed"] as? NSNumber,
              CFGetTypeID(launch) == CFBooleanGetTypeID(), launch.boolValue else { return false }
        return payload.allSatisfy { key, expected in
            guard let actual = response[key] as? String else { return false }
            return actual.utf16.elementsEqual(expected.utf16)
        }
    }
}
