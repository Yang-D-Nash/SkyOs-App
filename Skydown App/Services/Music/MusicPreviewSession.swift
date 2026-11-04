import Combine
import Foundation

/// Views share one feature-owned preview session, not separate AVPlayers.
@MainActor final class MusicPreviewSession: ObservableObject {
    private let controller: MusicPreviewController
    private var accountObservation: AnyCancellable?
    private var appIsActive = true
    private var mediaRootVisible = false
    private var artistPresentation = ArtistMediaPreviewGate()
    var selectedTrack: Track? { controller.selectedTrack }
    var artistContext: String { controller.artistContext }
    var phase: MusicPreviewPhase { controller.phase }
    var currentlyPlayingId: Int? { controller.selectedTrack?.trackId }
    var isPlaying: Bool { phase == .playing }
    var isPaused: Bool { phase == .paused }
    var isLoading: Bool { phase == .loading }
    var playbackFailed: Bool { phase == .failed }
    var position: TimeInterval { controller.position }

    init(adapter: (any MusicPreviewPlaybackAdapter)? = nil) {
        controller = MusicPreviewController(adapter: adapter ?? AudioPlayerManager(), artistKey: {
            musicArtistKey(canonicalZweizweiArtistName($0))
        })
        controller.onChange = { [weak self] in self?.objectWillChange.send() }
        controller.setForeground(false)
    }

    func bindAccounts(_ accounts: AnyPublisher<String?, Never>) {
        accountObservation = accounts.removeDuplicates().receive(on: DispatchQueue.main).sink { [weak self] id in
            guard let self else { return }
            self.artistPresentation.reset()
            self.controller.bindAccount(id)
            self.updateForeground()
        }
    }

    func track(for artist: String) -> Track? { controller.matchesArtist(artist) ? selectedTrack : nil }
    func isSelected(_ track: Track, artist: String) -> Bool { controller.isSelected(track, artist: artist) }
    func focusForNavigation(_ track: Track, artist: String) { controller.focus(track, artist: artist) }
    func playPreview(for track: Track, artist: String? = nil) {
        controller.toggle(track, artist: artist ?? track.artistName ?? "")
    }
    func pause() { controller.pause() }
    func stop() { controller.clear() }
    func setAppActive(_ active: Bool) {
        appIsActive = active
        updateForeground()
    }
    func setMediaRootVisible(_ visible: Bool) {
        mediaRootVisible = visible
        updateForeground()
    }
    func beginArtistPresentation(id: String) {
        artistPresentation.begin(id: id)
        updateForeground()
    }
    func endArtistPresentation(id: String) {
        artistPresentation.end(id: id)
        updateForeground()
    }
    private func updateForeground() {
        controller.setForeground(appIsActive && artistPresentation.allows(rootVisible: mediaRootVisible))
    }
}
