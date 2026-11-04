/// A visible, explicitly opened artist surface can host songs without enabling the video root.
/// Grants come from the synchronous validated presentation action, never a late onAppear callback.
struct ArtistMediaPreviewGate {
    private(set) var activeID: String?

    mutating func begin(id: String) {
        guard !id.isEmpty else { return }
        activeID = id
    }

    mutating func end(id: String) {
        if activeID == id { activeID = nil }
    }

    mutating func reset() { activeID = nil }
    func allows(rootVisible: Bool) -> Bool { rootVisible || activeID != nil }
}
