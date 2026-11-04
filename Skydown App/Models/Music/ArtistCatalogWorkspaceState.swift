/// Local presentation state only. A pane is neither loading truth nor playback authority.
enum ArtistCatalogPane: String { case songs, videos }

struct ArtistCatalogWorkspaceState: Equatable {
    let contextID: String
    private(set) var pane: ArtistCatalogPane = .songs
    private(set) var trackLimit = 4

    init(contextID: String) { self.contextID = contextID }

    /// Names may change; only a different stable page identity begins a new workspace.
    mutating func enter(contextID: String) {
        if contextID != self.contextID { self = Self(contextID: contextID) }
    }

    mutating func select(_ pane: ArtistCatalogPane) { self.pane = pane }

    /// Shrinking/empty/error data never consumes the retained window or makes it negative.
    mutating func showMore(total: Int) {
        guard total > trackLimit else { return }
        let (expanded, overflow) = trackLimit.addingReportingOverflow(6)
        trackLimit = min(total, overflow ? Int.max : expanded)
    }

    mutating func showFewer() { trackLimit = 4 }

    func visibleTrackCount(total: Int) -> Int { min(max(0, total), trackLimit) }

    /// Defensive presentation restoration, not persistence or a grant to read an artist.
    static func restore(contextID: String, paneRaw: String?, trackLimit: Int?) -> Self {
        var state = Self(contextID: contextID)
        state.pane = paneRaw.flatMap(ArtistCatalogPane.init(rawValue:)) ?? .songs
        state.trackLimit = trackLimit.flatMap { $0 >= 4 ? $0 : nil } ?? 4
        return state
    }
}
