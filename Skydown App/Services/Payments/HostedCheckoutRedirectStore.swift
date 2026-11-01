import Foundation
import Combine

@MainActor
final class HostedCheckoutRedirectStore: ObservableObject {
    @Published private(set) var latestEvent: HostedCheckoutRedirectEvent?

    func handle(_ url: URL) -> Bool {
        guard url.scheme?.lowercased() == "skydown" else {
            return false
        }

        let status: HostedCheckoutRedirectStatus
        switch url.host?.lowercased() {
        case "checkout-success":
            status = .success
        case "checkout-cancel":
            status = .cancel
        default:
            return false
        }

        let components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        let query = components?.queryItems ?? []
        guard url.user == nil, url.password == nil, url.port == nil,
              url.path.isEmpty || url.path == "/",
              ["orderId", "sessionId"].allSatisfy({ key in
                  let values = query.filter { $0.name == key }
                  return values.count <= 1 && (values.first?.value?.count ?? 0) <= 256
              }) else { return false }
        let orderID = components?.queryItems?.first { $0.name == "orderId" }?.value?.trimmedNonEmpty
        let sessionID = components?.queryItems?.first { $0.name == "sessionId" }?.value?.trimmedNonEmpty

        latestEvent = HostedCheckoutRedirectEvent(
            status: status,
            orderID: orderID,
            sessionID: sessionID
        )
        return true
    }

    func clear() {
        latestEvent = nil
    }
}

private extension String {
    var trimmedNonEmpty: String? {
        let trimmed = trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}
