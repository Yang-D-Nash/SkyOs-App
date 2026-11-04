import Foundation
import Combine

@MainActor
final class ArtistVideoCatalogViewModel: ObservableObject {
    @Published private(set) var songs: [ArtistVideoCatalog.Song] = []
    @Published private(set) var isLoading = false
    @Published private(set) var failed = false
    @Published private(set) var contentRevision = 0
    private let service: SkydownVideoHubServicing?
    private var stop: (() -> Void)?
    private var generation = UUID()
    private(set) var artistPageID = ""
    private var artistNames: [String]?
    private var cachedVideos: [SkydownVideoHubItem]?

    init(service: SkydownVideoHubServicing? = nil, snapshotOnly: Bool = false) {
        self.service = snapshotOnly ? nil : (service ?? FirebaseSkydownVideoHubService())
    }

    func load(artistPageID: String, artistNames: [String]? = nil) {
        guard let service else { cancel(); return }
        self.artistNames = artistNames
        if stop != nil && !failed {
            self.artistPageID = artistPageID
            songs = ArtistVideoCatalog.songs(for: artistPageID, artistNames: artistNames, in: cachedVideos ?? [])
            contentRevision &+= 1
            return
        }
        cancel()
        self.artistPageID = artistPageID
        self.artistNames = artistNames
        let request = generation
        isLoading = true
        stop = service.observeVideos(isAdmin: false) { [weak self] result in
            guard let self, self.generation == request else { return }
            self.isLoading = false
            switch result {
            case .success(let videos):
                self.failed = false
                self.cachedVideos = videos
                self.songs = ArtistVideoCatalog.songs(for: self.artistPageID, artistNames: self.artistNames, in: videos)
            case .failure:
                self.failed = true
                self.songs = []
            }
            self.contentRevision &+= 1
        }
    }

    func cancel() {
        generation = UUID()
        stop?()
        stop = nil
        cachedVideos = nil
        artistPageID = ""
        artistNames = nil
        songs = []
        failed = false
        isLoading = false
    }

    func receiveSnapshot(_ snapshot: ArtistVideoCatalogSnapshot, artistPageID: String, artistNames: [String]) {
        generation = UUID()
        stop?(); stop = nil
        self.artistPageID = artistPageID
        self.artistNames = artistNames
        isLoading = snapshot.state.loading
        failed = snapshot.state.failed
        cachedVideos = snapshot.videos
        songs = failed ? [] : ArtistVideoCatalog.songs(for: artistPageID, artistNames: artistNames, in: snapshot.videos)
        contentRevision &+= 1
    }

    func retry(artistPageID: String) {
        load(artistPageID: artistPageID, artistNames: self.artistPageID == artistPageID ? artistNames : nil)
    }

    func videos(matchingTrackTitle trackTitle: String) -> [SkydownVideoHubItem] {
        ArtistVideoCatalog.videos(matchingTrackTitle: trackTitle, in: songs)
    }

    deinit { stop?() }
}
