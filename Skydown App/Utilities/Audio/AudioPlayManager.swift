import AVFoundation
import Foundation

/// Sole native preview transport. Pause retains this AVPlayer and its position.
@MainActor final class AudioPlayerManager: MusicPreviewPlaybackAdapter {
    var onEvent: ((MusicPreviewEvent, UInt64) -> Void)?
    var position: TimeInterval {
        if let pendingStartPosition { return pendingStartPosition }
        let seconds = player?.currentTime().seconds ?? 0
        return seconds.isFinite ? max(0, seconds) : 0
    }
    private var player: AVPlayer?
    private var activeGeneration: UInt64?
    private var pendingStartPosition: TimeInterval?
    private var timeObservation: NSKeyValueObservation?
    private var statusObservation: NSKeyValueObservation?
    private var notifications: [NSObjectProtocol] = []
    private var startupTimeout: DispatchWorkItem?
    private lazy var playbackRegistration = SkydownMediaPlaybackCoordinator.shared.makeRegistration { [weak self] in
        self?.stopFromCoordinator()
    }

    func play(url: URL, generation: UInt64, startPosition: TimeInterval) {
        clear()
        player = AVPlayer(url: url)
        pendingStartPosition = startPosition.isFinite && startPosition > 0 ? startPosition : nil
        start(generation: generation)
    }

    func resume(generation: UInt64) {
        guard player != nil else { onEvent?(.failed, generation); return }
        start(generation: generation)
    }

    func pause() {
        activeGeneration = nil
        removeObservers()
        player?.pause()
        player?.currentItem?.cancelPendingSeeks()
        playbackRegistration.deactivate()
    }

    func clear() {
        pause()
        player?.replaceCurrentItem(with: nil)
        player = nil
        pendingStartPosition = nil
    }

    private func start(generation: UInt64) {
        removeObservers()
        activeGeneration = generation
        guard configureAudioSession() else { fail(generation); return }
        guard let currentPlayer = player else { fail(generation); return }
        timeObservation = currentPlayer.observe(\.timeControlStatus, options: [.initial, .new]) { [weak self, weak currentPlayer] _, _ in
            DispatchQueue.main.async {
                guard let self, let currentPlayer, self.player === currentPlayer,
                      self.activeGeneration == generation else { return }
                if currentPlayer.timeControlStatus == .playing {
                    self.startupTimeout?.cancel()
                    self.startupTimeout = nil
                    self.onEvent?(.playing, generation)
                } else {
                    self.onEvent?(.waiting, generation)
                    self.armTimeout(for: currentPlayer, generation: generation)
                }
            }
        }
        statusObservation = currentPlayer.currentItem?.observe(\.status, options: [.initial, .new]) { [weak self, weak currentPlayer] item, _ in
            guard item.status == .failed else { return }
            DispatchQueue.main.async {
                guard let self, let currentPlayer, self.player === currentPlayer,
                      self.activeGeneration == generation else { return }
                self.fail(generation)
            }
        }
        observeNotifications(for: currentPlayer, generation: generation)
        armTimeout(for: currentPlayer, generation: generation)
        playbackRegistration.activate()
        if let pendingStartPosition {
            currentPlayer.seek(to: CMTime(seconds: pendingStartPosition, preferredTimescale: 600),
                toleranceBefore: .zero, toleranceAfter: .zero) { [weak self, weak currentPlayer] finished in
                DispatchQueue.main.async {
                    guard let self, let currentPlayer, self.player === currentPlayer,
                          self.activeGeneration == generation else { return }
                    guard finished else { self.fail(generation); return }
                    self.pendingStartPosition = nil
                    currentPlayer.play()
                }
            }
        } else {
            currentPlayer.play()
        }
    }

    private func armTimeout(for currentPlayer: AVPlayer, generation: UInt64) {
        guard startupTimeout == nil else { return }
        let timeout = DispatchWorkItem { [weak self, weak currentPlayer] in
            guard let self, let currentPlayer, self.player === currentPlayer,
                  self.activeGeneration == generation, currentPlayer.timeControlStatus != .playing else { return }
            self.fail(generation)
        }
        startupTimeout = timeout
        DispatchQueue.main.asyncAfter(deadline: .now() + 15, execute: timeout)
    }

    private func fail(_ generation: UInt64) {
        guard activeGeneration == generation else { return }
        pause()
        onEvent?(.failed, generation)
    }

    private func stopFromCoordinator() {
        guard let generation = activeGeneration else { return }
        onEvent?(.interrupted, generation)
    }

    private func configureAudioSession() -> Bool {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default)
            try session.setActive(true)
            return true
        } catch { return false }
    }

    private func observeNotifications(for currentPlayer: AVPlayer, generation: UInt64) {
        if let item = currentPlayer.currentItem {
            notifications.append(NotificationCenter.default.addObserver(forName: .AVPlayerItemDidPlayToEndTime,
                object: item, queue: .main) { [weak self, weak currentPlayer] _ in
                DispatchQueue.main.async {
                    guard let self, let currentPlayer, self.player === currentPlayer,
                          self.activeGeneration == generation else { return }
                    self.onEvent?(.ended, generation)
                }
            })
        }
        notifications.append(NotificationCenter.default.addObserver(forName: AVAudioSession.interruptionNotification,
            object: nil, queue: .main) { [weak self] notification in
            guard let type = notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
                  type == AVAudioSession.InterruptionType.began.rawValue else { return }
            DispatchQueue.main.async {
                guard let self, self.activeGeneration == generation else { return }
                self.onEvent?(.interrupted, generation)
            }
        })
        notifications.append(NotificationCenter.default.addObserver(forName: AVAudioSession.routeChangeNotification,
            object: nil, queue: .main) { [weak self] notification in
            guard let reason = notification.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt,
                  reason == AVAudioSession.RouteChangeReason.oldDeviceUnavailable.rawValue else { return }
            DispatchQueue.main.async {
                guard let self, self.activeGeneration == generation else { return }
                self.onEvent?(.interrupted, generation)
            }
        })
    }

    private func removeObservers() {
        startupTimeout?.cancel()
        startupTimeout = nil
        timeObservation?.invalidate()
        statusObservation?.invalidate()
        timeObservation = nil
        statusObservation = nil
        notifications.forEach { NotificationCenter.default.removeObserver($0) }
        notifications.removeAll()
    }

    deinit {
        startupTimeout?.cancel()
        timeObservation?.invalidate()
        statusObservation?.invalidate()
        notifications.forEach { NotificationCenter.default.removeObserver($0) }
        player?.pause()
    }
}
