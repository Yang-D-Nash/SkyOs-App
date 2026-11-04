import Foundation

// Resource URL port only: production Document.make is compiled unchanged. This is not app-bundle packaging acceptance.
final class Bundle {
    let bundleIdentifier: String?
    private let resourceRoot: URL?
    static let main = Bundle(identifier: "com.skydown.fixture", resourceRoot: nil)
    init(identifier: String?, resourceRoot: URL?) {
        bundleIdentifier = identifier; self.resourceRoot = resourceRoot
    }
    func url(forResource name: String, withExtension ext: String, subdirectory: String? = nil) -> URL? {
        guard var value = resourceRoot else { return nil }
        if let subdirectory { value.appendPathComponent(subdirectory, isDirectory: true) }
        value.appendPathComponent(name + "." + ext)
        return FileManager.default.fileExists(atPath: value.path) ? value : nil
    }
}

@main struct YouTubeDocumentNavigationChecks {
    private static var assertions = 0
    private static func expect(_ value: @autoclosure () -> Bool, _ message: String) {
        precondition(value(), message); assertions += 1
    }
    private static func navigationChecks() {
        let goodWatch = URL(string: "https://www.youtube.com/watch?v=AAAAAAAAAAA")!
        let goodAd = URL(string: "https://merchant.example/product?source=youtube")!
        func destination(_ url: URL, scheme: String = "https", host: String = "www.youtube.com", port: Int = 0) -> URL? {
            YouTubeExternalNavigationPolicy.destination(url, sourceScheme: scheme, sourceHost: host, sourcePort: port)
        }
        expect(destination(goodWatch) == goodWatch, "A valid actual provider frame can open a normal watch destination")
        expect(destination(goodAd, host: "www.youtube-nocookie.com", port: 443) == goodAd,
            "A real provider-frame action may open a safe HTTPS advertisement destination outside YouTube")
        expect(destination(goodWatch, host: "M.YOUTUBE.COM") == goodWatch, "Source host comparison is case-normalized")
        for host in ["youtube.com.evil.example", "evilyoutube.com", "youtube-nocookie.com.evil.example", "", "com.skydown.fixture"] {
            expect(destination(goodWatch, host: host) == nil, "A spoofed or local wrapper source is not a provider gesture: \(host)")
        }
        for scheme in ["http", "file", "javascript", ""] {
            expect(destination(goodWatch, scheme: scheme) == nil, "A non-HTTPS source cannot grant external navigation")
        }
        expect(destination(goodWatch, port: 8443) == nil, "A nonstandard source port cannot grant external navigation")
        for text in ["http://www.youtube.com/watch?v=AAAAAAAAAAA", "javascript:alert(1)", "data:text/html,test",
            "file:///tmp/test", "intent://youtube", "https://name:password@www.youtube.com/watch?v=AAAAAAAAAAA",
            "https://name@merchant.example/", "https://merchant.example:8443/", "//www.youtube.com/watch?v=AAAAAAAAAAA", "https:"] {
            expect(destination(URL(string: text)!) == nil, "Unsafe destination must not leave the local wrapper: \(text)")
        }
        print("PASS actual YouTubeExternalNavigationPolicy: provider source, spoof/scheme/port/credentials and safe external HTTPS destination")
    }
    private static func config(in html: String) throws -> (raw: String, value: [String: Any]) {
        let opening = "<script id=\"skydown-youtube-config\" type=\"application/json\">"
        guard let start = html.range(of: opening)?.upperBound,
              let end = html.range(of: "</script>", range: start..<html.endIndex)?.lowerBound else {
            preconditionFailure("Actual document template must contain exactly the configured JSON script slot")
        }
        let raw = String(html[start..<end])
        let value = try JSONSerialization.jsonObject(with: Data(raw.utf8)) as! [String: Any]
        return (raw, value)
    }
    private static func documentChecks(root: URL) throws {
        let nativeResources = root.appendingPathComponent("Skydown App/Resources", isDirectory: true)
        let bundle = Bundle(identifier: "Com.Skydown.Fixture", resourceRoot: nativeResources)
        let nonce = "BB015139-8E4D-4C79-905A-BB9BD0181AD4"
        let lease = YouTubePlaybackLease(videoID: "AAAAAAAAAAA", token: nonce, epoch: 1, startSeconds: 7)
        let document = YouTubeResumeDocument.make(lease: lease, bundle: bundle)!
        let parsed = try config(in: document.html)
        expect(document.origin.absoluteString == "https://com.skydown.fixture", "Document origin uses the actual lowercased app identity")
        expect(parsed.value["videoID"] as? String == lease.videoID && parsed.value["token"] as? String == nonce,
            "Actual formatter preserves canonical content identity and native load token")
        expect((parsed.value["startSeconds"] as? NSNumber)?.doubleValue == 7 && (parsed.value["version"] as? NSNumber)?.intValue == 1,
            "The saved seven-second cue and protocol version survive JSON formatting")
        expect(parsed.value["origin"] as? String == document.origin.absoluteString, "JS and native origin contracts match")
        expect(!document.html.contains("__SKYDOWN_") && document.html.contains("nonce=\"\(nonce)\"") &&
            document.html.contains("'nonce-\(nonce)'"), "All actual template slots resolve with the same safe nonce")
        for token in ["x\" onload=\"alert(1)", "x'</script><script>bad()", "", "nonce Ä", String(repeating: "x", count: 129)] {
            let invalid = YouTubePlaybackLease(videoID: lease.videoID, token: token, epoch: 1, startSeconds: 7)
            expect(YouTubeResumeDocument.make(lease: invalid, bundle: bundle) == nil, "Unsafe nonce cannot enter HTML attributes or CSP")
        }
        let maliciousID = "</script><script id=\"injected\">bad()"
        let untrusted = YouTubePlaybackLease(videoID: maliciousID, token: nonce, epoch: 1, startSeconds: 7)
        let escaped = try config(in: YouTubeResumeDocument.make(lease: untrusted, bundle: bundle)!.html)
        expect(escaped.value["videoID"] as? String == maliciousID && escaped.raw.contains("\\u003c") && !escaped.raw.contains("</script>"),
            "Even a forged public DTO string stays escaped JSON, not executable markup; the JS validates canonical ID separately")
        let flat = Bundle(identifier: nil, resourceRoot: root.appendingPathComponent("shared/media", isDirectory: true))
        expect(YouTubeResumeDocument.make(lease: lease, bundle: flat)?.origin.absoluteString == "https://com.skydown.ios",
            "The existing flat-resource fallback works without inventing a native bundle identifier")
        expect(YouTubeResumeDocument.make(lease: lease, bundle: Bundle(identifier: "com.skydown.fixture", resourceRoot: nil)) == nil,
            "Missing resources fail explicitly instead of producing an empty document")
        for identifier in ["name@evil.example", "com.skydown.fixture:8443", "com.skydown.fixture/path", "bad host"] {
            expect(YouTubeResumeDocument.make(lease: lease, bundle: Bundle(identifier: identifier, resourceRoot: nativeResources)) == nil,
                "Invalid origin-forming app identity is rejected")
        }
        for ext in ["js", "html"] {
            let canonical = try Data(contentsOf: root.appendingPathComponent("shared/media/youtube-resume.\(ext)"))
            for path in ["Skydown App/Resources/YouTube/youtube-resume.\(ext)", "androidApp/src/main/assets/youtube/youtube-resume.\(ext)"] {
                let mirrored = try Data(contentsOf: root.appendingPathComponent(path))
                expect(mirrored == canonical, "Native bundled \(ext) source must match the reviewed canonical asset byte-for-byte")
            }
        }
        print("PASS actual YouTubeResumeDocument: real asset reads, cue/config/CSP nonce, injection escaping, missing-resource recovery and mirrored bytes")
    }
    static func main() throws {
        guard CommandLine.arguments.count == 2 else { preconditionFailure("Provide repository root") }
        navigationChecks()
        try documentChecks(root: URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true))
        print("YouTube navigation/document memory checks: \(assertions) assertions passed. Actual Foundation policy/formatter with a resource-URL Bundle port; trusted local asset reads only. No UIKit, WK/WebView, browser launch, API, video, network, installation or live change; native bundle packaging remains separate.")
    }
}
