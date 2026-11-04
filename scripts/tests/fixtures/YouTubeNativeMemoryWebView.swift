import Foundation

// Current-module shadows: production files still import WebKit, but every WK construction
// below resolves to memory. No WKWebView/process, provider document or network is created.
@MainActor protocol WKNavigationDelegate: AnyObject {}
@MainActor protocol WKUIDelegate: AnyObject {}
@MainActor protocol WKScriptMessageHandler: AnyObject {
    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage)
}
final class WKNavigation {}
final class WKWindowFeatures {}
enum WKNavigationActionPolicy { case allow, cancel }
enum WKNavigationType { case other, linkActivated }
struct WKSecurityOrigin {
    let `protocol`: String
    let host: String
    let port: Int
}
final class WKFrameInfo {
    let isMainFrame: Bool
    let securityOrigin: WKSecurityOrigin
    init(main: Bool = true, host: String = "com.skydown.memory") {
        isMainFrame = main
        securityOrigin = .init(protocol: "https", host: host, port: 443)
    }
}
final class WKNavigationAction {
    let request: URLRequest
    let targetFrame: WKFrameInfo?
    let sourceFrame: WKFrameInfo
    let navigationType: WKNavigationType
    init(url: String, target: WKFrameInfo? = .init(), source: WKFrameInfo = .init(), type: WKNavigationType = .other) {
        request = URLRequest(url: URL(string: url)!)
        targetFrame = target; sourceFrame = source; navigationType = type
    }
}
@MainActor final class WKUserContentController {
    private(set) var removedHandlers: [String] = []
    func removeScriptMessageHandler(forName name: String) { removedHandlers.append(name) }
}
@MainActor final class WKWebViewConfiguration {
    final class Preferences { var javaScriptCanOpenWindowsAutomatically = false }
    let preferences = Preferences()
    let userContentController = WKUserContentController()
}
@MainActor final class WKWebView {
    struct Evaluation { let script: String; let completion: (Any?, Error?) -> Void }
    weak var navigationDelegate: (any WKNavigationDelegate)?
    weak var uiDelegate: (any WKUIDelegate)?
    let configuration = WKWebViewConfiguration()
    private(set) var navigations: [WKNavigation] = []
    private(set) var evaluations: [Evaluation] = []
    private(set) var documents: [String] = []
    private(set) var pauseCount = 0
    private(set) var stopCount = 0
    func loadHTMLString(_ html: String, baseURL: URL?) -> WKNavigation? {
        let next = WKNavigation(); navigations.append(next); documents.append(html); return next
    }
    func evaluateJavaScript(_ script: String, completionHandler: ((Any?, Error?) -> Void)?) {
        if let completionHandler { evaluations.append(.init(script: script, completion: completionHandler)) }
    }
    func completeEvaluation(_ index: Int, value: Any?, error: Error? = nil) {
        precondition(evaluations.indices.contains(index), "Only an actual evaluation may finish")
        evaluations[index].completion(value, error)
    }
    func pauseAllMediaPlayback(completionHandler: () -> Void) { pauseCount += 1; completionHandler() }
    func stopLoading() { stopCount += 1 }
}
@MainActor final class WKScriptMessage {
    let name: String
    let webView: WKWebView?
    let frameInfo: WKFrameInfo
    let body: Any
    init(name: String, webView: WKWebView?, frame: WKFrameInfo = .init(), body: Any) {
        self.name = name; self.webView = webView; frameInfo = frame; self.body = body
    }
}

// Resource formatting and browser opening have separate tests. These narrow ports expose
// only an inert document/account token and a no-op opener to the real native coordinator.
enum YouTubeResumeDocument {
    struct Document { let html: String; let origin: URL }
    static func make(lease: YouTubePlaybackLease) -> Document? {
        .init(html: lease.token, origin: URL(string: "https://com.skydown.memory")!)
    }
}
@MainActor final class YouTubeExternalLinkOpener {
    init(openURL: ((URL) -> Void)? = nil) {}
    func open(_ url: URL, isCurrent: () -> Bool, capture: (@escaping () -> Void) -> Void) {}
    func cancel() {}
}
enum AppLocalized {
    static func text(_ key: String, fallback: String) -> String { fallback }
}
