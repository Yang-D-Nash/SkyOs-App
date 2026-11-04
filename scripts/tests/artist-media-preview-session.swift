import Combine
import Foundation

// The production service's default adapter is forbidden. Every check injects memory transport.
@MainActor final class AudioPlayerManager: MusicPreviewPlaybackAdapter {
    var onEvent: ((MusicPreviewEvent, UInt64) -> Void)?
    var position: TimeInterval { fatalError("Native playback forbidden") }
    func retains(url: URL) -> Bool { fatalError("Native playback forbidden") }
    init() { fatalError("Default native adapter must never initialize in these checks") }
    func play(url: URL, generation: UInt64, startPosition: TimeInterval) { fatalError("Native playback forbidden") }
    func resume(generation: UInt64) { fatalError("Native playback forbidden") }
    func pause() { fatalError("Native playback forbidden") }
    func clear() { fatalError("Native playback forbidden") }
}

// Identity formatting is a fixture, not a test of the production artist-name parser.
func canonicalZweizweiArtistName(_ value: String) -> String { value.trimmingCharacters(in: .whitespacesAndNewlines) }
func musicArtistKey(_ value: String) -> String { value.lowercased().filter { $0.isLetter || $0.isNumber } }

@MainActor private final class MemoryPreviewAdapter: MusicPreviewPlaybackAdapter {
    struct Load { let url: URL; let generation: UInt64; let position: TimeInterval }
    var onEvent: ((MusicPreviewEvent, UInt64) -> Void)?
    var position: TimeInterval = 0
    var loads: [Load] = []
    var resumes: [UInt64] = []
    var pauses = 0
    var clears = 0
    private var retainedURL: URL?
    func retains(url: URL) -> Bool { retainedURL == url }
    func play(url: URL, generation: UInt64, startPosition: TimeInterval) {
        retainedURL = url
        loads.append(.init(url: url, generation: generation, position: startPosition)); position = startPosition
    }
    func resume(generation: UInt64) { resumes.append(generation) }
    func pause() { pauses += 1 }
    func clear() { clears += 1; position = 0; retainedURL = nil }
    func emit(_ event: MusicPreviewEvent, generation: UInt64) { onEvent?(event, generation) }
}

@main @MainActor struct ArtistMediaPreviewSessionChecks {
    private static var assertions = 0
    private static func expect(_ value: @autoclosure () -> Bool, _ message: String) {
        precondition(value(), message); assertions += 1
    }
    private static func track(_ id: Int, artist: String = "JANNO") -> Track {
        Track(trackId: id, artistId: id, spotifyArtistID: nil, spotifyTrackID: nil,
            artistName: artist, trackName: "Memory work \(id)", collectionName: nil,
            artworkUrl100: nil, previewUrl: "https://example.invalid/preview-\(id).m4a", externalURL: nil,
            wrapperType: "track", releaseDate: nil)
    }
    private static func drainMainQueue() async {
        await withCheckedContinuation { continuation in
            DispatchQueue.main.async { continuation.resume() }
        }
    }

    private static func presentationAndLateEvents() {
        let adapter = MemoryPreviewAdapter(), first = track(1), second = track(2, artist: "Adnan")
        let service = MusicPreviewSession(adapter: adapter)
        service.playPreview(for: first)
        expect(adapter.loads.isEmpty && adapter.resumes.isEmpty && service.selectedTrack == nil,
            "A hidden root without a presentation grant cannot start playback")
        service.beginArtistPresentation(id: "A")
        expect(adapter.loads.isEmpty && adapter.resumes.isEmpty && service.phase == .idle,
            "Opening an artist is permission for an explicit tap, not an autoplay event")
        service.playPreview(for: first)
        expect(adapter.loads.count == 1 && service.isLoading && service.selectedTrack?.trackId == 1,
            "The real service must forward an explicitly requested preview")
        let firstGeneration = adapter.loads[0].generation
        adapter.emit(.playing, generation: firstGeneration)
        expect(service.isPlaying, "Only the current adapter generation confirms playback")
        service.beginArtistPresentation(id: "B")
        service.playPreview(for: second)
        let secondGeneration = adapter.loads[1].generation
        adapter.emit(.playing, generation: secondGeneration)
        let pausesBeforeStaleEnd = adapter.pauses
        service.endArtistPresentation(id: "A")
        expect(service.isPlaying && adapter.pauses == pausesBeforeStaleEnd && service.selectedTrack?.trackId == 2,
            "A stale A dismissal cannot revoke the replacement B presentation")
        service.endArtistPresentation(id: "B")
        expect(service.isPaused && adapter.pauses == pausesBeforeStaleEnd + 1,
            "Closing the current artist pauses when the media root remains hidden")
        let clearsBeforeLateEvents = adapter.clears
        adapter.emit(.playing, generation: firstGeneration)
        adapter.emit(.playing, generation: secondGeneration)
        adapter.emit(.ended, generation: secondGeneration)
        expect(service.isPaused && service.selectedTrack?.trackId == 2 && adapter.clears == clearsBeforeLateEvents,
            "Late playing/ended events cannot revive or clear the retained work")
        service.playPreview(for: second)
        expect(adapter.loads.count == 2 && adapter.resumes.isEmpty && service.isPaused,
            "A closed grant cannot resume the retained work while the root is hidden")
        print("PASS actual MusicPreviewSession: hidden root, explicit artist play, replacement grant, stale dismissal and late adapter events")
    }

    private static func foregroundAndExplicitReentry() {
        let adapter = MemoryPreviewAdapter(), work = track(3)
        let service = MusicPreviewSession(adapter: adapter)
        service.setMediaRootVisible(true)
        expect(adapter.loads.isEmpty && adapter.resumes.isEmpty, "Visible root alone never starts audio")
        service.playPreview(for: work)
        adapter.emit(.playing, generation: adapter.loads[0].generation)
        service.setAppActive(false)
        expect(service.isPaused && adapter.pauses == 1, "Backgrounding pauses the actual session")
        service.setAppActive(true)
        expect(service.isPaused && adapter.loads.count == 1 && adapter.resumes.isEmpty,
            "Foregrounding never resumes audio automatically")
        service.setMediaRootVisible(false)
        service.beginArtistPresentation(id: "fresh")
        expect(service.isPaused && adapter.resumes.isEmpty, "A fresh artist grant alone must not resume a paused work")
        service.playPreview(for: work)
        expect(adapter.loads.count == 1 && adapter.resumes.count == 1 && service.isLoading,
            "An explicit artist tap may resume the same loaded work")
        let resumedGeneration = adapter.resumes[0]
        adapter.emit(.playing, generation: resumedGeneration)
        service.setAppActive(false)
        adapter.emit(.waiting, generation: resumedGeneration)
        service.setAppActive(true)
        expect(service.isPaused && adapter.resumes.count == 1 && adapter.pauses == 2,
            "An active presentation does not bypass background pause or trigger foreground autoplay")
        print("PASS actual MusicPreviewSession: root visibility, background/foreground and explicit re-entry")
    }

    private static func actualAccountPublisherLifetime() async {
        let adapter = MemoryPreviewAdapter(), first = track(4), second = track(5, artist: "Adnan")
        let service = MusicPreviewSession(adapter: adapter)
        let accounts = CurrentValueSubject<String?, Never>("A")
        service.bindAccounts(accounts.eraseToAnyPublisher())
        await drainMainQueue()
        service.beginArtistPresentation(id: "account-A-old")
        service.playPreview(for: first)
        let oldGeneration = adapter.loads[0].generation
        adapter.emit(.playing, generation: oldGeneration)
        let clearsBeforeSwitch = adapter.clears
        accounts.send("B"); accounts.send("A")
        await drainMainQueue()
        expect(service.selectedTrack == nil && service.phase == .idle && adapter.clears == clearsBeforeSwitch + 2,
            "The actual Combine account subscription must process A→B→A, clearing both old lifetimes")
        adapter.emit(.playing, generation: oldGeneration)
        adapter.emit(.ended, generation: oldGeneration)
        expect(service.selectedTrack == nil && service.phase == .idle,
            "Old-account callbacks cannot restore a private selection")
        let loadsBeforeUngrantedTap = adapter.loads.count
        service.playPreview(for: second)
        expect(adapter.loads.count == loadsBeforeUngrantedTap && service.selectedTrack == nil,
            "A→B→A must clear the previous artist permission as well as the track")
        service.beginArtistPresentation(id: "account-A-new")
        expect(adapter.loads.count == loadsBeforeUngrantedTap, "A new account-scoped grant does not autoplay")
        service.playPreview(for: second)
        let freshGeneration = adapter.loads.last!.generation
        adapter.emit(.playing, generation: freshGeneration)
        let beforeDuplicate = (adapter.clears, adapter.pauses)
        accounts.send("A")
        await drainMainQueue()
        expect(service.isPlaying && adapter.clears == beforeDuplicate.0 && adapter.pauses == beforeDuplicate.1,
            "A duplicate account value must not revoke a valid new presentation")
        service.endArtistPresentation(id: "account-A-old")
        expect(service.isPlaying, "A late dismissal from the previous account presentation cannot revoke the new grant")
        accounts.send(nil)
        await drainMainQueue()
        expect(service.selectedTrack == nil && service.phase == .idle, "Sign-out clears the actual service selection")
        service.playPreview(for: first)
        expect(service.selectedTrack == nil && adapter.loads.count == loadsBeforeUngrantedTap + 1,
            "Sign-out also revokes the artist grant without a root override")
        print("PASS actual MusicPreviewSession: Combine A→B→A, duplicate account values, sign-out and stale callbacks")
    }

    private static func replacedPublisherCannotResetCurrentSession() async {
        let adapter = MemoryPreviewAdapter(), work = track(6)
        let service = MusicPreviewSession(adapter: adapter)
        let oldAccounts = PassthroughSubject<String?, Never>()
        service.bindAccounts(oldAccounts.eraseToAnyPublisher())
        oldAccounts.send("A"); await drainMainQueue()
        let currentAccounts = CurrentValueSubject<String?, Never>("B")
        service.bindAccounts(currentAccounts.eraseToAnyPublisher())
        await drainMainQueue()
        service.beginArtistPresentation(id: "current-publisher")
        service.playPreview(for: work)
        adapter.emit(.playing, generation: adapter.loads[0].generation)
        let clears = adapter.clears
        oldAccounts.send("stale-account"); await drainMainQueue()
        expect(service.isPlaying && service.selectedTrack?.trackId == 6 && adapter.clears == clears,
            "Replacing bindAccounts cancels the old publisher subscription")
        print("PASS actual MusicPreviewSession: retired publisher has no effect")
    }

    static func main() async {
        presentationAndLateEvents()
        foregroundAndExplicitReentry()
        await actualAccountPublisherLifetime()
        await replacedPublisherCannotResetCurrentSession()
        print("Artist media preview service: 4 memory-only integration scenarios, \(assertions) assertions passed. Real session/controller/gate; fake transport and artist-name formatting; no SDK, AVPlayer, network, model or installation.")
    }
}
