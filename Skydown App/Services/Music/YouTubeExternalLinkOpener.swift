import Foundation
import UIKit

/// Captures before a provider-origin link opens outside WK; it never retires the mounted player.
@MainActor
final class YouTubeExternalLinkOpener {
    private let openURL: @MainActor (URL) -> Void
    private var requestID: UUID?
    private var timeout: DispatchWorkItem?

    init(openURL: (@MainActor (URL) -> Void)? = nil) {
        self.openURL = openURL ?? { UIApplication.shared.open($0, options: [:], completionHandler: nil) }
    }

    func open(_ url: URL, isCurrent: @escaping () -> Bool, capture: (@escaping () -> Void) -> Void) {
        guard requestID == nil, isCurrent() else { return }
        let id = UUID()
        requestID = id
        let complete: () -> Void = { [weak self] in
            guard let self, self.requestID == id else { return }
            self.timeout?.cancel(); self.timeout = nil; self.requestID = nil
            if isCurrent() { self.openURL(url) }
        }
        let timeout = DispatchWorkItem(block: complete)
        self.timeout = timeout
        DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(300), execute: timeout)
        capture(complete)
    }

    func cancel() {
        requestID = nil
        timeout?.cancel(); timeout = nil
    }
}
