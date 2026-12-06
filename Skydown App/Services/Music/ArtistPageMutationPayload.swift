import Foundation
import FirebaseFirestore

enum ArtistPageMutationPayload {
    static func make(_ page: ArtistPage, destinationID: String, version: ArtistPageMutationVersion,
                     plan: ArtistPageCatalogSavePlan) -> [String: Any] {
        let name = page.artistName.trimmingCharacters(in: .whitespacesAndNewlines)
        let unchangedName = name == version.baselineName.trimmingCharacters(in: .whitespacesAndNewlines)
        let createdAt: Timestamp
        if let seconds = version.createdAtSeconds, let nanos = version.createdAtNanoseconds {
            createdAt = Timestamp(seconds: seconds, nanoseconds: nanos)
        } else { createdAt = Timestamp(date: page.createdAt) }
        var payload: [String: Any] = [
            "slug": version.storedSlug ?? String(destinationID.dropFirst(page.brand.rawValue.count + 1)),
            "brand": page.brand.rawValue,
            "artistName": unchangedName ? (version.storedName ?? name) : name,
            "tagline": clean(page.tagline), "bio": clean(page.bio),
            "profileImageURL": clean(page.profileImageURL), "heroImageURL": clean(page.heroImageURL),
            "heroVideoURL": clean(page.heroVideoURL), "instagramURL": clean(page.instagramURL),
            "spotifyURL": clean(page.spotifyURL), "youtubeURL": clean(page.youtubeURL),
            "studioPriceList": page.studioPriceList.map { item in
                ["title": item.title.trimmingCharacters(in: .whitespacesAndNewlines),
                 "detail": item.detail.trimmingCharacters(in: .whitespacesAndNewlines),
                 "price": item.price.trimmingCharacters(in: .whitespacesAndNewlines)]
            }.filter { $0.values.allSatisfy { !$0.isEmpty } },
            "editorUids": Set(page.editorUids.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }).sorted(),
            "createdAt": createdAt, "updatedAt": FieldValue.serverTimestamp()
        ]
        if let names = plan.catalogArtistNames { payload["catalogArtistNames"] = names }
        return payload
    }

    /// Same field list as `validArtistPagePayload` in firestore.rules. A merge write keeps every other
    /// field, and `hasOnly` then rejects the whole save. Android: `ArtistPageMutationPayload.allowedKeys`.
    static let allowedKeys: Set<String> = [
        "slug", "brand", "artistName", "catalogArtistNames", "tagline", "bio", "profileImageURL",
        "heroImageURL", "heroVideoURL", "instagramURL", "spotifyURL", "youtubeURL", "studioPriceList",
        "editorUids", "createdAt", "updatedAt"
    ]

    /// Deletes legacy fields (e.g. `instagram`, `instagramUrl`) that the rules no longer allow.
    static func removingLegacyFields(_ payload: [String: Any], existing: [String: Any]?) -> [String: Any] {
        var result = payload
        for key in (existing ?? [:]).keys where !allowedKeys.contains(key) { result[key] = FieldValue.delete() }
        return result
    }

    static func mirrorID(for page: ArtistPage) -> String? {
        guard page.brand == .nicma else { return nil }
        switch page.mutationVersion?.source.id ?? page.id {
        case "nicma-nicma-music": return "nicma-nicma-studio"
        case "nicma-nicma-studio": return "nicma-nicma-music"
        default: return nil
        }
    }

    static func mirror(_ page: ArtistPage) -> [String: Any] {
        ["instagramURL": clean(page.instagramURL), "spotifyURL": clean(page.spotifyURL),
         "youtubeURL": clean(page.youtubeURL), "updatedAt": FieldValue.serverTimestamp()]
    }

    private static func clean(_ value: String?) -> Any {
        let result = value?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return result.isEmpty ? NSNull() : result
    }
}
