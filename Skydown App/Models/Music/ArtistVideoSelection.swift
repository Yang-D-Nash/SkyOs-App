/// A public catalog focus, not a playback status or a durable viewing history.
struct ArtistVideoSelection: Equatable {
    private(set) var id = ""
    private(set) var url = ""

    mutating func select(id: String, url: String) {
        guard !id.isEmpty, !url.isEmpty else { return }
        self.id = id
        self.url = url
    }

    func matches(id: String, url: String) -> Bool {
        !self.id.isEmpty && self.id == id && self.url == url
    }

    /// Loading and failed snapshots cannot revoke a known focus. Settled ambiguity can.
    mutating func reconcile(sources: [(id: String, url: String)], settled: Bool) {
        guard settled, !id.isEmpty else { return }
        let candidates = sources.filter { $0.id == id }
        if candidates.count != 1 || candidates.first?.url != url { self = Self() }
    }
}
