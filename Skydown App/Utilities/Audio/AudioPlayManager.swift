//
//  AudioPlayManager.swift
//  Skydown App
//
//  Created by Yang D. Nash on 26.07.25.
//

import Foundation
import AVFoundation

class AudioPlayerManager: ObservableObject {
    @Published var currentlyPlayingId: Int?
    @Published private(set) var isPlaying = false
    @Published private(set) var playbackFailed = false
    private var timeControlObservation: NSKeyValueObservation?
    private var itemStatusObservation: NSKeyValueObservation?
    private var player: AVPlayer?
    private var playbackObserver: NSObjectProtocol?
    private var startupTimeout: DispatchWorkItem?
    private lazy var playbackRegistration = SkydownMediaPlaybackCoordinator.shared.makeRegistration { [weak self] in
        self?.stopFromCoordinator()
    }

    func playPreview(for track: Track) {
        guard let url = track.audioPreviewURL else { return }

        if currentlyPlayingId == track.trackId && !playbackFailed {
            stop()
            return
        }

        stop()
        configureAudioSession()
        player = AVPlayer(url: url)
        currentlyPlayingId = track.trackId
        if let activePlayer = player {
            timeControlObservation = activePlayer.observe(\.timeControlStatus, options: [.initial, .new]) { [weak self] observed, _ in
                DispatchQueue.main.async { [weak self, weak observed] in
                    guard let self, let observed, self.player === observed else { return }
                    self.isPlaying = observed.timeControlStatus == .playing
                    if self.isPlaying {
                        self.startupTimeout?.cancel()
                        self.startupTimeout = nil
                    }
                }
            }
            itemStatusObservation = activePlayer.currentItem?.observe(\.status, options: [.initial, .new]) { [weak self, weak activePlayer] item, _ in
                let failed = item.status == .failed
                DispatchQueue.main.async { [weak self, weak activePlayer] in
                    guard let self, let activePlayer, self.player === activePlayer else { return }
                    if failed {
                        self.playbackFailed = true
                        self.isPlaying = false
                        self.startupTimeout?.cancel()
                        self.startupTimeout = nil
                        activePlayer.pause()
                    }
                }
            }
        }
        observePlaybackFinished()
        let requestedPlayer = player
        let timeout = DispatchWorkItem { [weak self, weak requestedPlayer] in
            guard let self, let requestedPlayer, self.player === requestedPlayer, !self.isPlaying else { return }
            requestedPlayer.pause()
            self.playbackFailed = true
        }
        startupTimeout = timeout
        DispatchQueue.main.asyncAfter(deadline: .now() + 15, execute: timeout)
        playbackRegistration.activate()
        player?.play()
    }

    func stop() {
        playbackRegistration.deactivate()
        stopPlayback(resetFailure: true)
    }

    private func stopFromCoordinator() {
        stopPlayback(resetFailure: true)
    }

    private func stopPlayback(resetFailure: Bool) {
        startupTimeout?.cancel()
        startupTimeout = nil
        timeControlObservation?.invalidate()
        itemStatusObservation?.invalidate()
        timeControlObservation = nil
        itemStatusObservation = nil
        player?.pause()
        if let playbackObserver {
            NotificationCenter.default.removeObserver(playbackObserver)
            self.playbackObserver = nil
        }
        player = nil
        currentlyPlayingId = nil
        isPlaying = false
        if resetFailure {
            playbackFailed = false
        }
    }

    private func configureAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
        } catch {
            skydownDebugLog("Dev Fehler AudioSession:", error.localizedDescription)
        }
    }

    private func observePlaybackFinished() {
        guard let currentItem = player?.currentItem else { return }
        playbackObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: currentItem,
            queue: .main
        ) { [weak self, weak currentItem] _ in
            guard let self, let currentItem, self.player?.currentItem === currentItem else { return }
            self.stop()
        }
    }

    deinit {
        startupTimeout?.cancel()
        timeControlObservation?.invalidate()
        itemStatusObservation?.invalidate()
        if let playbackObserver { NotificationCenter.default.removeObserver(playbackObserver) }
        player?.pause()
    }
}
