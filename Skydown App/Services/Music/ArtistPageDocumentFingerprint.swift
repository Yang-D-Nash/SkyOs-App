import Foundation
import CoreFoundation
import FirebaseFirestore

/// Exact snapshot fingerprint, including seconds/nanoseconds. Never serialized into page data.
enum ArtistPageDocumentFingerprint {
    static func token(_ data: [String: Any]?) -> String? {
        guard let data, let value = try? normalize(data) else { return nil }
        return value.fingerprint
    }

    static func expected(_ document: DocumentSnapshot) -> ArtistPageExpectedDocument {
        .init(id: document.documentID, exists: document.exists, fingerprint: token(document.data()))
    }

    static func version(_ document: DocumentSnapshot, displayedName: String) -> ArtistPageMutationVersion {
        let data = document.data() ?? [:]
        let timestamp = data["createdAt"] as? Timestamp
        let names = data["catalogArtistNames"] as? [String]
        return .init(source: expected(document), baselineName: displayedName, related: [],
                     storedName: data["artistName"] as? String, storedSlug: data["slug"] as? String,
                     createdAtSeconds: timestamp?.seconds, createdAtNanoseconds: timestamp?.nanoseconds,
                     storedCatalogArtistNames: names,
                     catalogIdentityMalformed: data.keys.contains("catalogArtistNames") && (names == nil || !ArtistCatalogIdentity.isValid(names ?? [])))
    }

    static func matches(_ current: [String: Any]?, desired: [String: Any]) -> Bool {
        guard let current else { return false }
        let fields = desired.filter { $0.key != "updatedAt" }
        var projection: [String: Any] = [:]
        for key in fields.keys {
            guard let value = current[key] else { return false }
            projection[key] = value
        }
        guard let desiredToken = token(fields) else { return false }
        return token(projection) == desiredToken
    }

    private static func normalize(_ value: Any) throws -> ArtistPageDocumentValue {
        switch value {
        case let timestamp as Timestamp: return .timestamp(seconds: timestamp.seconds, nanoseconds: timestamp.nanoseconds)
        case let point as GeoPoint: return .geopoint(latitude: String(point.latitude), longitude: String(point.longitude))
        case let reference as DocumentReference: return .reference(reference.path)
        case let data as Data: return .bytes(data.base64EncodedString())
        case let dictionary as [String: Any]: return .map(try dictionary.mapValues { try normalize($0) })
        case let array as [Any]: return .array(try array.map { try normalize($0) })
        case let string as String: return .string(string)
        case let number as NSNumber:
            if CFGetTypeID(number) == CFBooleanGetTypeID() { return .boolean(number.boolValue) }
            return .number(type: String(cString: number.objCType), value: number.stringValue)
        case is NSNull: return .null
        default: throw ArtistPageMutationFailure.missingBaseline
        }
    }
}
