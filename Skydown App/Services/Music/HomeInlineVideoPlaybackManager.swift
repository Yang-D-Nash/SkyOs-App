import AVFoundation
import Combine

/// Home borrows the same native transport semantics instead of maintaining a second focus/position policy.
final class HomeInlineVideoPlaybackManager: ObservableObject {
    private let owner: VideoPlaybackManager
    private var observation: AnyCancellable?
    var currentVideoID: String? { owner.selectedVideoID }
    var isPlaying: Bool { owner.playingVideoID != nil }
    var player: AVPlayer { owner.player }

    init(owner: VideoPlaybackManager = VideoPlaybackManager()) {
        self.owner = owner
        observation = owner.objectWillChange.sink { [weak self] _ in self?.objectWillChange.send() }
    }

    func prepare(video: FeaturedHomeVideo?) {
        owner.load(source: video.map(source))
    }

    func togglePlayback(for video: FeaturedHomeVideo) {
        let source = source(video)
        if owner.isCurrent(source: source), owner.playingVideoID == video.id { stop() }
        else { owner.play(source: source) }
    }

    /// Navigation, coordinator interruption and background retain the current item/position.
    func stop() { owner.pauseForNavigation() }

    private func source(_ video: FeaturedHomeVideo) -> NativeVideoPlaybackPolicy.Identity {
        .init(id: video.id, sourceURL: video.nativePlaybackURLString)
    }
}
