import Foundation

struct ProductionPackageLink: Identifiable {
    let id: String

    init?(url: URL) {
        guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
              components.scheme == "https", components.host == "skydown-a6add.web.app",
              components.user == nil, components.password == nil, components.port == nil,
              components.query == nil, components.fragment == nil,
              components.percentEncodedPath.hasPrefix("/paket/") else { return nil }
        let id = String(components.percentEncodedPath.dropFirst("/paket/".count))
        guard id.range(of: "^[a-z0-9][a-z0-9-]{0,62}$", options: .regularExpression) != nil else { return nil }
        self.id = id
    }
}
