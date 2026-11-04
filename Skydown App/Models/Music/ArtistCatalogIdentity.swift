import Foundation

/// A display rename must not change public release credits or the original provider lookup.
/// History is bounded and append-only; a full/invalid history fails rather than losing links.
enum ArtistCatalogIdentity {
    static let maximumNames = 12

    static func key(_ value: String) -> String {
        let unmarked = value.decomposedStringWithCanonicalMapping.unicodeScalars.filter {
            ![.nonspacingMark, .spacingMark, .enclosingMark].contains($0.properties.generalCategory)
        }
        let lowered = String(String.UnicodeScalarView(unmarked)).lowercased(with: Locale(identifier: "en_US_POSIX"))
        let scalars = lowered.unicodeScalars.filter {
            [.uppercaseLetter, .lowercaseLetter, .titlecaseLetter, .modifierLetter, .otherLetter, .decimalNumber]
                .contains($0.properties.generalCategory)
        }
        let folded = String(String.UnicodeScalarView(scalars))
        switch folded {
        case "mave": return "mave040"
        case "dangu61": return "dangu"
        case "tangajoe": return "tangajoe007"
        case "ydnash": return "yangdnash"
        case "nicma": return "nicmamusic"
        default: return folded
        }
    }

    static func isValid(_ names: [String]) -> Bool {
        !names.isEmpty && names.count <= maximumNames && Set(names).count == names.count && names.allSatisfy {
            !$0.isEmpty && $0 == $0.trimmingCharacters(in: .whitespacesAndNewlines) &&
                $0.utf16.count <= 64 && !key($0).isEmpty
        }
    }

    static func names(current: String, preserved: [String]) -> [String] {
        var seen = Set<String>()
        return ((isValid(preserved) ? preserved : []) + [current]).filter {
            let identity = key($0)
            return !identity.isEmpty && seen.insert(identity).inserted
        }
    }

    static func lookupName(current: String, preserved: [String]) -> String {
        isValid(preserved) ? preserved[0] : current
    }

    static func preserving(previous: String, stored: [String]?, desired: String) throws -> [String]? {
        if let stored, !isValid(stored) { throw ArtistPageMutationFailure.invalidCatalogIdentity }
        let oldName = previous.trimmingCharacters(in: .whitespacesAndNewlines)
        let newName = desired.trimmingCharacters(in: .whitespacesAndNewlines)
        guard oldName != newName else { return stored }
        var result = stored ?? []
        for name in [oldName, newName] where !result.contains(where: { key($0) == key(name) }) {
            guard !name.isEmpty, name.utf16.count <= 64, !key(name).isEmpty else {
                throw ArtistPageMutationFailure.invalidCatalogIdentity
            }
            guard result.count < maximumNames else { throw ArtistPageMutationFailure.catalogHistoryFull }
            result.append(name)
        }
        return result
    }
}

/// Pure write planning is shared by ordinary save and rename; it never moves an existing address.
struct ArtistPageCatalogSavePlan {
    let destinationID: String
    let collisionID: String?
    let catalogArtistNames: [String]?

    init(version: ArtistPageMutationVersion, desiredName: String, canonicalNewID: String) throws {
        guard !version.catalogIdentityMalformed else { throw ArtistPageMutationFailure.invalidCatalogIdentity }
        destinationID = version.source.id
        let renamed = desiredName.trimmingCharacters(in: .whitespacesAndNewlines) !=
            version.baselineName.trimmingCharacters(in: .whitespacesAndNewlines)
        collisionID = renamed && canonicalNewID != version.source.id ? canonicalNewID : nil
        catalogArtistNames = try ArtistCatalogIdentity.preserving(previous: version.baselineName,
            stored: version.storedCatalogArtistNames, desired: desiredName)
    }
}
