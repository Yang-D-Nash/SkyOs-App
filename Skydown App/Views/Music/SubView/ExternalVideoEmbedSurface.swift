import SwiftUI
import WebKit

struct ExternalVideoEmbedSurface: View {
    let urlString: String
    var onLoadError: ((String?) -> Void)? = nil
    var onLoadingChange: ((Bool) -> Void)? = nil
    var mediaIsVisible = true
    @EnvironmentObject private var services: AppServices

    var body: some View {
        if let videoID = skydownYouTubeVideoID(from: urlString) {
            YouTubeResumePlayer(videoID: videoID, session: services.youTubePlaybackSession,
                onLoadError: onLoadError, onLoadingChange: onLoadingChange, mediaIsVisible: mediaIsVisible)
        } else {
            GenericExternalVideoEmbedSurface(urlString: urlString, onLoadError: onLoadError,
                onLoadingChange: onLoadingChange, mediaIsVisible: mediaIsVisible)
        }
    }
}

private struct GenericExternalVideoEmbedSurface: UIViewRepresentable {
    let urlString: String
    var onLoadError: ((String?) -> Void)? = nil
    var onLoadingChange: ((Bool) -> Void)? = nil
    var mediaIsVisible = true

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
        context.coordinator.onLoadingChange = onLoadingChange
        context.coordinator.setMediaVisible(mediaIsVisible)
        guard mediaIsVisible else { return }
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
        coordinator.onLoadingChange = nil
        coordinator.pause()
        webView.stopLoading()
        webView.navigationDelegate = nil
    }

    final class Coordinator: NSObject, WKNavigationDelegate {
        var requestedURL: URL?
        var onLoadError: ((String?) -> Void)?
        var onLoadingChange: ((Bool) -> Void)?
        private weak var webView: WKWebView?
        private var mediaIsVisible = true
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

        func setMediaVisible(_ visible: Bool) {
            let changed = mediaIsVisible != visible
            mediaIsVisible = visible
            if !visible { pause() }
            else if changed, let webView { onLoadingChange?(webView.isLoading) }
        }

        func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            let scheme = action.request.url?.scheme?.lowercased() ?? ""
            decisionHandler(["https", "http", "about"].contains(scheme) ? .allow : .cancel)
        }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            guard mediaIsVisible else { pause(); return }
            onLoadError?(nil)
            onLoadingChange?(true)
            // Embedded platforms do not expose their play button to SwiftUI. Treat a
            // newly presented embed as the active media surface and silence previews.
            playbackRegistration.activate()
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            guard mediaIsVisible else { pause(); return }
            onLoadingChange?(false)
        }

        func webView(_ webView: WKWebView, decidePolicyFor response: WKNavigationResponse,
                     decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void) {
            if response.isForMainFrame, let http = response.response as? HTTPURLResponse, http.statusCode >= 400 {
                guard mediaIsVisible else { pause(); decisionHandler(.allow); return }
                onLoadingChange?(false)
                onLoadError?(AppLocalized.text("videohub.youtube.load_failed", fallback: "The player could not load. Check your connection, reload or open YouTube."))
                pause()
                decisionHandler(.cancel)
            } else {
                decisionHandler(.allow)
            }
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) { failed(error) }
        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) { failed(error) }
        func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
            guard mediaIsVisible else { pause(); return }
            onLoadingChange?(false)
            pause()
            onLoadError?(AppLocalized.text("videohub.youtube.process_ended", fallback: "The player stopped. Reload it or open YouTube."))
        }

        private func failed(_ error: Error) {
            guard mediaIsVisible else { pause(); return }
            guard (error as NSError).code != NSURLErrorCancelled else { return }
            onLoadingChange?(false)
            pause()
            onLoadError?(AppLocalized.text("videohub.youtube.load_failed", fallback: "The player could not load. Check your connection, reload or open YouTube."))
        }
    }
}
