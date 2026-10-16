import Foundation
import Combine

@MainActor
final class ArtistVideoCatalogViewModel: ObservableObject {
    @Published private(set) var songs: [ArtistVideoCatalog.Song] = []
    @Published private(set) var isLoading = false
    @Published private(set) var failed = false
    private let service: SkydownVideoHubServicing
    private var stop: (() -> Void)?
    private var generation = UUID()

    init(service: SkydownVideoHubServicing = FirebaseSkydownVideoHubService()) {
        self.service = service
    }

    func load(artistPageID: String) {
        cancel()
        let request = generation
        isLoading = true
        stop = service.observeVideos(isAdmin: false) { [weak self] result in
            guard let self, self.generation == request else { return }
            self.isLoading = false
            switch result {
            case .success(let videos):
                self.failed = false
                self.songs = ArtistVideoCatalog.songs(for: artistPageID, in: videos)
            case .failure:
                self.failed = true
                self.songs = []
            }
        }
    }

    func cancel() {
        generation = UUID()
        stop?()
        stop = nil
        songs = []
        failed = false
        isLoading = false
    }

    deinit { stop?() }
}
