import Foundation

struct ProductionPackageLink: Identifiable {
    private static let hosts: Set<String> = ["skydown-a6add.web.app", "www.skydown.de"]
    private static let prefix = "/paket/"
    let id: String

    init?(url: URL) {
        guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
              components.scheme == "https", let host = components.percentEncodedHost,
              Self.hosts.contains(host),
              components.user == nil, components.password == nil, components.port == nil,
              components.query == nil, components.fragment == nil,
              url.absoluteString.hasPrefix("https://\(host)\(Self.prefix)"),
              components.percentEncodedPath.hasPrefix(Self.prefix) else { return nil }
        let id = String(components.percentEncodedPath.dropFirst(Self.prefix.count))
        guard id.range(of: #"\A[a-z0-9][a-z0-9-]{0,62}\z"#, options: .regularExpression) != nil else { return nil }
        self.id = id
    }
}
