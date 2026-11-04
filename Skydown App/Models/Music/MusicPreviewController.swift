import Foundation

enum MusicPreviewPhase: Equatable { case idle, loading, playing, paused, failed }
enum MusicPreviewEvent { case playing, waiting, failed, ended, interrupted }

struct MusicPreviewIdentity: Equatable {
    let trackID: Int
    let artist: String
    let source: String
    let spotifyTrackID: String?
    let spotifyArtistID: String?
}

/// Native transport only. Navigation and selected work belong to the controller.
@MainActor protocol MusicPreviewPlaybackAdapter: AnyObject {
    var onEvent: ((MusicPreviewEvent, UInt64) -> Void)? { get set }
    var position: TimeInterval { get }
    /// Local transport ownership only; never probes a server or prepares a player.
    func retains(url: URL) -> Bool
    func play(url: URL, generation: UInt64, startPosition: TimeInterval)
    func resume(generation: UInt64)
    func pause()
    func clear()
}

/// One in-memory music journey. No IO, persistence or background playback.
@MainActor final class MusicPreviewController {
    private(set) var selectedTrack: Track?
    private(set) var artistContext = ""
    private(set) var identity: MusicPreviewIdentity?
    private(set) var phase: MusicPreviewPhase = .idle
    private(set) var generation: UInt64 = 0
    var onChange: (() -> Void)?
    var position: TimeInterval {
        guard phase == .playing || phase == .loading else { return retainedPosition }
        let current = adapter.position
        return current.isFinite && current >= 0 ? current : retainedPosition
    }
    private let adapter: any MusicPreviewPlaybackAdapter
    private let artistKey: (String) -> String
    private var loadedIdentity: MusicPreviewIdentity?
    private var retainedPosition: TimeInterval = 0
    private var accountID: String?
    private var hasBoundAccount = false
    private var isForeground = true

    init(adapter: any MusicPreviewPlaybackAdapter, artistKey: @escaping (String) -> String) {
        self.adapter = adapter
        self.artistKey = artistKey
        adapter.onEvent = { [weak self] event, generation in self?.receive(event, generation: generation) }
    }

    func matchesArtist(_ artist: String) -> Bool {
        identity != nil && artistKey(artistContext) == artistKey(artist)
    }

    func isSelected(_ track: Track, artist: String) -> Bool { identity == workIdentity(track, artist: artist) }

    /// Home can seed an empty journey; navigation never replaces an already selected work.
    func focus(_ track: Track, artist: String) {
        guard identity == nil else { return }
        let next = workIdentity(track, artist: artist)
        generation &+= 1
        adapter.clear()
        loadedIdentity = nil
        retainedPosition = 0
        selectedTrack = track
        artistContext = artist
        identity = next
        phase = .paused
        onChange?()
    }

    func toggle(_ track: Track, artist: String) {
        guard isForeground else { return }
        let next = workIdentity(track, artist: artist)
        if identity == next && (phase == .playing || phase == .loading) { pause(); return }
        let url = track.audioPreviewURL
        let startPosition = identity == next ? position : 0
        let canResume = identity == next && loadedIdentity == next && phase == .paused &&
            url.map { adapter.retains(url: $0) } == true
        generation &+= 1
        let attempt = generation
        if !canResume { adapter.clear(); loadedIdentity = nil }
        selectedTrack = track
        artistContext = artist
        identity = next
        retainedPosition = startPosition
        guard let url else { phase = .failed; onChange?(); return }
        phase = .loading
        onChange?()
        if canResume { adapter.resume(generation: attempt) }
        else { loadedIdentity = next; adapter.play(url: url, generation: attempt, startPosition: startPosition) }
    }

    func pause() {
        guard identity != nil, phase == .playing || phase == .loading else { return }
        retainedPosition = position
        generation &+= 1
        phase = .paused
        adapter.pause()
        onChange?()
    }

    func clear() {
        generation &+= 1
        adapter.clear()
        loadedIdentity = nil
        retainedPosition = 0
        selectedTrack = nil
        identity = nil
        artistContext = ""
        phase = .idle
        onChange?()
    }

    func bindAccount(_ nextID: String?) {
        if hasBoundAccount && accountID != nextID { clear() }
        accountID = nextID
        hasBoundAccount = true
    }

    func setForeground(_ active: Bool) {
        isForeground = active
        if !active { pause() }
    }

    private func workIdentity(_ track: Track, artist: String) -> MusicPreviewIdentity {
        let source = track.audioPreviewURL.map { "preview:\($0.absoluteString)" } ?? "external:\(track.externalURL ?? "")"
        return MusicPreviewIdentity(trackID: track.trackId, artist: artistKey(artist), source: source,
            spotifyTrackID: track.spotifyTrackID, spotifyArtistID: track.spotifyArtistID)
    }

    private func receive(_ event: MusicPreviewEvent, generation: UInt64) {
        guard generation == self.generation, identity != nil, phase == .playing || phase == .loading else { return }
        switch event {
        case .playing: phase = .playing
        case .waiting: phase = .loading
        case .failed:
            retainedPosition = position
            self.generation &+= 1
            phase = .failed
            adapter.pause()
        case .ended: clear(); return
        case .interrupted: pause(); return
        }
        onChange?()
    }
}
