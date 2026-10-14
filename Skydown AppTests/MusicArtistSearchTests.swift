import Testing
import Foundation
@testable import Skydown_App

struct MusicArtistSearchTests {
    @Test func artistSearchPreservesOrderAndHandlesAccentsAndWhitespace() {
        let artists = ["JANNO", "MAVE040", "Beyoncé", "Yang D. Nash"]
        #expect(MusicArtistSearch.filter(artists, query: "  ") == artists)
        #expect(MusicArtistSearch.filter(artists, query: "BEYONCE") == ["Beyoncé"])
        #expect(MusicArtistSearch.filter(artists, query: "Yang  D.") == ["Yang D. Nash"])
        #expect(MusicArtistSearch.filter(artists, query: "not found").isEmpty)
    }
}

struct VideoLibraryLoadStateTests {
    @MainActor @Test func failureIsDistinctFromEmptyAndRetryRecovers() {
        let service = VideoLibraryLoadFixture()
        let model = SkydownVideoHubViewModel(service: service)
        model.configure(currentUser: nil)
        #expect(model.isLoadingVideos)
        service.onChange?(.failure(NSError(domain: "test", code: 1)))
        #expect(model.videoLoadFailed)
        #expect(!model.isLoadingVideos)
        let staleCallback = service.onChange
        model.retryLoadingVideos()
        #expect(!model.videoLoadFailed)
        #expect(model.isLoadingVideos)
        #expect(service.cancellations == 1)
        staleCallback?(.failure(NSError(domain: "stale", code: 2)))
        #expect(!model.videoLoadFailed)
        #expect(model.isLoadingVideos)
        service.onChange?(.success([]))
        #expect(!model.videoLoadFailed)
        #expect(!model.isLoadingVideos)
        #expect(model.videos.isEmpty)
    }
}

private final class VideoLibraryLoadFixture: SkydownVideoHubServicing {
    var onChange: (@MainActor (Result<[SkydownVideoHubItem], Error>) -> Void)?
    var cancellations = 0
    func observeVideos(isAdmin: Bool, _ onChange: @escaping @MainActor (Result<[SkydownVideoHubItem], Error>) -> Void) -> () -> Void {
        self.onChange = onChange
        return { [weak self] in self?.cancellations += 1 }
    }
    func observePublicConfig(_ onChange: @escaping @MainActor (Result<SkydownVideoHubPublicConfig, Error>) -> Void) -> () -> Void { {} }
    func uploadVideos(_ request: SkydownVideoUploadRequest, currentUser: User?) async throws { throw unexpectedWrite }
    func addExternalVideo(_ request: SkydownExternalVideoRequest, currentUser: User?) async throws { throw unexpectedWrite }
    func updateVideo(_ video: SkydownVideoHubItem, request: SkydownVideoUpdateRequest, currentUser: User?) async throws { throw unexpectedWrite }
    func setHomeFeaturedVideo(_ video: SkydownVideoHubItem?) async throws { throw unexpectedWrite }
    func deleteVideo(_ video: SkydownVideoHubItem) async throws { throw unexpectedWrite }
    func savePublicConfig(_ config: SkydownVideoHubPublicConfig, currentUser: User?) async throws { throw unexpectedWrite }
    private var unexpectedWrite: NSError { NSError(domain: "Unexpected test write", code: 1) }
}
