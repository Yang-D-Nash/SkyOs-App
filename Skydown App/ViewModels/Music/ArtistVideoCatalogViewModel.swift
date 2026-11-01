import Foundation
import Combine

@MainActor
final class ArtistVideoCatalogViewModel: ObservableObject {
    @Published private(set) var songs: [ArtistVideoCatalog.Song] = []
    @Published private(set) var isLoading = false
    @Published private(set) var failed = false
    @Published private(set) var contentRevision = 0
    private let service: SkydownVideoHubServicing
    private var stop: (() -> Void)?
    private var generation = UUID()
    private(set) var artistPageID = ""
    private var cachedVideos: [SkydownVideoHubItem]?

    init(service: SkydownVideoHubServicing = FirebaseSkydownVideoHubService()) {
        self.service = service
    }

    func load(artistPageID: String) {
        if stop != nil && !failed {
            self.artistPageID = artistPageID
            songs = ArtistVideoCatalog.songs(for: artistPageID, in: cachedVideos ?? [])
            contentRevision &+= 1
            return
        }
        cancel()
        self.artistPageID = artistPageID
        let request = generation
        isLoading = true
        stop = service.observeVideos(isAdmin: false) { [weak self] result in
            guard let self, self.generation == request else { return }
            self.isLoading = false
            switch result {
            case .success(let videos):
                self.failed = false
                self.cachedVideos = videos
                self.songs = ArtistVideoCatalog.songs(for: self.artistPageID, in: videos)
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
        songs = []
        failed = false
        isLoading = false
    }

    func videos(matchingTrackTitle trackTitle: String) -> [SkydownVideoHubItem] {
        ArtistVideoCatalog.videos(matchingTrackTitle: trackTitle, in: songs)
    }

    deinit { stop?() }
}
