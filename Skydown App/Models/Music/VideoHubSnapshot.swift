import Foundation

/// Authority describes this catalog snapshot, not provider playback availability.
struct VideoHubSnapshot {
    let videos: [SkydownVideoHubItem]
    let isAuthoritative: Bool
}

protocol SkydownVideoHubSnapshotServing: SkydownVideoHubServicing {
    func observeVideoSnapshots(isAdmin: Bool,
        _ onChange: @escaping @MainActor (Result<VideoHubSnapshot, Error>) -> Void) -> () -> Void
}
