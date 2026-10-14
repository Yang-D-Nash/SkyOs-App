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

    func playPreview(for track: Track) {
        guard let urlString = track.previewUrl,
              let url = URL(string: urlString) else { return }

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
                }
            }
            itemStatusObservation = activePlayer.currentItem?.observe(\.status, options: [.initial, .new]) { [weak self, weak activePlayer] item, _ in
                let failed = item.status == .failed
                DispatchQueue.main.async { [weak self, weak activePlayer] in
                    guard let self, let activePlayer, self.player === activePlayer else { return }
                    if failed {
                        self.playbackFailed = true
                        self.isPlaying = false
                    }
                }
            }
        }
        observePlaybackFinished()
        player?.play()
    }

    func stop() {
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
        playbackFailed = false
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
        ) { [weak self] _ in
            self?.stop()
        }
    }
}
