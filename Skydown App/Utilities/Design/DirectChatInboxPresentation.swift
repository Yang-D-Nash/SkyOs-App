/// Presentation after the caller has confirmed that an inbox window was loaded.
enum DirectChatInboxPresentation: Hashable {
    case working, unavailable, noResults, empty

    static func resolve(busy: Bool, failed: Bool, searching: Bool) -> Self {
        if busy { return .working }
        if failed { return .unavailable }
        return searching ? .noResults : .empty
    }

    var canClearSearch: Bool { self == .noResults }
    func canCompose(allowed: Bool) -> Bool { self == .empty && allowed }
}
