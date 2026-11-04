import Foundation

private enum ReadinessFixtureError: Error { case unavailable }

/// Continuations intentionally ignore cancellation: the actual model must reject stale results.
private final class ControlledReadinessService: MusicServicing, @unchecked Sendable {
    private struct Request {
        let artist: String
        var continuation: CheckedContinuation<[Track], Error>?
    }
    private struct CountWaiter {
        let count: Int
        let continuation: CheckedContinuation<Void, Never>
    }
    private let lock = NSLock()
    private var requests: [Request] = []
    private var waiters: [CountWaiter] = []
    var requestedArtists: [String] { lock.withLock { requests.map(\.artist) } }
    var isConnected: Bool { false }
    var debugConfigurationDescription: String { "Controlled memory only" }
    var lastAuthorizationURLString: String? { nil }
    func connect() async throws { fatalError("No provider authorization is allowed") }
    func disconnect() { fatalError("No provider disconnect is allowed") }

    func fetchTracks(for artist: String) async throws -> [Track] {
        try await withCheckedThrowingContinuation { continuation in
            let ready: [CheckedContinuation<Void, Never>] = lock.withLock {
                requests.append(Request(artist: artist, continuation: continuation))
                let ready = waiters.filter { requests.count >= $0.count }.map(\.continuation)
                waiters.removeAll { requests.count >= $0.count }
                return ready
            }
            ready.forEach { $0.resume() }
        }
    }

    func waitForRequests(_ count: Int) async {
        await withCheckedContinuation { continuation in
            let ready = lock.withLock {
                if requests.count >= count { return true }
                waiters.append(CountWaiter(count: count, continuation: continuation))
                return false
            }
            if ready { continuation.resume() }
        }
    }

    func complete(_ index: Int, _ result: Result<[Track], Error>) {
        let continuation: CheckedContinuation<[Track], Error> = lock.withLock {
            precondition(requests.indices.contains(index), "Unknown memory request")
            guard let continuation = requests[index].continuation else {
                preconditionFailure("A service result may complete once only")
            }
            requests[index].continuation = nil
            return continuation
        }
        continuation.resume(with: result)
    }
}

@main @MainActor private struct ArtistTrackReadinessChecks {
    private static var assertions = 0
    private static var scenarios = 0
    private static func check(_ value: @autoclosure () -> Bool, _ message: String) {
        precondition(value(), message)
        assertions += 1
    }

    static func main() async {
        await initialPendingAndSettledEmpty()
        await failureAndExplicitRetry()
        await whitespaceEmptyHasNoTransport()
        await canceledCurrentLateSuccessDoesNotSettle()
        await fastArtistABADoesNotAcceptOldCompletions()
        await sameArtistOldCompletionCannotEraseCurrentFailure()
        print("PASS: actual ArtistPageTracksViewModel, \(scenarios) readiness scenarios / \(assertions) assertions. Continuation-only memory transport; no URLs, provider calls, database, accounts, players or UI execution.")
    }

    private static func track(_ id: Int, _ artist: String) -> Track {
        Track(trackId: id, artistId: 1, spotifyArtistID: nil, spotifyTrackID: nil,
            artistName: artist, trackName: "Memory song \(id)", collectionName: nil,
            artworkUrl100: nil, previewUrl: nil, externalURL: nil, wrapperType: nil, releaseDate: nil)
    }

    private static func initialPendingAndSettledEmpty() async {
        scenarios += 1
        let service = ControlledReadinessService()
        let model = ArtistPageTracksViewModel(service: service)
        check(model.settledArtist == nil && !model.hasSettled(for: "Artist A"), "Initial empty tracks are not a settled empty catalog")
        check(model.tracks.isEmpty && model.errorMessage == nil && !model.isLoading, "Initial model has no fabricated load result")
        let request = Task { await model.loadTracks(for: "  Artist A \n") }
        await service.waitForRequests(1)
        check(service.requestedArtists == ["Artist A"], "The actual transport receives the trimmed artist")
        check(model.isLoading && model.settledArtist == nil, "Pending request does not claim readiness")
        check(!model.hasSettled(for: "Artist A") && !model.hasSettled(for: "Artist B"), "No artist settles while pending")
        service.complete(0, .success([]))
        await request.value
        check(!model.isLoading && model.tracks.isEmpty && model.errorMessage == nil, "Empty success releases busy without an error")
        check(model.settledArtist == "Artist A" && model.hasSettled(for: " Artist A \n"), "Current empty success is explicitly settled")
        check(!model.hasSettled(for: "Artist B"), "Readiness cannot transfer to a different artist")
    }

    private static func failureAndExplicitRetry() async {
        scenarios += 1
        let service = ControlledReadinessService()
        let model = ArtistPageTracksViewModel(service: service)
        let failed = Task { await model.loadTracks(for: "Artist A") }
        await service.waitForRequests(1)
        service.complete(0, .failure(ReadinessFixtureError.unavailable))
        await failed.value
        check(model.hasSettled(for: "Artist A") && !model.isLoading, "A current completed failure settles for error presentation")
        check(model.errorMessage != nil && model.tracks.isEmpty, "Settled failure is not successful empty data")
        let retry = Task { await model.loadTracks(for: "Artist A") }
        await service.waitForRequests(2)
        check(!model.hasSettled(for: "Artist A") && model.isLoading, "Explicit retry withdraws prior readiness")
        check(model.errorMessage == nil && model.tracks.isEmpty, "Retry clears the previous error while pending")
        service.complete(1, .success([track(2, "Artist A")]))
        await retry.value
        check(model.hasSettled(for: "Artist A") && !model.isLoading && model.errorMessage == nil, "Current retry success settles cleanly")
        check(model.tracks.map(\.trackId) == [2], "Only current retry results are published")
    }

    private static func whitespaceEmptyHasNoTransport() async {
        scenarios += 1
        let service = ControlledReadinessService()
        let model = ArtistPageTracksViewModel(service: service)
        await model.loadTracks(for: " \t\n ")
        check(service.requestedArtists.isEmpty, "Whitespace-empty identity makes no service request")
        check(model.settledArtist == "" && model.hasSettled(for: " \n"), "Whitespace-empty identity settles explicitly")
        check(!model.isLoading && model.tracks.isEmpty && model.errorMessage == nil, "Empty identity is locally completed, not failed")
        check(!model.hasSettled(for: "Artist A"), "Empty identity cannot authorize another artist's ready state")
    }

    private static func canceledCurrentLateSuccessDoesNotSettle() async {
        scenarios += 1
        let service = ControlledReadinessService()
        let model = ArtistPageTracksViewModel(service: service)
        let request = Task { await model.loadTracks(for: "Artist A") }
        await service.waitForRequests(1)
        request.cancel()
        service.complete(0, .success([track(3, "Artist A")]))
        await request.value
        check(!model.isLoading, "Canceled current request releases busy when its transport eventually completes")
        check(model.settledArtist == nil && !model.hasSettled(for: "Artist A"), "Cancellation cannot manufacture settled empty or loaded data")
        check(model.tracks.isEmpty && model.errorMessage == nil, "Canceled late success has no published result or fake error")
        let retry = Task { await model.loadTracks(for: "Artist A") }
        await service.waitForRequests(2)
        check(model.isLoading && model.settledArtist == nil, "Canceled request allows an explicit fresh retry")
        service.complete(1, .success([track(4, "Artist A")]))
        await retry.value
        check(model.hasSettled(for: "Artist A") && model.tracks.map(\.trackId) == [4], "Only the fresh uncanceled retry settles")
    }

    private static func fastArtistABADoesNotAcceptOldCompletions() async {
        scenarios += 1
        let service = ControlledReadinessService()
        let model = ArtistPageTracksViewModel(service: service)
        let oldA = Task { await model.loadTracks(for: "Artist A") }
        await service.waitForRequests(1)
        let oldB = Task { await model.loadTracks(for: "Artist B") }
        await service.waitForRequests(2)
        let currentA = Task { await model.loadTracks(for: "Artist A") }
        await service.waitForRequests(3)
        check(service.requestedArtists == ["Artist A", "Artist B", "Artist A"], "A→B→A sends separate actual requests")
        service.complete(0, .success([track(5, "Artist A")]))
        await oldA.value
        check(model.isLoading && model.settledArtist == nil, "Old same-name A completion cannot unlock current A")
        check(model.tracks.isEmpty && model.errorMessage == nil, "Old A result cannot replace current pending content")
        service.complete(1, .failure(ReadinessFixtureError.unavailable))
        await oldB.value
        check(model.isLoading && model.settledArtist == nil && model.errorMessage == nil, "Old B error cannot release busy or mark current A settled")
        service.complete(2, .failure(ReadinessFixtureError.unavailable))
        await currentA.value
        check(!model.isLoading && model.hasSettled(for: "Artist A") && !model.hasSettled(for: "Artist B"), "Only current A failure settles the current identity")
        check(model.errorMessage?.contains("Artist A") == true && model.tracks.isEmpty, "Current error remains associated with actual current artist")
    }

    private static func sameArtistOldCompletionCannotEraseCurrentFailure() async {
        scenarios += 1
        let service = ControlledReadinessService()
        let model = ArtistPageTracksViewModel(service: service)
        let old = Task { await model.loadTracks(for: "Artist A") }
        await service.waitForRequests(1)
        let current = Task { await model.loadTracks(for: "Artist A") }
        await service.waitForRequests(2)
        service.complete(1, .failure(ReadinessFixtureError.unavailable))
        await current.value
        let currentError = model.errorMessage
        check(currentError != nil && model.hasSettled(for: "Artist A"), "Current same-artist failure is complete before older response")
        service.complete(0, .success([track(6, "Artist A")]))
        await old.value
        check(model.errorMessage == currentError && model.tracks.isEmpty, "An older same-artist success cannot erase the current error")
        check(model.hasSettled(for: "Artist A") && !model.isLoading, "Older completion leaves current readiness and busy state intact")
    }
}
