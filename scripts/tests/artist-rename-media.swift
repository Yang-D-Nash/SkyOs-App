import Foundation

// Transport/presentation DTO seams only. Actual owners/resolver/catalog are compiled below.
protocol MusicServicing {
    var isConnected: Bool { get }
    var debugConfigurationDescription: String { get }
    var lastAuthorizationURLString: String? { get }
    func connect() async throws
    func disconnect()
    func fetchTracks(for artist: String) async throws -> [Track]
}
enum ToastStyle { case info, success, error }
private enum RenameFixtureError: Error { case unavailable }
class RenameMemoryMusic: MusicServicing {
    var isConnected = false
    var debugConfigurationDescription = "memory only"
    var lastAuthorizationURLString: String? { nil }
    var requests: [String] = []
    func connect() async throws { fatalError("No provider authorization in these checks") }
    func disconnect() { fatalError("No provider token changes in these checks") }
    func fetchTracks(for artist: String) async throws -> [Track] { requests.append(artist); return [] }
}
final class SpotifyMusicService: RenameMemoryMusic {
    override init() { fatalError("Default provider construction is forbidden") }
}
/// Deliberately ignores task cancellation: production owners must reject stale completions.
private final class DeferredRenameMusic: RenameMemoryMusic {
    var pending: [CheckedContinuation<[Track], Error>] = []
    override func fetchTracks(for artist: String) async throws -> [Track] {
        requests.append(artist)
        return try await withCheckedThrowingContinuation { pending.append($0) }
    }
    @MainActor func waitForRequests(_ count: Int) async {
        for _ in 0..<1000 {
            if pending.count >= count { return }
            await Task.yield()
        }
        preconditionFailure("Memory request did not start")
    }
    func finish(_ index: Int, _ result: Result<[Track], Error>) { pending[index].resume(with: result) }
}
private final class RenameMemoryVideos: NoNetworkCatalogService {
    typealias Callback = @MainActor (Result<[SkydownVideoHubItem], Error>) -> Void
    var callbacks: [Callback] = []
    var stops = 0
    override func observeVideos(isAdmin: Bool, _ onChange: @escaping Callback) -> () -> Void {
        precondition(!isAdmin)
        callbacks.append(onChange)
        return { [weak self] in self?.stops += 1 }
    }
    @MainActor func emit(_ index: Int, _ result: Result<[SkydownVideoHubItem], Error>) { callbacks[index](result) }
}

@main
private struct ArtistRenameMediaChecks {
    private static func page(_ original: String, renamed: String, history: [String]) -> ArtistPage {
        var page = ArtistPage.draft(brand: .zweizwei, artistName: original)
        page.artistName = renamed; page.catalogArtistNames = history; page.isPlaceholder = false
        return page
    }
    private static func clip(_ id: String, credit: String?, title: String = "Release", publicVideo: Bool = true) -> SkydownVideoHubItem {
        .init(id: id, title: title, projectName: "Fixture", notes: "", isPublic: publicVideo, createdAt: .distantPast,
              catalogMetadata: .init(channel: "Fixture", format: "videos", category: "music",
                                     artists: credit.map { [$0] } ?? [], songTitle: "Release", songID: "release"))
    }
    @MainActor static func main() async {
        let renamed = page("JANNO", renamed: "Horizon", history: ["JANNO", "Horizon"])
        for credit in ["JANNO", "Horizon", "janno"] {
            precondition(ArtistPageCatalogResolver.matchingPageID(credit: credit, pages: [renamed]) == renamed.id)
        }
        precondition(ArtistPageCatalogResolver.providerLookup(for: renamed, pages: [renamed]) == "JANNO")
        precondition(ArtistPageCatalogResolver.orderedNames(pages: [renamed], seeds: ["JANNO"]) == ["Horizon"])
        let custom = page("Underground", renamed: "New World", history: ["Underground", "New World"])
        precondition(ArtistVideoCatalog.artistPageID(for: "Underground", pages: [custom]) == custom.id)
        let legacy = page("Mave", renamed: "MAVE040", history: [])
        let legacySongs = ArtistVideoCatalog.songs(for: legacy.id,
            artistNames: ArtistPageCatalogResolver.acceptedNames(for: legacy, pages: [legacy]), in: [clip("legacy", credit: "MAVE040")])
        precondition(legacySongs.flatMap(\.videos).map(\.id) == ["legacy"], "A real legacy document ID must retain its videos")

        let canonical = page("JANNO", renamed: "JANNO", history: ["JANNO"])
        let overlap = page("Other", renamed: "Other World", history: ["Other", "JANNO", "Other World"])
        let ambiguous = [canonical, overlap]
        precondition(ArtistPageCatalogResolver.matchingPageID(credit: "JANNO", pages: ambiguous) == nil)
        precondition(ArtistVideoCatalog.artistPageID(for: "JANNO", pages: ambiguous) == nil)
        let forbidden = ArtistPageCatalogResolver.acceptedNames(for: canonical, pages: ambiguous)
        precondition(forbidden.isEmpty)
        precondition(ArtistVideoCatalog.songs(for: canonical.id, artistNames: forbidden, in: [clip("must-hide", credit: "JANNO")]).isEmpty)
        precondition(ArtistPageCatalogResolver.providerLookup(for: canonical, pages: ambiguous) == nil)
        let twins = [page("First", renamed: "Twin", history: ["First", "Twin"]),
                     page("Second", renamed: "Twin", history: ["Second", "Twin"])]
        precondition(ArtistPageCatalogResolver.orderedNames(pages: twins, seeds: []).isEmpty, "An ambiguous display name is never selectable")
        precondition(ArtistPageCatalogResolver.matchingPageID(credit: "JANNO & Other", pages: ambiguous) == nil, "No substring artist inference")

        let accepted = ArtistPageCatalogResolver.acceptedNames(for: custom, pages: [custom])
        let clips = [clip("explicit-old", credit: "Underground"), clip("explicit-new", credit: "New World"),
                     clip("literal-old", credit: nil, title: "Underground — Release"),
                     clip("literal-new", credit: nil, title: "New World — Release"),
                     clip("not-a-token", credit: nil, title: "NotUnderground — Release"),
                     clip("explicit-other", credit: "Someone else", title: "Underground — Release"),
                     clip("private", credit: "Underground", publicVideo: false)]
        let visible = ArtistVideoCatalog.songs(for: custom.id, artistNames: accepted, in: clips).flatMap(\.videos).map(\.id)
        precondition(Set(visible) == ["explicit-old", "explicit-new", "literal-old", "literal-new"])
        precondition(ArtistVideoCatalog.videos(matchingTrackTitle: "Different release", in:
            ArtistVideoCatalog.songs(for: custom.id, artistNames: accepted, in: clips)).isEmpty)

        let service = RenameMemoryVideos()
        let owner = ArtistVideoCatalogViewModel(service: service)
        owner.load(artistPageID: custom.id, artistNames: accepted)
        service.emit(0, .success(clips))
        precondition(Set(owner.songs.flatMap(\.videos).map(\.id)) == Set(visible))
        owner.load(artistPageID: custom.id, artistNames: accepted + ["Later Name"])
        precondition(service.callbacks.count == 1 && service.stops == 0, "A rename remaps retained media without another observer")
        service.emit(0, .failure(RenameFixtureError.unavailable))
        owner.retry(artistPageID: custom.id)
        precondition(service.callbacks.count == 2 && service.stops == 1)
        service.emit(0, .success(clips))
        precondition(owner.isLoading && owner.songs.isEmpty)
        service.emit(1, .success(clips))
        precondition(Set(owner.songs.flatMap(\.videos).map(\.id)) == Set(visible), "Retry must retain alias matching")
        owner.load(artistPageID: canonical.id, artistNames: [])
        service.emit(1, .success([clip("blocked", credit: "JANNO")]))
        precondition(owner.songs.isEmpty, "An intentional empty identity never restores hardcoded credit matching")
        owner.cancel()

        let snapshotService = RenameMemoryVideos()
        let snapshotOwner = ArtistVideoCatalogViewModel(service: snapshotService, snapshotOnly: true)
        let snapshot = ArtistVideoCatalogSnapshot(videos: clips + [
            SkydownVideoHubItem(id: "not-playable", title: "Unknown", projectName: "", notes: "", isPublic: true,
                createdAt: .distantPast, catalogMetadata: .init(artists: ["Underground"]), fixturePlayable: false)
        ], loading: false, failed: false, revision: 1)
        precondition(!snapshot.videos.contains { $0.id == "private" || $0.id == "not-playable" })
        snapshotOwner.receiveSnapshot(snapshot, artistPageID: custom.id, artistNames: accepted)
        precondition(Set(snapshotOwner.songs.flatMap(\.videos).map(\.id)) == Set(visible))
        precondition(snapshotService.callbacks.isEmpty, "The video handoff must not start a second observer")
        snapshotOwner.receiveSnapshot(.init(videos: clips, loading: true, failed: false, revision: 1),
            artistPageID: custom.id, artistNames: accepted)
        precondition(snapshotOwner.isLoading && !snapshotOwner.failed)
        snapshotOwner.receiveSnapshot(.init(videos: clips, loading: false, failed: true, revision: 2),
            artistPageID: custom.id, artistNames: accepted)
        precondition(snapshotOwner.failed && snapshotOwner.songs.isEmpty)
        snapshotOwner.receiveSnapshot(.init(videos: [], loading: false, failed: false, revision: 3),
            artistPageID: custom.id, artistNames: accepted)
        precondition(!snapshotOwner.failed && !snapshotOwner.isLoading && snapshotOwner.songs.isEmpty)
        snapshotOwner.load(artistPageID: custom.id)
        precondition(snapshotService.callbacks.isEmpty, "A mistaken load in snapshot-only mode must also fail closed without IO")
        let noDefaultService = ArtistVideoCatalogViewModel(snapshotOnly: true)
        noDefaultService.receiveSnapshot(snapshot, artistPageID: custom.id, artistNames: accepted)
        precondition(Set(noDefaultService.songs.flatMap(\.videos).map(\.id)) == Set(visible),
            "Snapshot mode must not even construct the forbidden default SDK service")
        print("PASS: actual snapshot-only catalog owner reuses loaded public/playable values and cannot construct an observer")

        let music = RenameMemoryMusic()
        let catalog = MusicViewModel(musicService: music)
        await catalog.fetchTracks(for: "")
        precondition(music.requests.isEmpty, "Ambiguous/empty lookup must never call a provider")
        let lookup = ArtistPageCatalogResolver.providerLookup(for: renamed, pages: [renamed])!
        await catalog.fetchTracks(for: lookup)
        let profile = ArtistPageTracksViewModel(service: music)
        await profile.loadTracks(for: lookup)
        precondition(music.requests == ["JANNO", "JANNO"], "Display rename never becomes a new provider search")
        await staleTrackCompletions()
        print("PASS: production artist resolver/catalog/media owners; stable ID, aliases, ambiguity, literal credits, retry, one observer, original provider lookup. No native UI, SDK/Rules or provider verification.")
    }

    @MainActor private static func staleTrackCompletions() async {
        let service = DeferredRenameMusic()
        let profile = ArtistPageTracksViewModel(service: service)
        let oldProfile = Task { await profile.loadTracks(for: "JANNO") }
        await service.waitForRequests(1)
        let newProfile = Task { await profile.loadTracks(for: "JANNO") }
        await service.waitForRequests(2)
        service.finish(1, .success([track(20)]))
        await newProfile.value
        service.finish(0, .failure(RenameFixtureError.unavailable))
        await oldProfile.value
        precondition(profile.tracks.map(\.trackId) == [20] && profile.errorMessage == nil && !profile.isLoading,
            "An old same-lookup failure must not replace the newer artist profile result")

        let delayed = DeferredRenameMusic()
        let catalog = MusicViewModel(musicService: delayed)
        let first = Task { await catalog.fetchTracks(for: "JANNO") }
        await delayed.waitForRequests(1)
        let second = Task { await catalog.fetchTracks(for: "Other") }
        await delayed.waitForRequests(2)
        let current = Task { await catalog.fetchTracks(for: "JANNO") }
        await delayed.waitForRequests(3)
        delayed.finish(2, .success([track(30)]))
        await current.value
        delayed.finish(0, .success([track(10)]))
        delayed.finish(1, .failure(RenameFixtureError.unavailable))
        await first.value
        await second.value
        precondition(catalog.tracks.map(\.trackId) == [30] && catalog.toastStyle == .success && !catalog.isLoadingTracks,
            "A→B→A must keep the newest songs and feedback, not a late old success or failure")
        print("PASS: actual Swift track owners reject late same-lookup failure and A→B→A success/failure; memory only")
    }

    private static func track(_ id: Int) -> Track {
        .init(trackId: id, artistId: 1, spotifyArtistID: nil, spotifyTrackID: nil, artistName: "JANNO",
              trackName: "Fixture \(id)", collectionName: nil, artworkUrl100: nil, previewUrl: nil,
              externalURL: nil, wrapperType: nil, releaseDate: nil)
    }
}
