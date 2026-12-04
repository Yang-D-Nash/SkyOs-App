import Foundation

/// A local window over already-loaded sessions, preserving their supplied order and IDs.
struct AIConversationSessionWindow: Equatable {
    struct Item: Equatable {
        let id: String
        let title: String
    }

    /// Ein durchgehender Verlauf statt Blättern (Owner 04.12.): so groß wie der gespeicherte Höchststand.
    static let pageSize = 40
    let visibleIDs: [String]
    let pageCount: Int
    let currentPage: Int
    let resultCount: Int

    init(items: [Item], query: String = "", requestedPage: Int = 0) {
        let needle = Self.normalized(query)
        let matches = items.filter { needle.isEmpty || Self.normalized($0.title).contains(needle) }
        resultCount = matches.count
        pageCount = matches.isEmpty ? 0 : (matches.count - 1) / Self.pageSize + 1
        currentPage = min(max(0, requestedPage), max(0, pageCount - 1))
        let start = currentPage * Self.pageSize
        visibleIDs = matches.dropFirst(start).prefix(Self.pageSize).map(\.id)
    }

    private static func normalized(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines)
            .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "en_US_POSIX"))
            .lowercased(with: Locale(identifier: "en_US_POSIX"))
            .replacingOccurrences(of: "ß", with: "ss")
    }
}

/// The context key must contain the session epoch, not only an account/user name.
struct AIConversationSessionWindowState: Equatable {
    let contextKey: String
    let query: String
    let page: Int

    init(contextKey: String, query: String = "", page: Int = 0) {
        self.contextKey = contextKey
        self.query = query
        self.page = max(0, page)
    }

    func scoped(to contextKey: String) -> Self {
        contextKey == self.contextKey ? self : Self(contextKey: contextKey)
    }

    func searching(_ query: String) -> Self {
        Self(contextKey: contextKey, query: query)
    }

    func moving(to page: Int) -> Self {
        Self(contextKey: contextKey, query: query, page: page)
    }

    func clamped(to window: AIConversationSessionWindow) -> Self {
        moving(to: window.currentPage)
    }
}
