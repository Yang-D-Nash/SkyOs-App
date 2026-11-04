import Foundation

/// Bounded acknowledgement for one native pause; late/duplicate acknowledgements cannot cancel a newer pause.
@MainActor
final class YouTubeResumePauseDeadline {
    private var requestID: String?
    private var timeout: DispatchWorkItem?

    func start(requestID: String, expired: @escaping () -> Void) {
        cancel()
        self.requestID = requestID
        let timeout = DispatchWorkItem { [weak self] in
            guard let self, self.requestID == requestID else { return }
            self.requestID = nil; self.timeout = nil
            expired()
        }
        self.timeout = timeout
        DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(300), execute: timeout)
    }

    func acknowledge(requestID: String?) {
        guard let requestID, self.requestID == requestID else { return }
        cancel()
    }

    func cancel() {
        requestID = nil
        timeout?.cancel(); timeout = nil
    }
}
