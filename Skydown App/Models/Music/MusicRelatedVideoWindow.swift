/// Bounded disclosure/navigation only. No catalog, selection or playback authority.
struct MusicRelatedVideoWindow: Equatable {
    static let pageSize = 3
    private(set) var expanded = false
    private(set) var page = 0

    static func restore(expanded: Bool, page: Int) -> Self {
        guard page >= 0 else { return Self() }
        var state = Self(); state.expanded = expanded; state.page = page
        return state
    }
    func pageCount(total: Int) -> Int { total > 0 ? (total - 1) / Self.pageSize + 1 : 1 }
    func currentPage(total: Int) -> Int { min(max(0, page), pageCount(total: total) - 1) }
    func visibleRange(total: Int) -> Range<Int> {
        let count = max(0, total)
        let start = currentPage(total: count) * Self.pageSize
        return start..<(start + min(Self.pageSize, count - start))
    }
    mutating func move(to requested: Int, total: Int) {
        page = min(max(0, requested), pageCount(total: total) - 1)
    }
    mutating func toggle(total: Int, selectedIndex: Int?) {
        expanded.toggle()
        enter(total: total, selectedIndex: selectedIndex)
    }
    mutating func enter(total: Int, selectedIndex: Int?) {
        if expanded, let index = selectedIndex, index >= 0, index < total { page = index / Self.pageSize }
        move(to: page, total: total)
    }
    mutating func reconcile(previous: [String], current: [String]) {
        guard !Set(previous).isDisjoint(with: current) else { self = Self(); return }
        let anchor = visibleRange(total: previous.count).first.map { previous[$0] }
        if let anchor, let index = current.firstIndex(of: anchor) { page = index / Self.pageSize }
        move(to: page, total: current.count)
    }
}
