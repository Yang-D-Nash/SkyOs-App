import Foundation

@main
struct YouTubeNativeNavigationMemoryChecks {
    @MainActor private static var assertions = 0
    @MainActor private static func check(_ condition: @autoclosure () -> Bool, _ message: String) {
        precondition(condition(), message); assertions += 1
    }
    @MainActor private static func flushReports() async {
        await withCheckedContinuation { continuation in
            DispatchQueue.main.async { continuation.resume() }
        }
    }
    @MainActor private static func envelope(token: String, sequence: Int, state: String, seconds: Double? = nil) -> String {
        let values: [String: Any] = ["version": 1, "videoID": "AAAAAAAAAAA", "token": token,
            "sequence": sequence, "state": state, "seconds": seconds.map { $0 as Any } ?? NSNull(),
            "duration": 120, "tracked": true, "requestID": NSNull()]
        return String(data: try! JSONSerialization.data(withJSONObject: values), encoding: .utf8)!
    }
    @MainActor static func main() async {
        let origin = URL(string: "https://com.skydown.memory")!
        let document = YouTubeResumeDocument.Document(html: "memory-only", origin: origin)
        let error = NSError(domain: NSURLErrorDomain, code: NSURLErrorCannotConnectToHost)
        do {
            let delegate = YouTubeResumeNavigationDelegate(), view = WKWebView(), other = WKWebView()
            var failures = 0, unavailable = 0
            delegate.failed = { failures += 1 }; delegate.originUnavailable = { unavailable += 1 }
            delegate.attach(view); delegate.load(document)
            let first = view.navigations[0]
            delegate.webView(view, didFail: nil, withError: error)
            delegate.webView(other, didFail: first, withError: error)
            delegate.webView(view, didFail: first, withError: NSError(domain: NSURLErrorDomain, code: NSURLErrorCancelled))
            check(failures == 0, "Nil, wrong-view and cancelled navigations are not current-load failures")
            delegate.webView(view, didFail: first, withError: error)
            check(failures == 1, "An actual current navigation failure reaches the feature once")
            delegate.webView(view, didFinish: first)
            check(view.evaluations.count == 1, "Current finish evaluates the real origin port")
            delegate.load(document); let second = view.navigations[1]
            delegate.webView(view, didFail: first, withError: error)
            delegate.webView(view, didFailProvisionalNavigation: first, withError: error)
            view.completeEvaluation(0, value: "https://untrusted.invalid")
            check(failures == 1 && unavailable == 0, "Old failures and a delayed origin reply cannot poison the reloaded document")
            delegate.webView(view, didFinish: first)
            check(view.evaluations.count == 1, "Old navigation finish cannot create another origin evaluation")
            delegate.webView(view, didFinish: second)
            view.completeEvaluation(1, value: origin.absoluteString)
            check(unavailable == 0, "Matching actual current origin is not an unsupported state")
            delegate.webView(view, didFinish: second)
            view.completeEvaluation(2, value: "null")
            check(unavailable == 1, "Opaque current origin is reported rather than trusted")
            delegate.webView(view, didFailProvisionalNavigation: second, withError: error)
            check(failures == 2, "Current provisional failure remains observable after a reload")
            delegate.webView(view, didFinish: second)
            delegate.detach()
            view.completeEvaluation(3, value: "https://untrusted.invalid")
            delegate.webView(view, didFail: second, withError: error)
            delegate.webViewWebContentProcessDidTerminate(view)
            check(failures == 2 && unavailable == 1, "Detached navigation, process and evaluation callbacks are inert")
            delegate.attach(other); delegate.load(document)
            delegate.webViewWebContentProcessDidTerminate(view)
            check(failures == 2, "An old view cannot report process termination after a new attachment")
            delegate.webViewWebContentProcessDidTerminate(other)
            check(failures == 3, "Current-view process loss is still reported")
            delegate.detach()
        }
        do {
            let session = YouTubePlaybackSession(); session.bindAccount(uid: "A", epoch: UUID())
            let commands = YouTubeResumeCommands(), view = WKWebView()
            let coordinator = YouTubeResumeCoordinator(videoID: "AAAAAAAAAAA", session: session, commands: commands)
            var loading: [Bool] = [], errors: [String?] = []
            coordinator.onLoadingChange = { loading.append($0) }; coordinator.onLoadError = { errors.append($0) }
            coordinator.attach(view); coordinator.setVisible(true)
            let delegate = view.navigationDelegate as! YouTubeResumeNavigationDelegate
            delegate.webView(view, didFinish: view.navigations[0])
            view.completeEvaluation(0, value: "null") // Retires lease A1 and queues its unsupported report.
            coordinator.setVisible(false); coordinator.setVisible(true) // Same account, fresh document/lease A2.
            check(view.documents.count == 2 && view.documents[0] != view.documents[1], "Re-entry replaces the failed lease with a fresh attempt token")
            await flushReports()
            check(loading == [true] && errors.count == 1 && errors[0] == nil,
                  "Queued loading/error reports from an old attempt cannot replace the fresh document's state")
            let reports = loading.count
            delegate.webView(view, didFail: view.navigations[0], withError: error)
            await flushReports()
            check(loading.count == reports, "Old navigation failure stays inert through the actual coordinator wiring")
            coordinator.dismantle(view)
            check(view.navigationDelegate == nil && view.uiDelegate == nil && view.stopCount == 1,
                  "Dismantle detaches both delegates and stops the memory view")
            await flushReports()
        }
        do {
            let session = YouTubePlaybackSession(); session.bindAccount(uid: "A", epoch: UUID())
            let coordinator = YouTubeResumeCoordinator(videoID: "AAAAAAAAAAA", session: session, commands: .init())
            let view = WKWebView(); var reports = 0
            coordinator.onLoadingChange = { _ in reports += 1 }
            coordinator.attach(view); coordinator.setVisible(true)
            let delegate = view.navigationDelegate as! YouTubeResumeNavigationDelegate
            delegate.webView(view, didFail: view.navigations[0], withError: error)
            session.bindAccount(uid: "B", epoch: UUID())
            await flushReports()
            check(reports == 0, "Queued old-account loading and failure reports cannot reach a different account")
            coordinator.dismantle(view)
        }
        do {
            let session = YouTubePlaybackSession(); session.bindAccount(uid: "A", epoch: UUID())
            let coordinator = YouTubeResumeCoordinator(videoID: "AAAAAAAAAAA", session: session, commands: .init())
            let view = WKWebView(); var reports = 0
            coordinator.onLoadingChange = { _ in reports += 1 }
            coordinator.attach(view); coordinator.setVisible(true)
            let delegate = view.navigationDelegate as! YouTubeResumeNavigationDelegate
            delegate.webView(view, didFail: view.navigations[0], withError: error)
            coordinator.dismantle(view)
            await flushReports()
            check(reports == 0, "Destroyed coordinators cannot publish already queued reports")
        }
        do {
            let session = YouTubePlaybackSession(); session.bindAccount(uid: "A", epoch: UUID())
            let coordinator = YouTubeResumeCoordinator(videoID: "AAAAAAAAAAA", session: session, commands: .init())
            let view = WKWebView(); var loading: [Bool] = [], errors: [String?] = []
            coordinator.onLoadingChange = { loading.append($0) }; coordinator.onLoadError = { errors.append($0) }
            coordinator.attach(view); coordinator.setVisible(true)
            await flushReports()
            check(loading == [true] && errors.count == 1 && errors[0] == nil, "Fresh current load still reports its loading state")
            let delegate = view.navigationDelegate as! YouTubeResumeNavigationDelegate
            delegate.webView(view, didFail: view.navigations[0], withError: error)
            await flushReports()
            check(loading == [true, false] && errors.count == 2 && errors[1] != nil, "A current failure still gives a visible recovery state")
            coordinator.dismantle(view)
        }
        do {
            let wrongAck = YouTubeResumePauseDeadline(), replaced = YouTubeResumePauseDeadline()
            let acknowledged = YouTubeResumePauseDeadline(), cancelled = YouTubeResumePauseDeadline()
            var released: YouTubeResumePauseDeadline? = .init()
            var wrongCount = 0, oldCount = 0, newCount = 0, acknowledgedCount = 0, cancelledCount = 0, releasedCount = 0
            wrongAck.start(requestID: "current") { wrongCount += 1 }
            wrongAck.acknowledge(requestID: "foreign")
            replaced.start(requestID: "old") { oldCount += 1 }
            replaced.start(requestID: "new") { newCount += 1 }
            replaced.acknowledge(requestID: "old")
            acknowledged.start(requestID: "confirmed") { acknowledgedCount += 1 }
            acknowledged.acknowledge(requestID: "confirmed")
            cancelled.start(requestID: "detached") { cancelledCount += 1 }; cancelled.cancel()
            released?.start(requestID: "released") { releasedCount += 1 }; released = nil
            try? await Task.sleep(nanoseconds: 350_000_000)
            await flushReports()
            check(wrongCount == 1, "A wrong acknowledgement cannot cancel the current real 300ms pause deadline")
            check(oldCount == 0 && newCount == 1, "Replacement cancels the old timer; an old acknowledgement cannot cancel the new deadline")
            check(acknowledgedCount == 0, "A correctly correlated acknowledgement cancels its real timer")
            check(cancelledCount == 0 && releasedCount == 0, "Detach cancellation and released deadline owners never invoke expiry")
            try? await Task.sleep(nanoseconds: 50_000_000)
            check(wrongCount == 1 && newCount == 1, "An expired pause deadline only fires once")
        }
        do {
            let checkpoint = YouTubePlaybackCheckpoint(), session = YouTubePlaybackSession(checkpoint: checkpoint)
            session.bindAccount(uid: "A", epoch: UUID())
            let commands = YouTubeResumeCommands(), view = WKWebView()
            let coordinator = YouTubeResumeCoordinator(videoID: "AAAAAAAAAAA", session: session, commands: commands)
            var errors: [String?] = []
            coordinator.onLoadError = { errors.append($0) }
            coordinator.attach(view); coordinator.setVisible(true)
            let token = view.documents[0], controller = view.configuration.userContentController
            coordinator.userContentController(controller, didReceive: .init(name: "skydownYouTube", webView: view,
                body: envelope(token: token, sequence: 1, state: "ready")))
            coordinator.userContentController(controller, didReceive: .init(name: "skydownYouTube", webView: view,
                body: envelope(token: token, sequence: 2, state: "playing", seconds: 35)))
            await flushReports()
            check(checkpoint.savedPosition(videoID: "AAAAAAAAAAA") == 35, "The real coordinator records the trusted actual Playing position")
            commands.captureAndPause() // Fake evaluateJavaScript remains pending: no invented pause acknowledgement.
            let pauses = view.pauseCount
            try? await Task.sleep(nanoseconds: 350_000_000)
            await flushReports()
            check(errors.last.flatMap { $0 } != nil && view.pauseCount > pauses,
                  "Missing native capture acknowledgement reaches the bounded visible failure and pauses native media again")
            check(checkpoint.savedPosition(videoID: "AAAAAAAAAAA") == 35,
                  "Pause timeout preserves the last confirmed position instead of writing zero")
            let reports = errors.count
            coordinator.userContentController(controller, didReceive: .init(name: "skydownYouTube", webView: view,
                body: envelope(token: token, sequence: 3, state: "ready")))
            coordinator.userContentController(controller, didReceive: .init(name: "skydownYouTube", webView: view,
                body: envelope(token: token, sequence: 4, state: "playing", seconds: 99)))
            await flushReports()
            check(errors.count == reports && checkpoint.savedPosition(videoID: "AAAAAAAAAAA") == 35,
                  "Late Ready/Playing cannot clear a native timeout failure or overwrite its saved position")
            check(view.evaluations.allSatisfy { !$0.script.contains("playVideo(") },
                  "Native capture/timeout dispatches no synthetic YouTube Play command")
            coordinator.dismantle(view)
        }
        do {
            let session = YouTubePlaybackSession(); session.bindAccount(uid: "A", epoch: UUID())
            let commands = YouTubeResumeCommands(), view = WKWebView()
            let coordinator = YouTubeResumeCoordinator(videoID: "AAAAAAAAAAA", session: session, commands: commands)
            var errors: [String?] = []
            coordinator.onLoadError = { errors.append($0) }
            coordinator.attach(view); coordinator.setVisible(true)
            coordinator.userContentController(view.configuration.userContentController, didReceive:
                .init(name: "skydownYouTube", webView: view,
                      body: envelope(token: view.documents[0], sequence: 1, state: "ready")))
            await flushReports()
            commands.captureAndPause(); coordinator.dismantle(view)
            let reports = errors.count, pauses = view.pauseCount
            try? await Task.sleep(nanoseconds: 350_000_000)
            await flushReports()
            check(errors.count == reports && view.pauseCount == pauses,
                  "Actual coordinator teardown cancels pending pause failure and all later native media mutation")
        }
        print("YouTube native navigation/report memory checks: \(assertions) assertions passed against unmodified production delegate/coordinator/session. Module-local WK shadows and resource/opener/localization ports only; no SDK WebView/process, provider, network or live changes.")
    }
}
