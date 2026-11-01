import Foundation

private enum MusicFixtureError: Error { case unavailable }

/// Intentionally ignores task cancellation, like a transport whose late callback
/// cannot be withdrawn. The production owner must reject the stale completion.
private final class ControlledMusicService: MusicServicing, @unchecked Sendable {
    private struct Request {
        let artist: String
        var continuation: CheckedContinuation<[Track], Error>?
    }
    private let lock = NSLock()
    private var requests: [Request] = []
    var isConnected: Bool { true }
    var debugConfigurationDescription: String { "Controlled memory-only transport" }
    var lastAuthorizationURLString: String? { nil }
    var artists: [String] { lock.withLock { requests.map(\.artist) } }
    var pendingCount: Int { lock.withLock { requests.filter { $0.continuation != nil }.count } }
    func connect() async throws { fatalError("Authorization is outside these state checks") }
    func disconnect() { fatalError("Disconnect is outside these state checks") }
    func fetchTracks(for artist: String) async throws -> [Track] {
        try await withCheckedThrowingContinuation { continuation in
            lock.withLock { requests.append(Request(artist: artist, continuation: continuation)) }
        }
    }
    func finish(_ index: Int, _ result: Result<[Track], Error>) {
        let continuation = lock.withLock {
            precondition(requests.indices.contains(index), "Unknown fixture request")
            guard let value = requests[index].continuation else { preconditionFailure("Request finished twice") }
            requests[index].continuation = nil
            return value
        }
        continuation.resume(with: result)
    }
}

private enum MusicDestination: Equatable {
    case artist(String)
    case video(String)
}

@main
private struct MusicReferenceStateChecks {
    @MainActor static func main() async {
        await staleArtistCompletions()
        await cancelledCompletionsKeepNewRequestBusy()
        await retryAfterFailure()
        await presentationAndSearchKeepLoadedCatalog()
        print("PASS: production iOS MusicViewModel/Track, queued presentation and artist search. Memory transport only; no Firebase, Spotify, native rendering or gestures verified.")
    }

    @MainActor private static func waitForRequests(_ service: ControlledMusicService, _ count: Int) async {
        for _ in 0..<20_000 {
            if service.artists.count >= count { return }
            await Task.yield()
        }
        preconditionFailure("Music request did not reach the controlled transport")
    }

    private static func track(_ id: Int, artist: String) -> Track {
        Track(trackId: id, artistId: id, spotifyArtistID: "artist-\(artist)", spotifyTrackID: "track-\(id)",
            artistName: artist, trackName: "Release \(id)", collectionName: "Catalog \(artist)",
            artworkUrl100: nil, previewUrl: nil, externalURL: nil, wrapperType: "track", releaseDate: nil)
    }

    @MainActor private static func staleArtistCompletions() async {
        let service = ControlledMusicService()
        let model = MusicViewModel(musicService: service)
        let firstA = Task { await model.fetchTracks(for: "A") }
        await waitForRequests(service, 1)
        let oldB = Task { await model.fetchTracks(for: "B") }
        await waitForRequests(service, 2)
        let currentA = Task { await model.fetchTracks(for: "A") }
        await waitForRequests(service, 3)
        precondition(service.artists == ["A", "B", "A"] && model.isLoadingTracks && model.tracks.isEmpty)

        service.finish(0, .success([track(1, artist: "A")]))
        await firstA.value
        precondition(model.tracks.isEmpty && model.isLoadingTracks && !model.showToast,
            "Late first-A success must not populate or end the newer A request")
        service.finish(1, .failure(MusicFixtureError.unavailable))
        await oldB.value
        precondition(model.tracks.isEmpty && model.isLoadingTracks && !model.showToast,
            "Late B failure must not clear the newer request's busy state or show a stale toast")
        service.finish(2, .success([track(3, artist: "A")]))
        await currentA.value
        precondition(model.tracks.map(\.trackId) == [3] && !model.isLoadingTracks && model.toastStyle == .success)

        model.showToast = false
        let failingOldA = Task { await model.fetchTracks(for: "A") }
        await waitForRequests(service, 4)
        let succeedingOldB = Task { await model.fetchTracks(for: "B") }
        await waitForRequests(service, 5)
        let newestA = Task { await model.fetchTracks(for: "A") }
        await waitForRequests(service, 6)
        service.finish(5, .success([track(6, artist: "A")]))
        await newestA.value
        let settledMessage = model.toastMessage
        model.showToast = false
        service.finish(4, .success([track(5, artist: "B")]))
        await succeedingOldB.value
        service.finish(3, .failure(MusicFixtureError.unavailable))
        await failingOldA.value
        precondition(model.tracks.map(\.trackId) == [6] && !model.isLoadingTracks && !model.showToast &&
            model.toastStyle == .success && model.toastMessage == settledMessage,
            "Late A failure/B success must not replace the settled newer A catalog or its status")
        precondition(service.pendingCount == 0)
        print("PASS: A→B→A late success/failure before and after current completion")
    }

    @MainActor private static func cancelledCompletionsKeepNewRequestBusy() async {
        for returnsFailure in [false, true] {
            let service = ControlledMusicService()
            let model = MusicViewModel(musicService: service)
            let cancelled = Task { await model.fetchTracks(for: "A") }
            await waitForRequests(service, 1)
            cancelled.cancel()
            let current = Task { await model.fetchTracks(for: "B") }
            await waitForRequests(service, 2)
            service.finish(0, returnsFailure ? .failure(MusicFixtureError.unavailable) : .success([track(10, artist: "A")]))
            await cancelled.value
            precondition(model.isLoadingTracks && model.tracks.isEmpty && !model.showToast,
                "Cancelled completion must not end a newer request or publish results/errors")
            service.finish(1, .success([track(11, artist: "B")]))
            await current.value
            precondition(!model.isLoadingTracks && model.tracks.map(\.trackId) == [11] && service.pendingCount == 0)
        }

        let service = ControlledMusicService()
        let model = MusicViewModel(musicService: service)
        let cancelled = Task { await model.fetchTracks(for: "A") }
        await waitForRequests(service, 1)
        cancelled.cancel()
        service.finish(0, .success([track(12, artist: "A")]))
        await cancelled.value
        precondition(!model.isLoadingTracks && model.tracks.isEmpty && !model.showToast && service.pendingCount == 0,
            "Current cancellation must release only its own busy state and reject its transport result")
        print("PASS: cancelled late success/failure cannot change newer busy; current cancellation releases its own busy")
    }

    @MainActor private static func retryAfterFailure() async {
        let service = ControlledMusicService()
        let model = MusicViewModel(musicService: service)
        let failure = Task { await model.fetchTracks(for: "A") }
        await waitForRequests(service, 1)
        service.finish(0, .failure(MusicFixtureError.unavailable))
        await failure.value
        precondition(!model.isLoadingTracks && model.tracks.isEmpty && model.showToast && model.toastStyle == .error)
        model.showToast = false
        let retry = Task { await model.fetchTracks(for: "A") }
        await waitForRequests(service, 2)
        precondition(model.isLoadingTracks && model.tracks.isEmpty)
        service.finish(1, .success([track(21, artist: "A")]))
        await retry.value
        precondition(model.tracks.map(\.trackId) == [21] && !model.isLoadingTracks && model.toastStyle == .success &&
            service.artists == ["A", "A"] && service.pendingCount == 0)
        print("PASS: current failure remains distinct from success; same-artist retry recovers")
    }

    @MainActor private static func presentationAndSearchKeepLoadedCatalog() async {
        let service = ControlledMusicService()
        let model = MusicViewModel(musicService: service)
        let load = Task { await model.fetchTracks(for: "JANNO") }
        await waitForRequests(service, 1)
        service.finish(0, .success([track(31, artist: "JANNO"), track(32, artist: "JANNO")]))
        await load.value
        let loadedIDs = model.tracks.map(\.trackId)
        let loadedMessage = model.toastMessage

        var presentation = SkydownQueuedPresentation<MusicDestination>()
        presentation.request(.artist("zweizwei-janno"))
        precondition(presentation.activeItem == .artist("zweizwei-janno"))
        presentation.request(.video("catalog-video-31"))
        precondition(presentation.activeItem == nil, "Queued video must wait for artist dismissal")
        presentation.request(.video("catalog-video-31"))
        presentation.updatePresentedItem(nil)
        precondition(presentation.activeItem == .video("catalog-video-31"))
        presentation.updatePresentedItem(nil)
        precondition(presentation.activeItem == nil, "Duplicate queued video must not reopen after dismissal")
        presentation.request(.artist("zweizwei-janno"))
        presentation.updatePresentedItem(nil)
        precondition(presentation.activeItem == nil)

        let artists = ["JANNO", "MAVE040", "Beyoncé", "Yang D. Nash"]
        precondition(MusicArtistSearch.filter(artists, query: "  ") == artists)
        precondition(MusicArtistSearch.filter(artists, query: "a") == ["JANNO", "MAVE040", "Yang D. Nash"])
        precondition(MusicArtistSearch.filter(artists, query: "  BEYONCE ") == ["Beyoncé"])
        precondition(MusicArtistSearch.filter(artists, query: "Yang  D.") == ["Yang D. Nash"])
        precondition(MusicArtistSearch.filter(artists, query: "mave") == ["MAVE040"])
        precondition(MusicArtistSearch.filter(artists, query: "no linked artist").isEmpty)
        precondition(MusicArtistSearch.filter(["MAVE040", "MAVE"], query: "MAVE") == ["MAVE040", "MAVE"],
            "Search must return the actual input identities, not normalize them to a replacement artist")
        precondition(model.tracks.map(\.trackId) == loadedIDs && !model.isLoadingTracks &&
            model.toastMessage == loadedMessage && service.artists == ["JANNO"] && service.pendingCount == 0,
            "Queue/search operations must leave the loaded catalog unchanged and issue no transport request")
        print("PASS: real queue Artist→Video/dismiss/deduplication + search normalization/empty result preserve the loaded owner; no UI lifecycle simulated")
    }
}
