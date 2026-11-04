import AVFoundation
import Combine
import Foundation

/// Generated media belongs to one mounted account lifetime; an old result cannot rebind after sign-out.
@MainActor
final class AgentMediaPlaybackSession: ObservableObject {
    private let playback: VideoPlaybackManager
    private var observation: AnyCancellable?
    private var boundEpoch: UUID?
    private var source: NativeVideoPlaybackPolicy.Identity?
    private var invalidated = false
    var player: AVPlayer { playback.player }
    var isPlaying: Bool { source.map { playback.playingVideoID == $0.id } ?? false }

    init(playback: VideoPlaybackManager? = nil) {
        let playback = playback ?? VideoPlaybackManager()
        self.playback = playback
        observation = playback.objectWillChange.sink { [weak self] _ in self?.objectWillChange.send() }
    }

    func prepare(url: URL, epoch: UUID) {
        guard !invalidated else { return }
        if let boundEpoch, boundEpoch != epoch { observeAccount(epoch); return }
        boundEpoch = epoch
        let next = NativeVideoPlaybackPolicy.Identity(id: "agent-media:\(epoch.uuidString)", sourceURL: url.absoluteString)
        guard source != next else { return }
        objectWillChange.send()
        playback.stop()
        source = next
        playback.load(source: next)
    }

    func observeAccount(_ epoch: UUID) {
        guard let boundEpoch else { self.boundEpoch = epoch; return }
        guard boundEpoch != epoch else { return }
        objectWillChange.send()
        invalidated = true
        source = nil
        playback.stop()
    }

    func toggle(epoch: UUID) {
        guard !invalidated, boundEpoch == epoch, let source else { observeAccount(epoch); return }
        if isPlaying { playback.pauseForNavigation() } else { playback.play(source: source) }
    }

    func pause() { playback.pauseForNavigation() }
}
