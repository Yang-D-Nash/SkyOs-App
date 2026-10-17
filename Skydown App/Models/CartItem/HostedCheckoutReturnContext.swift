import Foundation

enum HostedCheckoutRedirectStatus: Equatable { case success, cancel }

struct HostedCheckoutRedirectEvent: Equatable {
    let status: HostedCheckoutRedirectStatus
    let orderID: String?
    let sessionID: String?
}

/// Correlation, not authentication or proof of payment. Server payment state remains authoritative.
struct HostedCheckoutReturnContext {
    let orderID: String
    let sessionID: String?

    func accepts(_ event: HostedCheckoutRedirectEvent) -> Bool {
        guard !orderID.isEmpty, event.orderID != nil || event.sessionID != nil else { return false }
        if let returnedOrder = event.orderID, returnedOrder != orderID { return false }
        if let returnedSession = event.sessionID, returnedSession != sessionID { return false }
        return true
    }
}
