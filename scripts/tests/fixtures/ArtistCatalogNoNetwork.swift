import Foundation

// Transport/DTO-only fixtures. The runner compiles the real catalog owner,
// catalog/filter algorithms and presentation queue. No provider SDK is linked.
// fixturePlayable deliberately replaces URL classification; these checks do NOT
// validate the production YouTube URL parser or Firestore document mapping.
struct SkydownVideoHubItem: Identifiable {
    let id: String
    let title: String
    let projectName: String
    let notes: String
    let isPublic: Bool
    let createdAt: Date
    var catalogMetadata: VideoCatalogMetadata
    var fixturePlayable = true
    var youTubeItem: SkydownYouTubeVideoItem? {
        fixturePlayable ? SkydownYouTubeVideoItem(id: id) : nil
    }
}

struct SkydownYouTubeVideoItem { let id: String }
struct SkydownVideoHubPublicConfig {}
struct SkydownVideoUploadRequest {}
struct SkydownExternalVideoRequest {}
struct SkydownVideoUpdateRequest {}
struct User {}

enum AppLocalized {
    static func text(_ key: String, fallback: String) -> String { fallback }
}

// API copied from the production SkydownVideoHubServicing declaration.
protocol SkydownVideoHubServicing {
    func observeVideos(isAdmin: Bool,
        _ onChange: @escaping @MainActor (Result<[SkydownVideoHubItem], Error>) -> Void) -> () -> Void
    func observePublicConfig(
        _ onChange: @escaping @MainActor (Result<SkydownVideoHubPublicConfig, Error>) -> Void) -> () -> Void
    func uploadVideos(_ request: SkydownVideoUploadRequest, currentUser: User?) async throws
    func addExternalVideo(_ request: SkydownExternalVideoRequest, currentUser: User?) async throws
    func updateVideo(_ video: SkydownVideoHubItem, request: SkydownVideoUpdateRequest, currentUser: User?) async throws
    func setHomeFeaturedVideo(_ video: SkydownVideoHubItem?) async throws
    func deleteVideo(_ video: SkydownVideoHubItem) async throws
    func savePublicConfig(_ config: SkydownVideoHubPublicConfig, currentUser: User?) async throws
}

// Resolves the production default argument without constructing Firebase.
// Every unexpected default, config read or write fails closed.
class NoNetworkCatalogService: SkydownVideoHubServicing {
    func observeVideos(isAdmin: Bool,
        _ onChange: @escaping @MainActor (Result<[SkydownVideoHubItem], Error>) -> Void) -> () -> Void {
        fatalError("Default video observation is forbidden")
    }
    func observePublicConfig(
        _ onChange: @escaping @MainActor (Result<SkydownVideoHubPublicConfig, Error>) -> Void) -> () -> Void {
        fatalError("Config observation is outside these checks")
    }
    func uploadVideos(_ request: SkydownVideoUploadRequest, currentUser: User?) async throws {
        fatalError("Uploads are forbidden")
    }
    func addExternalVideo(_ request: SkydownExternalVideoRequest, currentUser: User?) async throws {
        fatalError("Writes are forbidden")
    }
    func updateVideo(_ video: SkydownVideoHubItem, request: SkydownVideoUpdateRequest, currentUser: User?) async throws {
        fatalError("Writes are forbidden")
    }
    func setHomeFeaturedVideo(_ video: SkydownVideoHubItem?) async throws { fatalError("Writes are forbidden") }
    func deleteVideo(_ video: SkydownVideoHubItem) async throws { fatalError("Deletes are forbidden") }
    func savePublicConfig(_ config: SkydownVideoHubPublicConfig, currentUser: User?) async throws {
        fatalError("Writes are forbidden")
    }
}

final class FirebaseSkydownVideoHubService: NoNetworkCatalogService {
    override init() { fatalError("Firebase construction is forbidden in memory checks") }
}
