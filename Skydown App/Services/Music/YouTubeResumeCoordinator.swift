import Foundation
import WebKit

/// Native IO for one local wrapper document. Remote frames never receive a trusted bridge.
@MainActor
final class YouTubeResumeCoordinator: NSObject, WKScriptMessageHandler, YouTubeResumeControlling {
    private let videoID: String
    private let session: YouTubePlaybackSession
    private let commands: YouTubeResumeCommands
    private let externalLinks: YouTubeExternalLinkOpener
    private weak var webView: WKWebView?
    private var lease: YouTubePlaybackLease?
    private var origin: URL?
    private var visible = false
    private var unsupportedOrigin = false
    private var originVerified = false
    private var observedSequence: Int64 = 0
    private var activity = YouTubePlaybackActivity()
    private let navigation = YouTubeResumeNavigationDelegate()
    private let pauseDeadline = YouTubeResumePauseDeadline()
    private var nativeFailed = false
    private var destroyed = false
    private var closingRequest: String?
    private var closingLease: YouTubePlaybackLease?
    private var loadedAccountRevision: UInt64
    private var closeCompletion: (() -> Void)?
    private var closeTimeout: DispatchWorkItem?
    var onLoadError: ((String?) -> Void)?
    var onLoadingChange: ((Bool) -> Void)?
    private lazy var registration = SkydownMediaPlaybackCoordinator.shared.makeRegistration { [weak self] in
        self?.captureAndPause()
    }

    init(videoID: String, session: YouTubePlaybackSession, commands: YouTubeResumeCommands,
         externalOpener: ((URL) -> Void)? = nil) {
        self.videoID = videoID; self.session = session; self.commands = commands
        loadedAccountRevision = session.accountRevision
        externalLinks = externalOpener.map { YouTubeExternalLinkOpener(openURL: $0) } ?? YouTubeExternalLinkOpener()
    }

    func attach(_ webView: WKWebView) {
        self.webView = webView
        navigation.attach(webView)
        navigation.permitsExternal = { [weak self] in
            guard let self else { return false }
            return !self.destroyed && self.visible && self.closingRequest == nil
        }
        navigation.openExternal = { [weak self] in self?.openExternal($0) }
        navigation.failed = { [weak self] in self?.failed() }
        navigation.originUnavailable = { [weak self] in self?.originUnavailable() }
        commands.attach(self)
    }

    func setVisible(_ next: Bool) {
        let becameVisible = next && !visible
        let changed = next != visible
        visible = next
        guard !destroyed else { return }
        if changed {
            webView?.evaluateJavaScript("window.SkydownYouTube && window.SkydownYouTube.setVisible(\(next ? "true" : "false"))", completionHandler: nil)
        }
        if !next { if changed { captureAndPause() }; return }
        if lease == nil || (becameVisible && lease.map({ !session.isCurrent($0) }) == true) { load() }
    }

    private func load() {
        guard visible, !destroyed, closingRequest == nil, webView != nil else { return }
        if let lease { session.close(lease) }
        pauseDeadline.cancel()
        unsupportedOrigin = false; originVerified = false; nativeFailed = false; observedSequence = 0; activity = .init()
        loadedAccountRevision = session.accountRevision
        lease = session.begin(videoID: videoID, token: UUID().uuidString)
        guard let lease, let document = YouTubeResumeDocument.make(lease: lease) else { failed(); return }
        origin = document.origin
        report(loading: true, error: nil)
        navigation.load(document)
    }

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard !destroyed, message.name == "skydownYouTube", message.webView === webView,
              message.frameInfo.isMainFrame, let origin else { return }
        let sender = message.frameInfo.securityOrigin
        guard sender.protocol == "https", sender.host.lowercased() == origin.host,
              sender.port == 0 || sender.port == 443 else { originUnavailable(); return }
        guard !unsupportedOrigin, let lease,
              let envelope = YouTubeResumeMessage.decode(message.body, videoID: videoID, token: lease.token) else { return }
        let firstHandshake = !originVerified
        originVerified = true
        if firstHandshake && !visible {
            webView?.evaluateJavaScript("window.SkydownYouTube && window.SkydownYouTube.setVisible(false)", completionHandler: nil)
        }
        receive(envelope, lease: lease)
        if firstHandshake, let pending = activity.pendingRequestID {
            capture(requestID: pending, completion: {}) // A pause requested before JS existed still needs its correlated acknowledgement.
        }
    }

    private func receive(_ envelope: YouTubeResumeMessage, lease: YouTubePlaybackLease) {
        guard !nativeFailed else { return }
        guard session.isCurrent(lease) else { failed(); return }
        if activity.acknowledge(requestID: envelope.requestID, state: envelope.sample.state) {
            pauseDeadline.acknowledge(requestID: envelope.requestID)
        }
        guard envelope.sample.sequence > observedSequence else { return }
        observedSequence = envelope.sample.sequence
        if envelope.sample.state == .playing && (!visible || closingRequest != nil || !activity.accepts(state: .playing)) {
            if activity.pendingRequestID == nil { captureAndPause() }
            return
        }
        guard !envelope.tracked || session.receive(envelope.sample, lease: lease) else { return }
        switch activity.observeAccepted(state: envelope.sample.state) {
        case .activate: registration.activate()
        case .deactivate: registration.deactivate()
        case .none: break
        }
        switch envelope.sample.state {
        case .ready: report(loading: false, error: nil)
        case .error: failed()
        default: break
        }
    }

    func captureAndPause() {
        guard !destroyed else { return }
        capture(requestID: UUID().uuidString, completion: {})
    }

    func finish(_ completion: @escaping () -> Void) {
        guard !destroyed, closingRequest == nil else { return }
        let requestID = UUID().uuidString
        closingRequest = requestID; closingLease = lease; closeCompletion = completion
        let timeout = DispatchWorkItem { [weak self] in self?.completeClose(requestID) }
        closeTimeout = timeout
        DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(300), execute: timeout)
        capture(requestID: requestID) { [weak self] in self?.completeClose(requestID) }
    }

    private func capture(requestID: String, completion: @escaping () -> Void) {
        activity.beginPause(requestID: requestID)
        registration.deactivate()
        webView?.pauseAllMediaPlayback(completionHandler: {})
        guard let webView, let lease, session.isCurrent(lease) else { completion(); return }
        if originVerified {
            let account = loadedAccountRevision
            pauseDeadline.start(requestID: requestID) { [weak self] in
                guard let self, !self.destroyed, self.lease == lease, self.loadedAccountRevision == account,
                      self.session.accountRevision == account, self.session.isCurrent(lease),
                      self.activity.pendingRequestID == requestID else { return }
                self.failed()
            }
        }
        let script = "window.SkydownYouTube && window.SkydownYouTube.captureAndPause('\(requestID)')"
        webView.evaluateJavaScript(script) { [weak self, weak webView] result, _ in
            guard let self, !self.destroyed, let webView, self.webView === webView,
                  self.lease?.token == lease.token else { return }
            if self.originVerified, !self.unsupportedOrigin, let result,
               let envelope = YouTubeResumeMessage.decode(result, videoID: self.videoID, token: lease.token),
               envelope.requestID == requestID { self.receive(envelope, lease: lease) }
            completion()
        }
    }

    private func completeClose(_ requestID: String) {
        guard closingRequest == requestID else { return }
        closeTimeout?.cancel(); closeTimeout = nil
        if let closingLease { session.close(closingLease) }
        closingLease = nil
        let completion = closeCompletion; closeCompletion = nil
        completion?()
    }

    func dismantle(_ webView: WKWebView) {
        captureAndPause() // Async teardown may retain only the most recent playing sample.
        if let lease { session.close(lease) }
        destroyed = true
        pauseDeadline.cancel()
        navigation.detach()
        externalLinks.cancel()
        closeTimeout?.cancel(); closeTimeout = nil; closeCompletion = nil; closingLease = nil
        commands.detach(self)
        registration.deactivate()
        webView.evaluateJavaScript("window.SkydownYouTube && window.SkydownYouTube.dispose()", completionHandler: nil)
        webView.configuration.userContentController.removeScriptMessageHandler(forName: "skydownYouTube")
        webView.pauseAllMediaPlayback(completionHandler: {})
        webView.stopLoading(); webView.navigationDelegate = nil; webView.uiDelegate = nil
        self.webView = nil
    }

    private func openExternal(_ url: URL) {
        guard let lease else { return }
        let account = loadedAccountRevision
        externalLinks.open(url, isCurrent: { [weak self] in
            guard let self else { return false }
            return !self.destroyed && self.visible && self.closingRequest == nil &&
                self.loadedAccountRevision == account && self.session.accountRevision == account &&
                self.lease?.token == lease.token && (self.session.isCurrent(lease) || self.unsupportedOrigin)
        }, capture: { [weak self] completion in
            self?.capture(requestID: UUID().uuidString, completion: completion)
        })
    }

    private func originUnavailable() {
        guard !destroyed else { return }
        unsupportedOrigin = true
        pauseDeadline.cancel()
        if let lease { session.close(lease) }
        registration.deactivate()
        report(loading: false, error: AppLocalized.text("youtube.resume.unavailable",
            fallback: "Sichere Wiederaufnahme ist hier nicht verfügbar. Das Video kann weiter angesehen werden; die Position wird nicht gespeichert."))
    }

    private func failed() {
        nativeFailed = true
        pauseDeadline.cancel()
        registration.deactivate()
        webView?.pauseAllMediaPlayback(completionHandler: {})
        report(loading: false, error: AppLocalized.text("videohub.youtube.load_failed",
            fallback: "Der Player ist nicht bereit. Bitte neu laden oder YouTube öffnen; die letzte bekannte Position bleibt erhalten."))
    }

    private func report(loading: Bool, error: String?) {
        let expectedLease = lease
        let expectedAccount = loadedAccountRevision
        DispatchQueue.main.async { [weak self] in
            guard let self, !self.destroyed, self.lease == expectedLease,
                  self.loadedAccountRevision == expectedAccount,
                  self.session.accountRevision == expectedAccount else { return }
            self.onLoadingChange?(loading); self.onLoadError?(error)
        }
    }
}

/// WKUserContentController retains its handler, so the handler must not retain the coordinator.
final class YouTubeResumeWeakHandler: NSObject, WKScriptMessageHandler {
    weak var target: (any WKScriptMessageHandler)?
    init(_ target: any WKScriptMessageHandler) { self.target = target }
    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        target?.userContentController(userContentController, didReceive: message)
    }
}
