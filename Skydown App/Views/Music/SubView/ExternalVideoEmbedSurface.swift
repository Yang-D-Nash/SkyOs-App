import SwiftUI
import WebKit

struct ExternalVideoEmbedSurface: UIViewRepresentable {
    let urlString: String
    var onLoadError: ((String?) -> Void)? = nil

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = .all
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true
        configuration.preferences.javaScriptCanOpenWindowsAutomatically = false
        let view = WKWebView(frame: .zero, configuration: configuration)
        view.navigationDelegate = context.coordinator
        view.isOpaque = false
        view.backgroundColor = .black
        view.scrollView.backgroundColor = .black
        view.scrollView.isScrollEnabled = false
        view.scrollView.contentInsetAdjustmentBehavior = .never
        context.coordinator.attach(to: view)
        return view
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        context.coordinator.onLoadError = onLoadError
        guard let url = URL(string: urlString), ["https", "http"].contains(url.scheme?.lowercased() ?? ""),
              context.coordinator.requestedURL != url else { return }
        context.coordinator.requestedURL = url
        var request = URLRequest(url: url)
        if let host = url.host?.lowercased(),
           host == "youtube.com" || host.hasSuffix(".youtube.com") ||
           host == "youtube-nocookie.com" || host.hasSuffix(".youtube-nocookie.com") {
            // YouTube requires the actual embedding app's identity, not YouTube's own origin.
            let appID = (Bundle.main.bundleIdentifier ?? "com.skydown.ios").lowercased()
            request.setValue("https://\(appID)", forHTTPHeaderField: "Referer")
        }
        webView.load(request)
    }

    static func dismantleUIView(_ webView: WKWebView, coordinator: Coordinator) {
        coordinator.onLoadError = nil
        coordinator.pause()
        webView.stopLoading()
        webView.navigationDelegate = nil
    }

    final class Coordinator: NSObject, WKNavigationDelegate {
        var requestedURL: URL?
        var onLoadError: ((String?) -> Void)?
        private weak var webView: WKWebView?
        private lazy var playbackRegistration = SkydownMediaPlaybackCoordinator.shared.makeRegistration { [weak self] in
            self?.pause()
        }

        func attach(to webView: WKWebView) {
            self.webView = webView
        }

        func pause() {
            webView?.pauseAllMediaPlayback(completionHandler: {})
            playbackRegistration.deactivate()
        }

        func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            let scheme = action.request.url?.scheme?.lowercased() ?? ""
            decisionHandler(["https", "http", "about"].contains(scheme) ? .allow : .cancel)
        }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            onLoadError?(nil)
            // Embedded platforms do not expose their play button to SwiftUI. Treat a
            // newly presented embed as the active media surface and silence previews.
            playbackRegistration.activate()
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) { failed(error) }
        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) { failed(error) }
        func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
            onLoadError?("Der Videoplayer wurde beendet. Bitte neu laden oder direkt in YouTube öffnen.")
        }

        private func failed(_ error: Error) {
            guard (error as NSError).code != NSURLErrorCancelled else { return }
            onLoadError?("Der Videoplayer konnte nicht geladen werden. Verbindung prüfen oder direkt in YouTube öffnen.")
        }
    }
}
