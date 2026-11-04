import Foundation

/// One document's native playback claim. A pause must be acknowledged before it can reclaim media.
struct YouTubePlaybackActivity {
    enum Transition { case activate, deactivate, none }
    private(set) var isActive = false
    private(set) var pendingRequestID: String?

    mutating func beginPause(requestID: String) {
        isActive = false
        pendingRequestID = requestID
    }

    @discardableResult
    mutating func acknowledge(requestID: String?, state: YouTubePlaybackState) -> Bool {
        guard let requestID, requestID == pendingRequestID,
              state == .ready || state == .paused || state == .ended else { return false }
        pendingRequestID = nil
        return true
    }

    func accepts(state: YouTubePlaybackState) -> Bool { state != .playing || pendingRequestID == nil }

    mutating func observeAccepted(state: YouTubePlaybackState) -> Transition {
        guard accepts(state: state) else { return .none }
        switch state {
        case .playing:
            guard !isActive else { return .none }
            isActive = true
            return .activate
        case .paused, .ended, .error:
            guard isActive else { return .none }
            isActive = false
            return .deactivate
        case .ready: return .none
        }
    }
}
