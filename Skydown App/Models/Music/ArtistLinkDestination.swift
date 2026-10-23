import Foundation

/// Canonical artist destination, never a search result or a nested URL treated as an ID.
func canonicalSpotifyArtistURL(_ raw: String?) -> URL? {
    guard let raw else { return nil }
    let value = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    let id: String
    if value.hasPrefix("spotify:artist:") {
        id = String(value.dropFirst("spotify:artist:".count))
    } else if value.range(of: "^[A-Za-z0-9]{22}$", options: .regularExpression) != nil {
        id = value
    } else {
        guard let parts = URLComponents(string: value), parts.scheme?.lowercased() == "https",
              parts.host?.lowercased() == "open.spotify.com", parts.user == nil, parts.password == nil,
              parts.port == nil || parts.port == 443 else { return nil }
        var segments = parts.path.split(separator: "/").map(String.init)
        if segments.first?.hasPrefix("intl-") == true { segments.removeFirst() }
        guard segments.count == 2, segments[0] == "artist" else { return nil }
        id = segments[1]
    }
    guard id.range(of: "^[A-Za-z0-9]{22}$", options: .regularExpression) != nil else { return nil }
    return URL(string: "https://open.spotify.com/artist/\(id)")
}
