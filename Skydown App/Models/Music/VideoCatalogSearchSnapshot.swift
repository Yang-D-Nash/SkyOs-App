/// Public, SDK-free search presentation snapshot. It owns no query or playback state.
struct VideoCatalogSearchSnapshot {
    private(set) var index = VideoCatalogArtistIndex(pages: [])
    private var pendingLatestIndex: VideoCatalogArtistIndex?

    @discardableResult
    mutating func receive(pages: [ArtistPage], isEditing: Bool) -> Bool {
        let next = VideoCatalogArtistIndex(pages: pages)
        if isEditing {
            pendingLatestIndex = next
            return false
        }
        let changed = next != index
        index = next
        pendingLatestIndex = nil
        return changed
    }

    @discardableResult
    mutating func editingEnded() -> Bool {
        guard let next = pendingLatestIndex else { return false }
        let changed = next != index
        index = next
        pendingLatestIndex = nil
        return changed
    }
}
