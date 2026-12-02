/// Retained public-catalog UI only; no player, network request or account authority.
struct ArtistVideoCatalogPresentation: Equatable {
    private(set) var artistPageID = ""
    var search = ""
    var formatRawValue = "all"
    var category = ""
    var visibleCount = 6
    var unavailableVideoTitle: String?
    var selection = ArtistVideoSelection()
    var relatedWindows: [String: MusicRelatedVideoWindow] = [:]

    mutating func enter(artistPageID: String) {
        guard self.artistPageID != artistPageID else { return }
        self = Self()
        self.artistPageID = artistPageID
    }

    mutating func resetFilters() {
        search = ""
        formatRawValue = "all"
        category = ""
        visibleCount = 6
    }
}
