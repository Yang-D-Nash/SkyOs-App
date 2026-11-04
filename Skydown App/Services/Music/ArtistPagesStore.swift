import Foundation
import Combine
import FirebaseFirestore

@MainActor
protocol ArtistPagesServicing {
    func observePages(_ onChange: @escaping @MainActor (Result<[ArtistPage], Error>) -> Void) -> () -> Void
    func save(page: ArtistPage) async throws
    func renameAndSave(previousPage: ArtistPage, updatedPage: ArtistPage) async throws
    func delete(page: ArtistPage) async throws
}

final class FirebaseArtistPagesService: ArtistPagesServicing {
    private let firestore: Firestore
    private let collectionName = "artistPages"

    init(firestore: Firestore = Firestore.firestore()) {
        self.firestore = firestore
    }

    func observePages(_ onChange: @escaping @MainActor (Result<[ArtistPage], Error>) -> Void) -> () -> Void {
        let listener = firestore.collection(collectionName).addSnapshotListener { snapshot, error in
            Task { @MainActor in
                if let error {
                    onChange(.failure(error))
                    return
                }

                let documents = snapshot?.documents ?? []
                let versions = Dictionary(uniqueKeysWithValues: documents.map { ($0.documentID, ArtistPageDocumentFingerprint.expected($0)) })
                let pages = documents.compactMap(Self.mapPage(document:)).map { page in
                    var result = page
                    if page.brand == .nicma {
                        result.mutationVersion?.related = ["nicma-nicma-music", "nicma-nicma-studio"].map {
                            versions[$0] ?? ArtistPageExpectedDocument(id: $0, exists: false, fingerprint: nil)
                        }
                    }
                    return result
                }
                onChange(.success(pages))
            }
        }

        return {
            listener.remove()
        }
    }

    func save(page: ArtistPage) async throws {
        try await FirebaseArtistPageMutationWriter(firestore: firestore).save(page)
    }

    func renameAndSave(previousPage: ArtistPage, updatedPage: ArtistPage) async throws {
        try await FirebaseArtistPageMutationWriter(firestore: firestore).save(updatedPage, previous: previousPage)
    }

    func delete(page: ArtistPage) async throws {
        try await FirebaseArtistPageMutationWriter(firestore: firestore).delete(page)
    }

    private static func firstURLString(_ data: [String: Any], _ keys: String...) -> String? {
        for key in keys {
            if let s = (data[key] as? String)?.trimmedNilIfEmpty {
                return s
            }
        }
        return nil
    }

    private static func firstURLStringInNestedMaps(
        _ data: [String: Any],
        mapNames: [String],
        keys: [String]
    ) -> String? {
        for mapName in mapNames {
            guard let m = data[mapName] as? [String: Any] else { continue }
            for k in keys {
                if let s = (m[k] as? String)?.trimmedNilIfEmpty {
                    return s
                }
            }
        }
        return nil
    }

    private static func mapPage(document: QueryDocumentSnapshot) -> ArtistPage? {
        let data = document.data()
        let brandKey = (data["brand"] as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased() ?? ""
        guard
            !brandKey.isEmpty,
            let brand = ArtistPageBrand(rawValue: brandKey),
            let fieldArtistName = data["artistName"] as? String
        else {
            return nil
        }

        let trimmed = fieldArtistName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        // Firestore `artistName` can be copy-paste wrong; document ID (same as on save) is source of truth.
        let rawHistory = data["catalogArtistNames"] as? [String] ?? []
        let history = ArtistCatalogIdentity.isValid(rawHistory) ? rawHistory : []
        let artistName = !history.isEmpty ? trimmed : canonicalArtistNameForDocument(
            brand: brand,
            documentID: document.documentID,
            storedArtistName: trimmed
        )

        let createdAt = (data["createdAt"] as? Timestamp)?.dateValue() ?? .now
        let updatedAt = (data["updatedAt"] as? Timestamp)?.dateValue() ?? createdAt
        let editorUids = (data["editorUids"] as? [String] ?? [])
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        let studioPriceList = (data["studioPriceList"] as? [[String: Any]] ?? [])
            .compactMap { entry -> StudioPriceItem? in
                guard
                    let title = (entry["title"] as? String)?.trimmedNilIfEmpty,
                    let detail = (entry["detail"] as? String)?.trimmedNilIfEmpty,
                    let price = (entry["price"] as? String)?.trimmedNilIfEmpty
                else {
                    return nil
                }
                return StudioPriceItem(title: title, detail: detail, price: price)
            }

        return ArtistPage(
            id: document.documentID,
            brand: brand,
            artistName: artistName,
            tagline: (data["tagline"] as? String)?.trimmedNilIfEmpty,
            bio: (data["bio"] as? String)?.trimmedNilIfEmpty,
            profileImageURL: (data["profileImageURL"] as? String)?.trimmedNilIfEmpty,
            heroImageURL: (data["heroImageURL"] as? String)?.trimmedNilIfEmpty,
            heroVideoURL: (data["heroVideoURL"] as? String)?.trimmedNilIfEmpty,
            instagramURL: firstURLString(
                data,
                "instagramURL", "instagramUrl", "instagram", "instagramURLString"
            ) ?? firstURLStringInNestedMaps(
                data,
                mapNames: ["social", "links", "link", "instagram"],
                keys: ["instagram", "instagramURL", "instagramUrl", "url", "link", "href", "u"]
            ),
            spotifyURL: firstURLString(data, "spotifyURL", "spotifyUrl", "spotify", "spotifyUrlString")
                ?? firstURLStringInNestedMaps(
                    data,
                    mapNames: ["social", "links", "link", "spotify"],
                    keys: ["spotify", "spotifyURL", "spotifyUrl", "url", "link", "href", "u"]
                ),
            youtubeURL: firstURLString(
                data,
                "youtubeURL", "youtubeUrl", "youtube", "youtubeURLString", "youTubeURL", "youTube"
            ) ?? firstURLStringInNestedMaps(
                data,
                mapNames: ["social", "links", "link", "youtube"],
                keys: ["youtube", "youtubeURL", "youtubeUrl", "yt", "youTube", "url", "link", "href", "u"]
            ),
            studioPriceList: studioPriceList,
            editorUids: editorUids,
            createdAt: createdAt,
            updatedAt: updatedAt,
            isPlaceholder: false,
            mutationVersion: ArtistPageDocumentFingerprint.version(document, displayedName: artistName),
            catalogArtistNames: history
        )
    }

    private static func canonicalArtistNameForDocument(
        brand: ArtistPageBrand,
        documentID: String,
        storedArtistName: String
    ) -> String {
        if brand == .zweizwei {
            switch documentID {
            case "zweizwei-janno": return "JANNO"
            case "zweizwei-mave", "zweizwei-mave040": return "MAVE040"
            case "zweizwei-tangajoe", "zweizwei-tangajoe007": return "Tangajoe007"
            case "zweizwei-dangu", "zweizwei-dangu61": return "Dangu"
            case "zweizwei-y-d-nash", "zweizwei-yang-d-nash": return "Yang D. Nash"
            case "zweizwei-thadude": return "ThaDude"
            case "zweizwei-adnan": return "Adnan"
            case "zweizwei-j3r-ry", "zweizwei-j3rry": return "J3r-ry"
            default:
                return canonicalZweizweiArtistName(storedArtistName)
            }
        }
        if brand == .nicma {
            switch documentID {
            case "nicma-nicma-music": return "NICMA MUSIC"
            case "nicma-nicma-studio": return "NICMA STUDIO"
            default: return storedArtistName
            }
        }
        return storedArtistName
    }
}

final class UITestArtistPagesService: ArtistPagesServicing {
    private var pages: [ArtistPage] = []
    private var observers: [UUID: @MainActor (Result<[ArtistPage], Error>) -> Void] = [:]

    func observePages(_ onChange: @escaping @MainActor (Result<[ArtistPage], Error>) -> Void) -> () -> Void {
        let id = UUID()
        observers[id] = onChange
        onChange(.success(pages))
        return { [weak self] in
            Task { @MainActor in
                self?.observers.removeValue(forKey: id)
            }
        }
    }

    func save(page: ArtistPage) async throws {
        if let index = pages.firstIndex(where: { $0.slug == page.slug && $0.brand == page.brand }) {
            pages[index] = page
        } else {
            pages.append(page)
        }
        notifyObservers()
    }

    func renameAndSave(previousPage: ArtistPage, updatedPage: ArtistPage) async throws {
        pages.removeAll { $0.slug == previousPage.slug && $0.brand == previousPage.brand }
        try await save(page: updatedPage)
    }

    func delete(page: ArtistPage) async throws {
        pages.removeAll { $0.slug == page.slug && $0.brand == page.brand }
        notifyObservers()
    }

    private func notifyObservers() {
        for observer in observers.values {
            observer(.success(pages))
        }
    }
}

@MainActor
final class ArtistPagesStore: ObservableObject {
    static let shared = ArtistPagesStore()

    @Published private(set) var pages: [ArtistPage] = []
    @Published private(set) var lastErrorMessage: String?

    private let service: ArtistPagesServicing
    private var stopObserving: (() -> Void)?

    init(service: ArtistPagesServicing? = nil) {
        self.service = service ?? (UITestRuntime.usesIsolatedAuthService ? UITestArtistPagesService() : FirebaseArtistPagesService())
        startObserving()
    }

    func pages(for brand: ArtistPageBrand) -> [ArtistPage] {
        let remotePages = pages.filter { $0.brand == brand }
        guard brand == .zweizwei else {
            return remotePages.sorted {
                $0.artistName.localizedCaseInsensitiveCompare($1.artistName) == .orderedAscending
            }
        }

        var seen = Set<String>()
        var resolvedPages: [ArtistPage] = []
        for name in zweizweiCanonicalArtists where ArtistCatalogIdentity.key(name) != "nicmamusic" {
            switch ArtistPageCatalogResolver.resolve(name: name, brand: brand, pages: remotePages) {
            case .found(let page):
                if seen.insert(page.id).inserted { resolvedPages.append(page) }
            case .missing: resolvedPages.append(versionedDraft(brand: brand, artistName: name))
            case .ambiguous: break
            }
        }
        resolvedPages.append(
            contentsOf: remotePages.filter { !seen.contains($0.id) }.sorted {
                $0.artistName.localizedCaseInsensitiveCompare($1.artistName) == .orderedAscending
            }
        )
        return resolvedPages
    }

    func page(for brand: ArtistPageBrand, artistName: String) -> ArtistPage {
        switch ArtistPageCatalogResolver.resolve(name: artistName, brand: brand, pages: pages) {
        case .found(let page): return page
        case .missing, .ambiguous:
            return versionedDraft(brand: brand, artistName: artistName.trimmingCharacters(in: .whitespacesAndNewlines))
        }
    }

    private func versionedDraft(brand: ArtistPageBrand, artistName: String) -> ArtistPage {
        var draft = ArtistPage.draft(brand: brand, artistName: artistName)
        let related = brand == .nicma ? ["nicma-nicma-music", "nicma-nicma-studio"].map { id in
            pages.first(where: { $0.id == id })?.mutationVersion?.source
                ?? ArtistPageExpectedDocument(id: id, exists: false, fingerprint: nil)
        } : []
        draft.mutationVersion = .init(source: .init(id: draft.id, exists: false, fingerprint: nil),
                                     baselineName: artistName, related: related, storedName: nil, storedSlug: nil,
                                     createdAtSeconds: nil, createdAtNanoseconds: nil)
        return draft
    }

    func canEdit(_ page: ArtistPage, user: User?) -> Bool {
        guard let user else { return false }
        if user.isPlatformOwner {
            return true
        }

        guard let userId = user.id, !userId.isEmpty else { return false }
        return page.editorUids.contains(userId)
    }

    func save(_ page: ArtistPage) async throws {
        try await service.save(page: page)
    }

    func renameAndSave(previousPage: ArtistPage, updatedPage: ArtistPage) async throws {
        try await service.renameAndSave(previousPage: previousPage, updatedPage: updatedPage)
    }

    func delete(_ page: ArtistPage) async throws {
        try await service.delete(page: page)
    }

    private func startObserving() {
        stopObserving?()
        stopObserving = service.observePages { [weak self] result in
            guard let store = self else { return }

            switch result {
            case .success(let remotePages):
                let merged = store.merge(remotePages: remotePages)
                store.pages = merged
                store.lastErrorMessage = nil
            case .failure(let error):
                store.lastErrorMessage = error.localizedDescription
            }
        }
    }

    private func merge(remotePages: [ArtistPage]) -> [ArtistPage] {
        var pagesByID: [String: ArtistPage] = [:]

        for page in remotePages {
            if let existing = pagesByID[page.slug] {
                pagesByID[page.slug] = resolvedPreferredPage(between: existing, and: page)
            } else {
                pagesByID[page.slug] = page
            }
        }

        return pagesByID.values.sorted { lhs, rhs in
            if lhs.brand != rhs.brand {
                return lhs.brand.rawValue < rhs.brand.rawValue
            }
            return lhs.artistName.localizedCaseInsensitiveCompare(rhs.artistName) == .orderedAscending
        }
    }

    private func resolvedPreferredPage(between lhs: ArtistPage, and rhs: ArtistPage) -> ArtistPage {
        if lhs.updatedAt != rhs.updatedAt {
            return lhs.updatedAt > rhs.updatedAt ? lhs : rhs
        }
        if lhs.isPlaceholder != rhs.isPlaceholder {
            return lhs.isPlaceholder ? rhs : lhs
        }
        return lhs
    }
}

private extension String {
    var trimmedNilIfEmpty: String? {
        let trimmed = trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}
