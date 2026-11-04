import Foundation

@main
struct CheckoutReturnContextChecks {
    @MainActor private static var assertions = 0
    @MainActor private static func check(_ condition: @autoclosure () -> Bool, _ label: String) {
        assertions += 1
        precondition(condition(), label)
    }
    @MainActor static func main() {
        let accountA = HostedCheckoutReturnContext(orderID: "order-a", sessionID: "session-a")
        let accountB = HostedCheckoutReturnContext(orderID: "order-b", sessionID: "session-b")
        // Same vectors as CheckoutReturnLinkTest; status never establishes payment authority.
        struct Vector {
            let id: String, order: String
            let session: String?, returnedOrder: String?, returnedSession: String?
            let expected: Bool
            init(_ id: String, _ order: String, _ session: String?, _ returnedOrder: String?, _ returnedSession: String?, _ expected: Bool) {
                self.id = id; self.order = order; self.session = session
                self.returnedOrder = returnedOrder; self.returnedSession = returnedSession; self.expected = expected
            }
        }
        let vectors = [
            Vector("exact", "order-a", "session-a", "order-a", "session-a", true),
            Vector("order-only", "order-a", "session-a", "order-a", nil, true),
            Vector("session-only", "order-a", "session-a", nil, "session-a", true),
            Vector("no-ids", "order-a", "session-a", nil, nil, false),
            Vector("wrong-order-matching-session", "order-a", "session-a", "order-b", "session-a", false),
            Vector("matching-order-wrong-session", "order-a", "session-a", "order-a", "session-b", false),
            Vector("both-wrong", "order-a", "session-a", "order-b", "session-b", false),
            Vector("reused-old-event-new-context", "order-b", "session-b", "order-a", "session-a", false),
            Vector("unknown-stored-session-both-ids", "order-a", nil, "order-a", "session-a", false),
            Vector("unknown-stored-session-session-only", "order-a", nil, nil, "session-a", false),
            Vector("unknown-stored-session-order-only", "order-a", nil, "order-a", nil, true),
            Vector("unknown-stored-session-no-ids", "order-a", nil, nil, nil, false),
            Vector("missing-stored-order", "", "session-a", nil, "session-a", false),
            Vector("empty-returned-order", "order-a", "session-a", "", "session-a", false),
            Vector("reused-old-session-same-order", "order-a", "session-new", "order-a", "session-a", false),
            Vector("foreign-order-only", "order-a", "session-a", "order-b", nil, false),
            Vector("foreign-session-only", "order-a", "session-a", nil, "session-b", false),
        ]
        for status: HostedCheckoutRedirectStatus in [.success, .cancel] {
            for vector in vectors {
                let context = HostedCheckoutReturnContext(orderID: vector.order, sessionID: vector.session)
                let event = HostedCheckoutRedirectEvent(status: status, orderID: vector.returnedOrder, sessionID: vector.returnedSession)
                check(context.accepts(event) == vector.expected, "\(vector.id)/\(status)")
            }
        }
        let redirects = HostedCheckoutRedirectStore()
        for raw in [
            "https://checkout-success?orderId=order-a",
            "skydown://checkout-success/other?orderId=order-a",
            "skydown://user@checkout-success?orderId=order-a",
            "skydown://checkout-success:443?orderId=order-a",
            "skydown://checkout-success?orderId=order-a&orderId=order-b",
            "skydown://checkout-cancel?sessionId=a&sessionId=b",
        ] {
            check(!redirects.handle(URL(string: raw)!), "redirect/reject")
            check(redirects.latestEvent == nil, "redirect/reject-no-event")
        }
        check(redirects.handle(URL(string: "skydown://checkout-success?orderId=order-a&sessionId=session-a")!), "redirect/success-parsed")
        check(redirects.latestEvent.map(accountA.accepts) == true, "redirect/matching-context")
        check(redirects.latestEvent.map(accountB.accepts) == false, "redirect/foreign-context")
        redirects.clear()
        check(redirects.latestEvent == nil, "redirect/cleared")
        check(redirects.handle(URL(string: "skydown://checkout-cancel?orderId=order-a&sessionId=session-a")!), "redirect/cancel-parsed")
        check(redirects.latestEvent?.status == .cancel, "redirect/cancel-status-only")
        redirects.clear()
        check(redirects.latestEvent == nil, "redirect/cancel-cleared")
        print("Checkout return context/redirect store: \(assertions) assertions passed (17 paired correlation vectors × both statuses); no payment, server or storage used.")
    }
}
