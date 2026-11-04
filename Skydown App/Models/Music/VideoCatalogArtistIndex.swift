import Foundation

struct VideoCatalogArtistOption: Identifiable, Equatable {
    let id: String
    let title: String
    let artist: String
    let pageID: String
}

/// Snapshot-only public search index. No SDK, listener, permission or provider authority.
/// Raw factual text remains searchable; only unique identities may contribute extra aliases.
struct VideoCatalogArtistIndex: Equatable {
    private struct Page: Equatable {
        let name: String
        let names: [String]
    }
    private let pages: [String: Page]
    private let identities: [String: Set<String>]
    private let searchableNames: [String: [String]]

    init(pages source: [ArtistPage]) {
        var pages: [String: Page] = [:]
        var identities: [String: Set<String>] = [:]
        for page in source where !page.isPlaceholder && pages[page.id] == nil {
            let preserved = ArtistCatalogIdentity.isValid(page.catalogArtistNames) ? page.catalogArtistNames : []
            let names = preserved + (preserved.contains(page.artistName) ? [] : [page.artistName])
            pages[page.id] = Page(name: page.artistName, names: names)
            for name in names {
                let key = ArtistCatalogIdentity.key(name)
                if !key.isEmpty { identities[key, default: []].insert(page.id) }
            }
        }
        self.pages = pages
        self.identities = identities
        self.searchableNames = Dictionary(uniqueKeysWithValues: pages.map { id, page in
            (id, page.names.filter { identities[ArtistCatalogIdentity.key($0)] == [id] })
        })
    }

    private func uniqueID(_ name: String) -> String? {
        guard let matches = identities[ArtistCatalogIdentity.key(name)], matches.count == 1 else { return nil }
        return matches.first
    }

    func searchNames(for credits: [String]) -> [String] {
        var seen = Set<String>()
        return credits.flatMap { credit -> [String] in
            guard let id = uniqueID(credit) else { return [] }
            return searchableNames[id] ?? []
        }.filter { seen.insert($0).inserted }
    }

    func matches(credits: [String], artist: String, pageID: String) -> Bool {
        guard !artist.isEmpty || !pageID.isEmpty else { return true }
        if !pageID.isEmpty {
            return pages[pageID] != nil && credits.contains { uniqueID($0) == pageID }
        }
        if let id = uniqueID(artist) { return credits.contains { uniqueID($0) == id } }
        // Unknown/ambiguous names may match their literal credit, never another person's alias.
        return credits.contains { VideoCatalogSearchText.fold($0) == VideoCatalogSearchText.fold(artist) }
    }

    func selectionID(artist: String, pageID: String) -> String {
        if !pageID.isEmpty { return "page:" + pageID }
        if artist.isEmpty { return "" }
        return uniqueID(artist).map { "page:" + $0 } ?? "credit:" + artist
    }

    func options(credits: [String], artist: String, pageID: String) -> [VideoCatalogArtistOption] {
        var options: [String: VideoCatalogArtistOption] = [:]
        for credit in credits where !credit.isEmpty {
            let option = uniqueID(credit).flatMap { pageOption($0, fallback: credit) }
                ?? VideoCatalogArtistOption(id: "credit:" + credit, title: credit, artist: credit, pageID: "")
            options[option.id] = option
        }
        let selectedID = selectionID(artist: artist, pageID: pageID)
        if !selectedID.isEmpty, options[selectedID] == nil {
            let selectedPageID = pageID.isEmpty ? uniqueID(artist) ?? "" : pageID
            options[selectedID] = pageOption(selectedPageID, fallback: artist)
                ?? VideoCatalogArtistOption(id: selectedID, title: artist.isEmpty ? pageID : artist,
                                            artist: artist, pageID: pageID)
        }
        return options.values.sorted {
            let left = VideoCatalogSearchText.fold($0.title), right = VideoCatalogSearchText.fold($1.title)
            return left == right ? $0.id.utf16.lexicographicallyPrecedes($1.id.utf16) : left.utf16.lexicographicallyPrecedes(right.utf16)
        }
    }

    private func pageOption(_ id: String, fallback: String) -> VideoCatalogArtistOption? {
        guard let page = pages[id] else { return nil }
        let uniqueName = page.names.first { uniqueID($0) == id }
        let title = uniqueID(page.name) == id ? page.name :
            uniqueName.map { page.name + " · " + $0 } ?? (fallback.isEmpty ? id : fallback)
        return .init(id: "page:" + id, title: title, artist: page.name, pageID: id)
    }
}
