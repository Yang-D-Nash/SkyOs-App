import Foundation

/// Only actual provider-frame gestures may leave the privileged local wrapper.
enum YouTubeExternalNavigationPolicy {
    static func destination(_ url: URL, sourceScheme: String, sourceHost: String, sourcePort: Int) -> URL? {
        let host = sourceHost.lowercased()
        guard sourceScheme == "https", sourcePort == 0 || sourcePort == 443,
              host == "youtube.com" || host.hasSuffix(".youtube.com") ||
              host == "youtube-nocookie.com" || host.hasSuffix(".youtube-nocookie.com"),
              url.scheme?.lowercased() == "https", url.host?.isEmpty == false,
              url.user == nil, url.password == nil, url.port == nil || url.port == 443 else { return nil }
        return url
    }
}
