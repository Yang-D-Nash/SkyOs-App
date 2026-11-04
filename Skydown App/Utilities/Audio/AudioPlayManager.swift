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
    private let audioInterruption = NativeAudioInterruptionObservation()
    private var startupTimeout: DispatchWorkItem?
    private lazy var playbackRegistration = SkydownMediaPlaybackCoordinator.shared.makeRegistration { [weak self] in
        self?.stopFromCoordinator()
    }

    func retains(url: URL) -> Bool {
        guard let player, player.status != .failed, let item = player.currentItem, item.status != .failed,
              let asset = item.asset as? AVURLAsset else { return false }
        return asset.url.absoluteString == url.absoluteString
    }

    func play(url: URL, generation: UInt64, startPosition: TimeInterval) {
        guard SkydownMediaPlaybackCoordinator.shared.isForeground else { onEvent?(.interrupted, generation); return }
        clear()
        player = AVPlayer(url: url)
        pendingStartPosition = startPosition.isFinite && startPosition > 0 ? startPosition : nil
        start(generation: generation)
    }

    func resume(generation: UInt64) {
        guard SkydownMediaPlaybackCoordinator.shared.isForeground else { onEvent?(.interrupted, generation); return }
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
        guard SkydownMediaPlaybackCoordinator.shared.isForeground else { stopFromCoordinator(); return }
        guard configureAudioSession() else { fail(generation); return }
        guard activeGeneration == generation, SkydownMediaPlaybackCoordinator.shared.isForeground,
              let currentPlayer = player else { return }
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
        guard activeGeneration == generation, player === currentPlayer,
              SkydownMediaPlaybackCoordinator.shared.isForeground else { return }
        if let pendingStartPosition {
            currentPlayer.seek(to: CMTime(seconds: pendingStartPosition, preferredTimescale: 600),
                toleranceBefore: .zero, toleranceAfter: .zero) { [weak self, weak currentPlayer] finished in
                DispatchQueue.main.async {
                    guard let self, let currentPlayer, self.player === currentPlayer,
                          self.activeGeneration == generation else { return }
                    guard SkydownMediaPlaybackCoordinator.shared.isForeground else { self.stopFromCoordinator(); return }
                    guard finished else { self.fail(generation); return }
                    self.pendingStartPosition = nil
                    currentPlayer.play()
                }
            }
        } else {
            if SkydownMediaPlaybackCoordinator.shared.isForeground { currentPlayer.play() } else { stopFromCoordinator() }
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
        pause()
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
        let currentPlayerIdentity = ObjectIdentifier(currentPlayer)
        if let item = currentPlayer.currentItem {
            notifications.append(NotificationCenter.default.addObserver(forName: AVPlayerItem.didPlayToEndTimeNotification,
                object: item, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated {
                    guard let self, let player = self.player, ObjectIdentifier(player) == currentPlayerIdentity,
                          self.activeGeneration == generation else { return }
                    self.pause()
                    self.onEvent?(.ended, generation)
                }
            })
        }
        audioInterruption.start { [weak self, weak currentPlayer] in
            MainActor.assumeIsolated {
                guard let self, let currentPlayer, self.player === currentPlayer,
                      self.activeGeneration == generation else { return }
                self.stopFromCoordinator()
            }
        }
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
        audioInterruption.stop()
    }

    deinit {
        startupTimeout?.cancel()
        timeObservation?.invalidate()
        statusObservation?.invalidate()
        notifications.forEach { NotificationCenter.default.removeObserver($0) }
        player?.pause()
    }
}
