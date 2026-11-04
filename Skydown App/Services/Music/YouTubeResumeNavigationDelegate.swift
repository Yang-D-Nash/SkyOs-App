import Foundation
import WebKit

/// One local HTML navigation attempt. Old navigations never report failure/origin for a new document.
@MainActor
final class YouTubeResumeNavigationDelegate: NSObject, WKNavigationDelegate, WKUIDelegate {
    private weak var webView: WKWebView?
    private var origin: URL?
    private var navigation: WKNavigation?
    private var bootstrapAllowed = true
    private var generation = UUID()
    var permitsExternal: () -> Bool = { false }
    var openExternal: (URL) -> Void = { _ in }
    var failed: () -> Void = {}
    var originUnavailable: () -> Void = {}

    func attach(_ view: WKWebView) {
        webView = view
        view.navigationDelegate = self; view.uiDelegate = self
    }

    func load(_ document: YouTubeResumeDocument.Document) {
        generation = UUID(); origin = document.origin; bootstrapAllowed = true
        navigation = webView?.loadHTMLString(document.html, baseURL: document.origin)
    }

    func detach() {
        generation = UUID(); navigation = nil; origin = nil; webView = nil
    }

    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        guard self.webView === webView, let url = action.request.url else { decisionHandler(.cancel); return }
        if action.targetFrame == nil {
            decisionHandler(externalURL(action) == nil ? .cancel : .allow)
            return // WebKit's user-gesture popup gate dispatches approved new-window actions to WKUIDelegate.
        }
        if action.targetFrame?.isMainFrame == true {
            if action.navigationType == .linkActivated, let external = externalURL(action) {
                decisionHandler(.cancel); openExternal(external); return
            }
            let local = url.scheme == "https" && url.host == origin?.host && (url.port == nil || url.port == 443)
                && url.user == nil && url.password == nil && ["", "/"].contains(url.path) && url.query == nil && url.fragment == nil
            let initial = bootstrapAllowed && action.navigationType == .other && (url.absoluteString == "about:blank" || local)
            if initial { bootstrapAllowed = false }
            decisionHandler(initial ? .allow : .cancel)
        } else if action.targetFrame != nil, url.scheme == "https", url.user == nil, url.password == nil,
                  url.port == nil || url.port == 443, let host = url.host?.lowercased(),
                  host == "youtube.com" || host.hasSuffix(".youtube.com") ||
                  host == "youtube-nocookie.com" || host.hasSuffix(".youtube-nocookie.com") {
            decisionHandler(.allow)
        } else { decisionHandler(.cancel) }
    }

    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                 for action: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        guard self.webView === webView, action.targetFrame == nil,
              !webView.configuration.preferences.javaScriptCanOpenWindowsAutomatically,
              let url = externalURL(action) else { return nil }
        openExternal(url)
        return nil // Never create a privileged web view for a remote destination.
    }

    private func externalURL(_ action: WKNavigationAction) -> URL? {
        guard permitsExternal(), let url = action.request.url else { return nil }
        let source = action.sourceFrame.securityOrigin
        return YouTubeExternalNavigationPolicy.destination(url, sourceScheme: source.protocol,
            sourceHost: source.host, sourcePort: source.port)
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        navigationFailed(webView, navigation: navigation, error: error)
    }
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        navigationFailed(webView, navigation: navigation, error: error)
    }
    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        guard self.webView === webView else { return }; failed()
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        guard self.webView === webView, let navigation, navigation === self.navigation else { return }
        let attempt = generation
        webView.evaluateJavaScript("window.location.origin") { [weak self, weak webView] value, _ in
            guard let self, let webView, self.webView === webView, attempt == self.generation,
                  navigation === self.navigation else { return }
            if value as? String != self.origin?.absoluteString { self.originUnavailable() }
        }
    }

    private func navigationFailed(_ webView: WKWebView, navigation: WKNavigation?, error: Error) {
        guard self.webView === webView, let navigation, navigation === self.navigation,
              (error as NSError).code != NSURLErrorCancelled else { return }
        failed()
    }
}
