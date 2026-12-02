/// Loaded-list viewport only. Never queries, selects a payment state or changes an order.
struct OrdersPresentationState: Equatable {
    static let pageSize = 6
    private(set) var page = 0
    private(set) var expanded: Set<String> = []
    private var requestedID: String?
    private var focusConsumed = false

    static func key(id: String?, index: Int) -> String {
        guard let id, !id.isEmpty else { return "missing:\(index)" }
        return "order:" + id
    }
    static func entryKeys(ids: [String?]) -> [String] {
        let counts = ids.compactMap { $0 }.filter { !$0.isEmpty }.reduce(into: [String: Int]()) { $0[$1, default: 0] += 1 }
        return ids.enumerated().map { entry in
            guard let id = entry.element, !id.isEmpty else { return "missing:\(entry.offset)" }
            return counts[id] == 1 ? key(id: id, index: entry.offset) : "ambiguous:\(entry.offset)"
        }
    }
    func pageCount(total: Int) -> Int { total > 0 ? (total - 1) / Self.pageSize + 1 : 1 }
    func currentPage(total: Int) -> Int { min(max(0, page), pageCount(total: total) - 1) }
    func visibleRange(total: Int) -> Range<Int> {
        let count = max(0, total), start = currentPage(total: total) * Self.pageSize
        return start..<(start + min(Self.pageSize, count - start))
    }
    mutating func move(to value: Int, total: Int) { page = min(max(0, value), pageCount(total: total) - 1) }
    mutating func toggle(key: String) {
        guard !key.isEmpty else { return }
        if expanded.contains(key) { expanded.remove(key) } else { expanded.insert(key) }
    }
    mutating func reconcile(ids: [String?]) {
        expanded.formIntersection(Self.entryKeys(ids: ids).filter { $0.hasPrefix("order:") })
        move(to: page, total: ids.count)
    }
    /// Returns an exact unique loaded row to scroll to. A missing target remains pending.
    mutating func focus(id: String?, ids: [String?]) -> Int? {
        if requestedID != id { requestedID = id; focusConsumed = false }
        guard let id, !id.isEmpty, !focusConsumed else { return nil }
        let matches = ids.indices.filter { ids[$0] == id }
        guard matches.count == 1, let index = matches.first else { return nil }
        move(to: index / Self.pageSize, total: ids.count)
        expanded.insert(Self.key(id: id, index: index)); focusConsumed = true
        return index
    }
}
