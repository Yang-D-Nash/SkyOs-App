import Foundation

@MainActor private final class FakePreviewAdapter: MusicPreviewPlaybackAdapter {
    var onEvent: ((MusicPreviewEvent, UInt64) -> Void)?
    var position: TimeInterval = 0
    var loads = 0
    var resumes = 0
    var pauses = 0
    var clears = 0
    var generation: UInt64 = 0
    var lastStartPosition: TimeInterval = 0
    private var retainedURL: URL?
    func retains(url: URL) -> Bool { retainedURL == url }
    func play(url: URL, generation: UInt64, startPosition: TimeInterval) {
        retainedURL = url
        loads += 1; self.generation = generation; lastStartPosition = startPosition; position = startPosition
    }
    func resume(generation: UInt64) { resumes += 1; self.generation = generation }
    func pause() { pauses += 1 }
    func clear() { clears += 1; position = 0; retainedURL = nil }
    func emit(_ event: MusicPreviewEvent, generation: UInt64? = nil) { onEvent?(event, generation ?? self.generation) }
}

@main private struct MusicPreviewSessionChecks {
    @MainActor static func main() {
        let adapter = FakePreviewAdapter()
        let session = MusicPreviewController(adapter: adapter, artistKey: { $0.trimmingCharacters(in: .whitespaces).lowercased() })
        let a = track(1, artist: "Artist A", spotify: "spotify-a")
        let b = track(2, artist: "Artist B", spotify: "spotify-b")
        session.bindAccount("A")
        session.focus(a, artist: "Artist A")
        require(session.phase == .paused && adapter.loads == 0, "Home focus must not autoplay")
        session.toggle(a, artist: "Artist A")
        require(session.phase == .loading && adapter.loads == 1, "Explicit play starts one transport")
        adapter.emit(.playing)
        adapter.position = 12
        require(session.phase == .playing && session.matchesArtist(" artist a "), "Canonical artist context")
        require(!session.matchesArtist("Artist B") && session.selectedTrack?.trackId == 1,
            "Browsing another artist must not relabel or replace A")
        session.focus(a, artist: "ARTIST A")
        session.focus(b, artist: "Artist B")
        require(session.phase == .playing && session.position == 12 && adapter.loads == 1,
            "Same work Home entry preserves player and position")
        require(session.selectedTrack?.trackId == 1, "Home navigation to another artist cannot replace the active work")
        let oldAttempt = adapter.generation
        session.pause()
        require(session.phase == .paused && session.position == 12 && session.selectedTrack?.trackId == 1,
            "Video/external/navigation pause preserves work and position")
        adapter.emit(.playing, generation: oldAttempt)
        require(session.phase == .paused, "Late pre-pause callback cannot resume")
        session.setForeground(true)
        require(adapter.resumes == 0 && session.phase == .paused, "Return cannot autoplay")
        session.toggle(a, artist: "Artist A")
        require(adapter.resumes == 1 && adapter.loads == 1 && session.position == 12, "Explicit resume reuses transport")
        adapter.emit(.playing)
        adapter.emit(.interrupted)
        require(session.phase == .paused && session.position == 12, "Coordinator pause preserves position")

        session.toggle(a, artist: "Artist A")
        let loadingAttempt = adapter.generation
        session.toggle(a, artist: "Artist A")
        adapter.emit(.playing, generation: loadingAttempt)
        require(session.phase == .paused, "Loading cancellation remains usable and rejects late play")
        session.toggle(a, artist: "Artist A")
        let failureAttempt = adapter.generation
        let previousPauses = adapter.pauses
        adapter.emit(.failed)
        adapter.emit(.waiting, generation: failureAttempt)
        require(session.phase == .failed && adapter.pauses == previousPauses + 1, "Failure pauses native transport and cannot return to loading")
        session.toggle(a, artist: "Artist A")
        require(session.phase == .loading && adapter.loads == 2 && adapter.lastStartPosition == 12,
            "Same-work retry rebuilds transport at the retained failure position")

        let retrySeekAttempt = adapter.generation
        session.setForeground(false)
        adapter.emit(.playing, generation: retrySeekAttempt)
        require(session.phase == .paused && session.position == 12,
            "A late retry/seek completion after root/background exit cannot start playback")
        let resumeCount = adapter.resumes
        session.toggle(a, artist: "Artist A")
        require(session.phase == .paused && adapter.resumes == resumeCount, "Hidden/background intents cannot restart")
        session.setForeground(true)
        require(session.phase == .paused && adapter.resumes == resumeCount, "Foreground return never autoplays")
        session.toggle(a, artist: "Artist A")
        adapter.emit(.playing)
        let beforeSwitch = adapter.loads
        let sameIntDifferentSpotify = track(1, artist: "Artist A", spotify: "different-provider-work")
        session.toggle(sameIntDifferentSpotify, artist: "Artist A")
        require(adapter.loads == beforeSwitch + 1 && adapter.lastStartPosition == 0,
            "Same integer/source with different Spotify ID is another work, starting at zero")
        adapter.position = 12
        adapter.emit(.failed)
        let newSource = track(1, artist: "Artist A", spotify: "different-provider-work", url: "https://example.invalid/new.m4a")
        session.toggle(newSource, artist: "Artist A")
        require(adapter.loads == beforeSwitch + 2 && adapter.lastStartPosition == 0,
            "Changed source after failure cannot inherit the old work's position")
        session.toggle(b, artist: "Artist B")
        let bAttempt = adapter.generation
        session.bindAccount("B")
        session.bindAccount("A")
        adapter.emit(.playing, generation: bAttempt)
        require(session.selectedTrack == nil && session.phase == .idle && session.position == 0,
            "A→B→A resets private lifecycle and ignores old callbacks")
        session.toggle(a, artist: "Artist A")
        adapter.emit(.playing)
        adapter.emit(.ended)
        require(session.phase == .idle && session.selectedTrack == nil, "Natural end resets; no other song starts")
        let unavailable = track(3, artist: "Artist A", spotify: nil, url: nil)
        let beforeUnavailable = adapter.loads
        session.toggle(unavailable, artist: "Artist A")
        require(session.phase == .failed && session.selectedTrack?.trackId == 3 && adapter.loads == beforeUnavailable,
            "Missing preview keeps exact work; no stream or substitute")
        let credentials = track(4, artist: "Artist A", spotify: nil,
            url: "https://user:secret@example.invalid/preview.m4a")
        let beforeCredentials = adapter.loads
        session.toggle(credentials, artist: "Artist A")
        require(session.phase == .failed && adapter.loads == beforeCredentials,
            "Credential-bearing preview URL must not reach the native adapter")
        session.clear()
        require(session.phase == .idle && session.identity == nil, "Explicit clear is terminal")
        print("PASS: production MusicPreviewController + fake transport — Home focus, canonical context, pause/resume position, cancellation/stale callbacks, failure retry at 12s, new provider/source at 0s, retry completion after root/background exit, foreground gate, A→B→A, URL credentials and terminal end/clear. No AVPlayer, streams, SDK or native lifecycle acceptance.")
    }

    private static func require(_ value: Bool, _ message: String) {
        if !value { fatalError(message) }
    }
    private static func track(_ id: Int, artist: String, spotify: String?, url: String? = "https://example.invalid/preview.m4a") -> Track {
        Track(trackId: id, artistId: 7, spotifyArtistID: "artist-provider-id", spotifyTrackID: spotify,
            artistName: artist, trackName: "Song \(id)", collectionName: nil, artworkUrl100: nil,
            previewUrl: url, externalURL: nil, wrapperType: nil, releaseDate: nil)
    }
}
