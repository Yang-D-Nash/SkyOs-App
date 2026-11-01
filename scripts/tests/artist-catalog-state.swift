import Foundation
import Combine

private enum CatalogFixtureError: Error { case unavailable }

/// Keeps canceled callbacks deliberately callable, so the actual owner's
/// generation checks—not a cooperative fake listener—must reject stale results.
private final class ControlledCatalogService: NoNetworkCatalogService {
    typealias Callback = @MainActor (Result<[SkydownVideoHubItem], Error>) -> Void
    private(set) var callbacks: [Callback] = []
    private(set) var stops: [Int] = []
    private(set) var active: Set<Int> = []
    var synchronousResult: Result<[SkydownVideoHubItem], Error>?

    override func observeVideos(isAdmin: Bool, _ onChange: @escaping Callback) -> () -> Void {
        precondition(!isAdmin, "Catalog owner must observe public—not admin—videos")
        let index = callbacks.count
        callbacks.append(onChange)
        active.insert(index)
        if let synchronousResult {
            MainActor.assumeIsolated { onChange(synchronousResult) }
        }
        return { [weak self] in
            guard let self else { return }
            self.stops.append(index)
            self.active.remove(index)
        }
    }

    @MainActor func emit(_ index: Int, _ result: Result<[SkydownVideoHubItem], Error>) {
        callbacks[index](result)
    }
}

@main
private struct ArtistCatalogStateChecks {
    private static let janno = "zweizwei-janno"
    private static let adnan = "zweizwei-adnan"

    @MainActor static func main() {
        oneObserverAndCurrentArtist()
        retryAndLateCallbacks()
        contentRevisionDistinguishesAcceptedEmptyResults()
        synchronousFailureAndDeinit()
        filtersAndPresentationDoNotMutateOwner()
        print("PASS: real ArtistVideoCatalogViewModel, catalog/filter algorithms and presentation queue; memory transport only. No SwiftUI lifecycle, URL parser, gestures or Firebase verified.")
    }

    private static func clip(_ id: String, artist: String = "JANNO", work: String = "Alpha",
        format: String = "videos", category: String = "music", date: TimeInterval = 10,
        isPublic: Bool = true, playable: Bool = true) -> SkydownVideoHubItem {
        SkydownVideoHubItem(id: id, title: "\(work) — \(id)", projectName: "Fixture channel", notes: "",
            isPublic: isPublic, createdAt: Date(timeIntervalSince1970: date),
            catalogMetadata: VideoCatalogMetadata(channel: "Fixture", format: format, category: category,
                artists: [artist], songTitle: work, songID: work.lowercased()), fixturePlayable: playable)
    }

    private static var catalog: [SkydownVideoHubItem] {
        [clip("alpha-full"), clip("alpha-short", format: "shorts", date: 50),
         clip("beta-live", artist: "Adnan", work: "Beta", format: "streams", category: "performance"),
         clip("private-alpha", isPublic: false), clip("unplayable-alpha", playable: false),
         clip("other-artist", artist: "MAVE040", work: "Alpha")]
    }

    @MainActor private static func oneObserverAndCurrentArtist() {
        let service = ControlledCatalogService()
        let owner = ArtistVideoCatalogViewModel(service: service)
        owner.load(artistPageID: janno)
        owner.load(artistPageID: janno)
        precondition(service.callbacks.count == 1 && service.active == [0] && owner.isLoading)
        service.emit(0, .success(catalog))
        precondition(owner.artistPageID == janno && !owner.failed && !owner.isLoading)
        precondition(owner.songs.count == 1 && owner.songs[0].videos.map(\.id) == ["alpha-full", "alpha-short"],
            "Only credited/public/playable fixtures, with non-Short primary before newer Short")
        owner.load(artistPageID: adnan)
        precondition(service.callbacks.count == 1 && service.stops.isEmpty)
        precondition(owner.songs.map(\.title) == ["Beta"])
        owner.load(artistPageID: janno)
        owner.load(artistPageID: adnan)
        service.emit(0, .success([clip("alpha-full"), clip("beta-new", artist: "Adnan", work: "Beta")]))
        precondition(owner.artistPageID == adnan && owner.songs.flatMap(\.videos).map(\.id) == ["beta-new"],
            "A reused listener maps callbacks to the current—not captured previous—artist")
        service.emit(0, .success([clip("alpha-full")]))
        precondition(owner.songs.isEmpty && !owner.failed && !owner.isLoading,
            "Removed current-artist media must not be replaced with another artist's clip")
        owner.load(artistPageID: janno)
        precondition(owner.songs.map(\.title) == ["Alpha"] && service.callbacks.count == 1)
        owner.cancel()
        precondition(service.stops == [0] && service.active.isEmpty)
        print("PASS: one observer across repeated loads/A→B→A, cached mapping, public/credit filtering and removal")
    }

    @MainActor private static func retryAndLateCallbacks() {
        let service = ControlledCatalogService()
        let owner = ArtistVideoCatalogViewModel(service: service)
        owner.load(artistPageID: janno)
        service.emit(0, .failure(CatalogFixtureError.unavailable))
        precondition(owner.failed && !owner.isLoading && owner.songs.isEmpty)
        owner.load(artistPageID: janno)
        precondition(service.callbacks.count == 2 && service.stops == [0] && service.active == [1])
        precondition(owner.isLoading && !owner.failed && owner.songs.isEmpty)
        service.emit(0, .success(catalog))
        service.emit(0, .failure(CatalogFixtureError.unavailable))
        precondition(owner.isLoading && !owner.failed && owner.songs.isEmpty,
            "Old subscription callbacks may not settle a new retry")
        service.emit(1, .success(catalog))
        precondition(owner.songs.map(\.title) == ["Alpha"] && !owner.isLoading && !owner.failed)
        owner.cancel()
        owner.cancel()
        precondition(service.stops == [0, 1] && service.active.isEmpty)
        service.emit(1, .failure(CatalogFixtureError.unavailable))
        service.emit(1, .success(catalog))
        precondition(owner.artistPageID.isEmpty && owner.songs.isEmpty && !owner.isLoading && !owner.failed,
            "Cancel clears context and rejects late success and failure")
        print("PASS: failure/retry has one active listener; cancel/retry discard stale success and failure")
    }

    @MainActor private static func contentRevisionDistinguishesAcceptedEmptyResults() {
        let service = ControlledCatalogService()
        let owner = ArtistVideoCatalogViewModel(service: service)
        var signals: [Int] = []
        let observation = owner.$contentRevision.sink { signals.append($0) }
        defer { observation.cancel() }
        owner.load(artistPageID: janno)
        service.emit(0, .success(catalog))
        let populatedRevision = owner.contentRevision
        precondition(populatedRevision > 0 && signals.last == populatedRevision)
        service.emit(0, .failure(CatalogFixtureError.unavailable))
        let failedRevision = owner.contentRevision
        let failedIDs = owner.songs.flatMap(\.videos).map(\.id)
        precondition(owner.failed && failedIDs.isEmpty && failedRevision == populatedRevision + 1)
        owner.load(artistPageID: janno)
        precondition(owner.isLoading && !owner.failed && owner.contentRevision == failedRevision)
        precondition(service.callbacks.count == 2 && service.stops == [0] && service.active == [1])
        service.emit(0, .success(catalog))
        service.emit(0, .failure(CatalogFixtureError.unavailable))
        precondition(owner.contentRevision == failedRevision && signals.last == failedRevision,
            "Canceled-generation callbacks must not publish a false revision")
        service.emit(1, .success([]))
        precondition(owner.songs.flatMap(\.videos).map(\.id) == failedIDs,
            "Regression requires identical empty IDs before and after successful retry")
        let emptyRevision = owner.contentRevision
        precondition(!owner.failed && !owner.isLoading && owner.artistPageID == janno)
        precondition(emptyRevision == failedRevision + 1 && signals.last == emptyRevision,
            "Accepted empty success must publish even though its IDs did not change")
        service.emit(1, .success([]))
        precondition(owner.contentRevision == emptyRevision + 1,
            "A fresh accepted empty snapshot must still be distinguishable")
        let beforeRemap = owner.contentRevision
        owner.load(artistPageID: adnan)
        precondition(owner.contentRevision == beforeRemap + 1 && owner.artistPageID == adnan && owner.songs.isEmpty)
        precondition(service.callbacks.count == 2 && service.active == [1],
            "A cached empty remap publishes without starting another observer")
        let beforeCancel = owner.contentRevision
        owner.cancel()
        service.emit(1, .success(catalog))
        service.emit(1, .failure(CatalogFixtureError.unavailable))
        precondition(owner.contentRevision == beforeCancel && service.stops == [0, 1] && service.active.isEmpty)
        print("PASS: accepted failure→retry-empty publishes revision despite unchanged IDs; stale generations do not publish, cached remap retains one observer")
    }

    @MainActor private static func synchronousFailureAndDeinit() {
        let service = ControlledCatalogService()
        service.synchronousResult = .failure(CatalogFixtureError.unavailable)
        var owner: ArtistVideoCatalogViewModel? = ArtistVideoCatalogViewModel(service: service)
        owner?.load(artistPageID: janno)
        precondition(owner?.failed == true && owner?.isLoading == false)
        service.synchronousResult = .success(catalog)
        owner?.load(artistPageID: janno)
        precondition(service.stops == [0] && owner?.songs.count == 1 && owner?.failed == false)
        owner = nil
        precondition(service.stops == [0, 1] && service.active.isEmpty,
            "The token returned after a synchronous callback must still be canceled exactly once")
        print("PASS: synchronous callbacks and owner deinitialization release returned observer tokens")
    }

    @MainActor private static func filtersAndPresentationDoNotMutateOwner() {
        let service = ControlledCatalogService()
        let owner = ArtistVideoCatalogViewModel(service: service)
        owner.load(artistPageID: janno)
        service.emit(0, .success(catalog))
        let before = owner.songs.flatMap(\.videos).map(\.id)
        let beforeRevision = owner.contentRevision
        let search = "  ALPHA  "
        let format = ArtistVideoCatalog.Format.shorts
        let query = VideoCatalogQuery(text: "Alpha", format: "shorts", category: "music", artist: "JANNO")
        let originalQuery = query
        let filtered = ArtistVideoCatalog.filteredSongs(owner.songs, search: search, format: format)
        precondition(filtered.flatMap(\.videos).map(\.id) == ["alpha-short"])
        precondition(query.results(in: catalog).map(\.id) == ["alpha-short"] && query == originalQuery)
        precondition(ArtistVideoCatalog.filteredSongs(owner.songs, search: "missing", format: .all).isEmpty)
        precondition(owner.videos(matchingTrackTitle: "Alpha Remix").isEmpty,
            "A missing exact release cannot silently substitute a related title")
        var presentation = SkydownQueuedPresentation<String>()
        presentation.request("artist")
        presentation.request("video:alpha-short")
        presentation.updatePresentedItem(nil)
        precondition(presentation.activeItem == "video:alpha-short")
        presentation.updatePresentedItem(nil)
        precondition(presentation.activeItem == nil)
        let after = ArtistVideoCatalog.filteredSongs(owner.songs, search: search, format: format)
        precondition(after.flatMap(\.videos).map(\.id) == ["alpha-short"] && query == originalQuery)
        precondition(owner.songs.flatMap(\.videos).map(\.id) == before && service.callbacks.count == 1 &&
            owner.contentRevision == beforeRevision)
        owner.cancel()
        print("PASS: production filter inputs/results and loaded owner unchanged across real queue transitions; no SwiftUI lifecycle simulated")
    }
}
