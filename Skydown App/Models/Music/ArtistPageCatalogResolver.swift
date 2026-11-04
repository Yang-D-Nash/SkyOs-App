import Foundation

/// Public catalogue resolution only. Names and credits never grant editing permission.
enum ArtistPageCatalogResolver {
    enum Resolution {
        case found(ArtistPage), missing, ambiguous
    }

    static func resolve(name: String, brand: ArtistPageBrand? = nil, pages: [ArtistPage]) -> Resolution {
        let key = ArtistCatalogIdentity.key(name)
        guard !key.isEmpty else { return .missing }
        let matches = pages.filter { page in
            !page.isPlaceholder && (brand == nil || page.brand == brand) &&
                page.catalogNames.contains { ArtistCatalogIdentity.key($0) == key }
        }
        let unique = Dictionary(grouping: matches, by: \.id)
        guard unique.count <= 1 else { return .ambiguous }
        guard let page = matches.first else { return .missing }
        return .found(page)
    }

    static func matchingPageID(credit: String, pages: [ArtistPage]) -> String? {
        if case .found(let page) = resolve(name: credit, pages: pages) { return page.id }
        return nil
    }

    static func acceptedNames(for page: ArtistPage, pages: [ArtistPage]) -> [String] {
        let candidates = page.catalogNames + (page.catalogNames.contains(page.artistName) ? [] : [page.artistName])
        return candidates.filter { name in
            switch resolve(name: name, pages: pages) {
            case .found(let match): return match.id == page.id
            case .missing: return page.isPlaceholder && ArtistVideoCatalog.artistPageID(for: name) != nil
            case .ambiguous: return false
            }
        }
    }

    static func providerLookup(for page: ArtistPage, pages: [ArtistPage]) -> String? {
        let name = page.catalogLookupName
        switch resolve(name: name, pages: pages) {
        case .found(let match): return match.id == page.id ? name : nil
        case .missing: return page.isPlaceholder && ArtistVideoCatalog.artistPageID(for: name) != nil ? name : nil
        case .ambiguous: return nil
        }
    }

    static func brand(for name: String, pages: [ArtistPage], fallback: ArtistPageBrand = .zweizwei) -> ArtistPageBrand {
        if case .found(let page) = resolve(name: name, pages: pages) { return page.brand }
        return fallback
    }

    static func orderedNames(pages: [ArtistPage], seeds: [String]) -> [String] {
        var result: [String] = []
        var seen = Set<String>()
        func append(_ name: String) {
            if case .ambiguous = resolve(name: name, pages: pages) { return }
            let key = ArtistCatalogIdentity.key(name)
            if !key.isEmpty, seen.insert(key).inserted { result.append(name) }
        }
        for seed in seeds {
            switch resolve(name: seed, pages: pages) {
            case .found(let page): append(page.artistName)
            case .missing: append(seed)
            case .ambiguous: break
            }
        }
        for page in pages { append(page.artistName) }
        return result
    }
}

extension ArtistPage {
    var catalogNames: [String] { ArtistCatalogIdentity.names(current: artistName, preserved: catalogArtistNames) }
    var catalogLookupName: String { ArtistCatalogIdentity.lookupName(current: artistName, preserved: catalogArtistNames) }
}

extension ArtistVideoCatalog {
    static func artistPageID(for credit: String, pages: [ArtistPage]) -> String? {
        switch ArtistPageCatalogResolver.resolve(name: credit, pages: pages) {
        case .found(let page): return page.id
        case .ambiguous: return nil
        case .missing: return artistPageID(for: credit)
        }
    }
}

struct ArtistVideoCatalogIdentity: Hashable {
    let pageID: String
    let names: [String]
}
