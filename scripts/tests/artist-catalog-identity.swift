import Foundation

@main
struct ArtistCatalogIdentityChecks {
    static func version(_ name: String = "JANNO", history: [String]? = nil, malformed: Bool = false) -> ArtistPageMutationVersion {
        .init(source: .init(id: "zweizwei-janno", exists: true, fingerprint: "loaded-v1"),
              baselineName: name, related: [], storedName: name, storedSlug: "janno",
              createdAtSeconds: 42, createdAtNanoseconds: 123,
              storedCatalogArtistNames: history, catalogIdentityMalformed: malformed)
    }

    static func rejects(_ work: () throws -> Void) {
        do { try work(); preconditionFailure("Unsafe history must not produce a write plan") } catch {}
    }

    static func main() throws {
        let legacy = try ArtistPageCatalogSavePlan(version: version(), desiredName: "JANNO", canonicalNewID: "zweizwei-janno")
        precondition(legacy.destinationID == "zweizwei-janno" && legacy.collisionID == nil && legacy.catalogArtistNames == nil)
        let rename = try ArtistPageCatalogSavePlan(version: version(), desiredName: "Night Artist", canonicalNewID: "zweizwei-night-artist")
        precondition(rename.destinationID == "zweizwei-janno" && rename.collisionID == "zweizwei-night-artist")
        precondition(rename.catalogArtistNames == ["JANNO", "Night Artist"])
        let twice = try ArtistPageCatalogSavePlan(version: version("Night Artist", history: rename.catalogArtistNames),
            desiredName: "Horizon", canonicalNewID: "zweizwei-horizon")
        precondition(twice.destinationID == legacy.destinationID && twice.catalogArtistNames == ["JANNO", "Night Artist", "Horizon"])
        precondition(ArtistCatalogIdentity.lookupName(current: "Horizon", preserved: twice.catalogArtistNames!) == "JANNO")
        let back = try ArtistPageCatalogSavePlan(version: version("Horizon", history: twice.catalogArtistNames),
            desiredName: "JANNO", canonicalNewID: "zweizwei-janno")
        precondition(back.catalogArtistNames == twice.catalogArtistNames && back.collisionID == nil)
        let unchanged = try ArtistPageCatalogSavePlan(version: version("Horizon", history: twice.catalogArtistNames),
            desiredName: "Horizon", canonicalNewID: "zweizwei-horizon")
        precondition(unchanged.catalogArtistNames == twice.catalogArtistNames && unchanged.collisionID == nil)

        let canon = try ArtistCatalogIdentity.preserving(previous: "MAVE040", stored: nil, desired: "Mave")
        precondition(canon == ["MAVE040"])
        precondition(ArtistCatalogIdentity.names(current: "Mave", preserved: canon!) == ["MAVE040"])
        for (left, right) in [("DANGU61", "Dangu"), ("Tangajoe", "Tangajoe007"), ("Y D.Nash", "Yang D. Nash"),
                              ("Nicma", "NICMA MUSIC"), ("J3r-ry", "J3rry"), ("Beyoncé", "Beyonce")] {
            precondition(ArtistCatalogIdentity.key(left) == ArtistCatalogIdentity.key(right))
        }
        precondition(!ArtistCatalogIdentity.key("Horizon").isEmpty)
        precondition(ArtistCatalogIdentity.key("Artist") != ArtistCatalogIdentity.key("Artist Two"))
        precondition(ArtistCatalogIdentity.key("Straße") == "straße")
        precondition(ArtistCatalogIdentity.key("Straße") != ArtistCatalogIdentity.key("Strasse"))
        precondition(ArtistCatalogIdentity.key("𠀋-Artist") == "𠀋artist")
        precondition(ArtistCatalogIdentity.names(current: "Visible", preserved: ["bad", "bad"]) == ["Visible"])
        precondition(ArtistCatalogIdentity.lookupName(current: "Visible", preserved: ["bad", "bad"]) == "Visible")

        for invalid in [[], [" "], ["bad", "bad"], [" name"], [String(repeating: "x", count: 65)], ["?!"]] {
            precondition(!ArtistCatalogIdentity.isValid(invalid))
            rejects { _ = try ArtistCatalogIdentity.preserving(previous: "JANNO", stored: invalid, desired: "New") }
        }
        rejects { _ = try ArtistPageCatalogSavePlan(version: version(malformed: true), desiredName: "New", canonicalNewID: "zweizwei-new") }
        rejects { _ = try ArtistCatalogIdentity.preserving(previous: "JANNO", stored: nil, desired: String(repeating: "😀", count: 33)) }
        let full = (0..<12).map { "Artist \($0)" }
        precondition(ArtistCatalogIdentity.isValid(full))
        rejects { _ = try ArtistCatalogIdentity.preserving(previous: "Artist 11", stored: full, desired: "Thirteenth") }
        let retainedFull = try ArtistCatalogIdentity.preserving(previous: "Artist 11", stored: full, desired: "Artist 0")
        precondition(retainedFull == full)
        print("Swift artist catalogue identity: stable ID, legacy no-schema save, repeated rename/back, original lookup, canonical aliases, malformed/full history checks passed. Memory only.")
    }
}
