import Combine
import Foundation

@MainActor
protocol YouTubeResumeControlling: AnyObject {
    func captureAndPause()
    func finish(_ completion: @escaping () -> Void)
}

/// A sheet can request a bounded capture without owning a WebKit instance.
@MainActor
final class YouTubeResumeCommands: ObservableObject {
    private weak var target: (any YouTubeResumeControlling)?

    func attach(_ target: any YouTubeResumeControlling) { self.target = target }
    func detach(_ target: any YouTubeResumeControlling) {
        if self.target === target { self.target = nil }
    }
    func captureAndPause() { target?.captureAndPause() }
    func finish(_ completion: @escaping () -> Void) {
        guard let target else { completion(); return }
        target.finish(completion)
    }
}
