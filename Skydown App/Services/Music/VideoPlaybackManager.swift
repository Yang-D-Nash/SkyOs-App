import AVFoundation
import Combine
import Foundation

/// A single retained AVPlayerItem; coordinator interruption pauses, explicit reset discards it.
final class VideoPlaybackManager: ObservableObject {
    @Published private(set) var selectedVideoID: String?
    @Published private(set) var playingVideoID: String?
    @Published private(set) var player = AVPlayer()
    private var policy = NativeVideoPlaybackPolicy()
    private var playbackObserver: NSObjectProtocol?
    private var statusObserver: NSKeyValueObservation?
    private var playerStatusObserver: NSKeyValueObservation?
    private var jumpObserver: NSObjectProtocol?
    private let audioInterruption = NativeAudioInterruptionObservation()
    private let activity = VideoPlaybackActivityMonitor()
    private lazy var playbackRegistration = SkydownMediaPlaybackCoordinator.shared.makeRegistration { [weak self] in
        self?.pauseForNavigation()
    }

    deinit { stop() }

    func load(video: SkydownVideoHubItem?) { _ = prepare(video.flatMap(identity), selectedID: video?.id, explicitRetry: false) }
    func load(source: NativeVideoPlaybackPolicy.Identity?) { _ = prepare(source.flatMap(validated), selectedID: source?.id, explicitRetry: false) }

    private func prepare(_ next: NativeVideoPlaybackPolicy.Identity?, selectedID: String?, explicitRetry: Bool) -> NativeVideoPlaybackPolicy.Preparation {
        let heldURL = (player.currentItem?.asset as? AVURLAsset)?.url.absoluteString
        let hasTransport = player.currentItem != nil && heldURL == next?.sourceURL
        let failed = player.status == .failed || player.currentItem?.status == .failed
        let currentTransportFailed = failed && policy.identity == next
        if policy.identity == next { recordPosition(failingTransport: failed) }
        let decision = policy.prepare(next, hasTransport: hasTransport, transportFailed: failed, explicitRetry: explicitRetry)
        if selectedVideoID != selectedID { selectedVideoID = selectedID }
        guard decision != .retain else {
            if currentTransportFailed { discardFailedTransport() }
            else if !hasTransport { pauseForNavigation() }
            return decision
        }
        clearPlaybackObservers()
        activity.stop()
        playbackRegistration.deactivate()
        player.pause()
        player.currentItem?.cancelPendingSeeks()
        playingVideoID = nil
        if player.status == .failed { player = AVPlayer() }
        if decision == .replace, let next, let url = URL(string: next.sourceURL) {
            player.replaceCurrentItem(with: AVPlayerItem(url: url))
        } else { player.replaceCurrentItem(with: nil) }
        if let item = player.currentItem { activity.watch(player, item: item) { [weak self, weak item] in
            if let item { self?.nativeActivityChanged(item) }
        } }
        return decision
    }

    func togglePlayback(for video: SkydownVideoHubItem) {
        guard let next = identity(video) else { return }
        if policy.identity == next && playingVideoID == video.id && !policy.failed {
            pauseForNavigation()
        } else { play(video: video) }
    }

    @discardableResult
    func play(video: SkydownVideoHubItem) -> NativeVideoPlaybackPolicy.Ticket? {
        guard let next = identity(video) else { return nil }
        return play(source: next)
    }

    @discardableResult
    func play(source: NativeVideoPlaybackPolicy.Identity) -> NativeVideoPlaybackPolicy.Ticket? {
        guard SkydownMediaPlaybackCoordinator.shared.isForeground, let next = validated(source) else { return nil }
        let preparation = prepare(next, selectedID: next.id, explicitRetry: true)
        guard policy.identity == next, let item = player.currentItem,
              let ticket = policy.beginPlayback(recreated: preparation == .replace) else { return nil }
        clearPlaybackObservers()
        observe(item, ticket: ticket)
        playbackRegistration.activate()
        guard SkydownMediaPlaybackCoordinator.shared.isForeground, player.currentItem === item,
              policy.accepts(ticket) else { return nil }
        playingVideoID = next.id
        if let position = ticket.startPosition {
            player.pause()
            player.seek(to: CMTime(seconds: position, preferredTimescale: 600), toleranceBefore: .zero, toleranceAfter: .zero) { [weak self, weak item] finished in
                DispatchQueue.main.async {
                    guard let self, let item, self.player.currentItem === item, self.policy.accepts(ticket) else { return }
                    guard SkydownMediaPlaybackCoordinator.shared.isForeground else { self.pauseForNavigation(); return }
                    guard finished else { self.pauseForNavigation(); return }
                    guard self.policy.finishSeek(ticket, finished: finished) else { return }
                    self.player.play()
                }
            }
        } else { player.play() }
        return ticket
    }

    func pauseForNavigation() {
        recordPosition(failingTransport: player.status == .failed || player.currentItem?.status == .failed)
        policy.pause()
        clearPlaybackObservers()
        playingVideoID = nil
        player.pause()
        player.currentItem?.cancelPendingSeeks()
        playbackRegistration.deactivate()
    }

    func stop() {
        policy.clear()
        clearPlaybackObservers()
        activity.stop()
        player.pause()
        player.currentItem?.cancelPendingSeeks()
        player.replaceCurrentItem(with: nil)
        selectedVideoID = nil; playingVideoID = nil
        playbackRegistration.deactivate()
    }

    func pauseIfCurrent(_ ticket: NativeVideoPlaybackPolicy.Ticket?) {
        guard let ticket, policy.accepts(ticket) else { return }
        pauseForNavigation()
    }

    func isCurrent(_ video: SkydownVideoHubItem) -> Bool {
        guard let expected = identity(video) else { return false }
        return isCurrent(source: expected)
    }

    func isCurrent(source: NativeVideoPlaybackPolicy.Identity) -> Bool {
        guard let expected = validated(source), let asset = player.currentItem?.asset as? AVURLAsset else { return false }
        return policy.identity == expected && !policy.failed && asset.url.absoluteString == expected.sourceURL
    }

    @discardableResult
    func seek(by seconds: Double, video: SkydownVideoHubItem) -> NativeVideoPlaybackPolicy.Ticket? {
        guard let source = identity(video) else { return nil }; return seek(by: seconds, source: source)
    }
    @discardableResult
    func seek(by seconds: Double, source: NativeVideoPlaybackPolicy.Identity) -> NativeVideoPlaybackPolicy.Ticket? {
        guard SkydownMediaPlaybackCoordinator.shared.isForeground, isCurrent(source: source), let item = player.currentItem else { return nil }
        let current = player.currentTime().seconds
        guard current.isFinite, seconds.isFinite else { return nil }
        var target = max(0, current + seconds)
        let duration = item.duration.seconds
        if duration.isFinite && duration > 0 { target = min(target, duration) }
        let shouldContinue = playingVideoID == source.id
        guard let ticket = policy.beginSeek(to: target) else { return nil }
        clearPlaybackObservers()
        player.pause()
        observe(item, ticket: ticket)
        player.seek(to: CMTime(seconds: target, preferredTimescale: 600), toleranceBefore: .zero, toleranceAfter: .zero) { [weak self, weak item] finished in
            DispatchQueue.main.async {
                guard let self, let item, self.player.currentItem === item, self.policy.accepts(ticket) else { return }
                guard SkydownMediaPlaybackCoordinator.shared.isForeground else { self.pauseForNavigation(); return }
                guard self.policy.finishSeek(ticket, finished: finished) else { self.pauseForNavigation(); return }
                self.recordPosition()
                if shouldContinue {
                    self.playbackRegistration.activate()
                    guard SkydownMediaPlaybackCoordinator.shared.isForeground, self.player.currentItem === item,
                          self.policy.accepts(ticket) else { return }
                    self.player.play()
                }
            }
        }
        return ticket
    }

    private func identity(_ video: SkydownVideoHubItem) -> NativeVideoPlaybackPolicy.Identity? {
        guard video.isPlayable else { return nil }
        return validated(.init(id: video.id, sourceURL: video.nativePlaybackURLString))
    }

    private func validated(_ source: NativeVideoPlaybackPolicy.Identity) -> NativeVideoPlaybackPolicy.Identity? {
        guard !source.id.isEmpty, let url = URL(string: source.sourceURL.trimmingCharacters(in: .whitespacesAndNewlines)),
              ["https", "http"].contains(url.scheme?.lowercased() ?? ""),
              url.host?.isEmpty == false, url.user == nil, url.password == nil else { return nil }
        return .init(id: source.id, sourceURL: url.absoluteString)
    }

    private func observe(_ item: AVPlayerItem, ticket: NativeVideoPlaybackPolicy.Ticket) {
        playbackObserver = NotificationCenter.default.addObserver(forName: AVPlayerItem.didPlayToEndTimeNotification,
            object: item, queue: .main) { [weak self, weak item] _ in
                guard let self, let item, self.player.currentItem === item, self.policy.ended(ticket) else { return }
                self.playingVideoID = nil; self.player.pause()
                self.playbackRegistration.deactivate()
                self.clearPlaybackObservers()
            }
        statusObserver = item.observe(\.status, options: [.initial, .new]) { [weak self] observed, _ in
            guard observed.status == .failed else { return }
            DispatchQueue.main.async { [weak self, weak observed] in
                guard let self, let observed else { return }
                self.failed(item: observed, ticket: ticket)
            }
        }
        playerStatusObserver = player.observe(\.status, options: [.initial, .new]) { [weak self, weak item] observed, _ in
            guard observed.status == .failed else { return }
            DispatchQueue.main.async { [weak self, weak item] in
                guard let self, let item, self.player === observed else { return }
                self.failed(item: item, ticket: ticket)
            }
        }
        jumpObserver = NotificationCenter.default.addObserver(forName: AVPlayerItem.timeJumpedNotification,
            object: item, queue: .main) { [weak self, weak item] _ in
                guard let self, let item, self.player.currentItem === item, self.policy.accepts(ticket) else { return }
                self.recordPosition()
            }
        audioInterruption.start { [weak self, weak item] in
            guard let self, let item, self.player.currentItem === item else { return }
            self.pauseIfCurrent(ticket)
        }
    }

    private func failed(item: AVPlayerItem, ticket: NativeVideoPlaybackPolicy.Ticket) {
        guard player.currentItem === item, policy.accepts(ticket) else { return }
        recordPosition(failingTransport: true)
        guard policy.fail(ticket) else { return }
        discardFailedTransport()
    }

    private func discardFailedTransport() {
        clearPlaybackObservers()
        activity.stop()
        player.pause(); player.currentItem?.cancelPendingSeeks()
        player.replaceCurrentItem(with: nil)
        playingVideoID = nil
        playbackRegistration.deactivate()
    }

    private func clearPlaybackObservers() {
        if let playbackObserver { NotificationCenter.default.removeObserver(playbackObserver) }
        playbackObserver = nil
        statusObserver?.invalidate(); statusObserver = nil
        playerStatusObserver?.invalidate(); playerStatusObserver = nil
        if let jumpObserver { NotificationCenter.default.removeObserver(jumpObserver) }
        jumpObserver = nil
        audioInterruption.stop()
    }

    private func nativeActivityChanged(_ item: AVPlayerItem) {
        guard player.currentItem === item, !policy.failed, player.status != .failed, item.status != .failed else { return }
        if player.timeControlStatus == .paused {
            if playingVideoID != nil && policy.pendingStartPosition == nil { pauseForNavigation() }
        } else if !SkydownMediaPlaybackCoordinator.shared.isForeground { pauseForNavigation() }
        else if playingVideoID == nil, let source = policy.identity { _ = play(source: source) }
    }

    private func recordPosition(failingTransport: Bool = false) {
        guard policy.pendingStartPosition == nil, let item = player.currentItem,
              let asset = item.asset as? AVURLAsset, asset.url.absoluteString == policy.identity?.sourceURL else { return }
        policy.recordPosition(player.currentTime().seconds, failingTransport: failingTransport)
    }
}
