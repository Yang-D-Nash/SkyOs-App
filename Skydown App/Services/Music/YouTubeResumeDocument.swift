import Foundation

enum YouTubeResumeDocument {
    struct Document {
        let html: String
        let origin: URL
    }

    static func make(lease: YouTubePlaybackLease, bundle: Bundle = .main) -> Document? {
        let host = (bundle.bundleIdentifier ?? "com.skydown.ios").lowercased()
        guard lease.token.range(of: "^[A-Za-z0-9_-]{1,128}$", options: .regularExpression) != nil,
              let origin = URL(string: "https://" + host), origin.host == host,
              origin.user == nil, origin.password == nil, origin.port == nil,
              let htmlURL = resource("html", bundle: bundle), let scriptURL = resource("js", bundle: bundle),
              let template = try? String(contentsOf: htmlURL, encoding: .utf8),
              let script = try? String(contentsOf: scriptURL, encoding: .utf8),
              let data = try? JSONSerialization.data(withJSONObject: ["version": 1, "videoID": lease.videoID,
                "token": lease.token, "startSeconds": lease.startSeconds, "origin": origin.absoluteString]),
              let json = String(data: data, encoding: .utf8) else { return nil }
        let html = template.replacingOccurrences(of: "__SKYDOWN_CONFIG__", with: json.replacingOccurrences(of: "<", with: "\\u003c"))
            .replacingOccurrences(of: "__SKYDOWN_SCRIPT__", with: script)
            .replacingOccurrences(of: "__SKYDOWN_NONCE__", with: lease.token)
        return .init(html: html, origin: origin)
    }

    private static func resource(_ ext: String, bundle: Bundle) -> URL? {
        bundle.url(forResource: "youtube-resume", withExtension: ext, subdirectory: "YouTube")
            ?? bundle.url(forResource: "youtube-resume", withExtension: ext)
    }
}
