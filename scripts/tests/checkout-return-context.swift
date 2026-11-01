import Foundation

@main
struct CheckoutReturnContextChecks {
    @MainActor static func main() {
        let accountA = HostedCheckoutReturnContext(orderID: "order-a", sessionID: "session-a")
        let accountB = HostedCheckoutReturnContext(orderID: "order-b", sessionID: "session-b")
        for status: HostedCheckoutRedirectStatus in [.success, .cancel] {
            let valid = HostedCheckoutRedirectEvent(status: status, orderID: "order-a", sessionID: "session-a")
            precondition(accountA.accepts(valid))
            precondition(!accountB.accepts(valid))
            precondition(accountA.accepts(.init(status: status, orderID: "order-a", sessionID: nil)))
            precondition(accountA.accepts(.init(status: status, orderID: nil, sessionID: "session-a")))
            precondition(!accountA.accepts(.init(status: status, orderID: "order-a", sessionID: "session-b")))
            precondition(!accountA.accepts(.init(status: status, orderID: "order-b", sessionID: "session-a")))
            precondition(!accountA.accepts(.init(status: status, orderID: nil, sessionID: nil)))
        }
        precondition(!HostedCheckoutReturnContext(orderID: "", sessionID: "session-a")
            .accepts(.init(status: .success, orderID: nil, sessionID: "session-a")))
        let redirects = HostedCheckoutRedirectStore()
        for raw in [
            "https://checkout-success?orderId=order-a",
            "skydown://checkout-success/other?orderId=order-a",
            "skydown://user@checkout-success?orderId=order-a",
            "skydown://checkout-success:443?orderId=order-a",
            "skydown://checkout-success?orderId=order-a&orderId=order-b",
            "skydown://checkout-cancel?sessionId=a&sessionId=b",
        ] {
            precondition(!redirects.handle(URL(string: raw)!))
            precondition(redirects.latestEvent == nil)
        }
        precondition(redirects.handle(URL(string: "skydown://checkout-success?orderId=order-a&sessionId=session-a")!))
        precondition(redirects.latestEvent.map(accountA.accepts) == true)
        precondition(redirects.latestEvent.map(accountB.accepts) == false)
        redirects.clear()
        precondition(redirects.latestEvent == nil)
        precondition(redirects.handle(URL(string: "skydown://checkout-cancel?orderId=order-a&sessionId=session-a")!))
        precondition(redirects.latestEvent?.status == .cancel)
        redirects.clear()
        print("15 checkout correlations plus real redirect-store parser/rejection/clear checks passed; no payment, server or storage used.")
    }
}
