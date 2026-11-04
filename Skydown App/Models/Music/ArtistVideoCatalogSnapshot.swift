/// A public value-only handoff from the existing video owner, never a second subscription.
struct ArtistVideoCatalogSnapshot {
    struct State: Hashable {
        let revision: Int
        let loading: Bool
        let failed: Bool
    }
    let videos: [SkydownVideoHubItem]
    let state: State

    init(videos: [SkydownVideoHubItem], loading: Bool, failed: Bool, revision: Int) {
        self.videos = videos.filter { $0.isPublic && $0.youTubeItem != nil }
        state = .init(revision: revision, loading: loading, failed: failed)
    }
}

struct ArtistVideoCatalogReadIdentity: Hashable {
    let pageID: String
    let names: [String]
    let source: ArtistVideoCatalogSnapshot.State?
}
