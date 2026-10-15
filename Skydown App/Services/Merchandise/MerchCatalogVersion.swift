import Foundation
import CryptoKit
import FirebaseFirestore

// Local concurrency tokens only; never written into public catalog documents.
enum MerchCatalogVersion {
    static func token(_ data: [String: Any]?) -> String? {
        guard let data, let normalized = try? normalize(data),
              let encoded = try? JSONSerialization.data(withJSONObject: normalized, options: [.sortedKeys, .fragmentsAllowed]) else { return nil }
        return SHA256.hash(data: encoded).map { String(format: "%02x", $0) }.joined()
    }

    private static func normalize(_ value: Any) throws -> Any {
        switch value {
        case let timestamp as Timestamp:
            return ["$timestamp": [String(timestamp.seconds), String(timestamp.nanoseconds)]]
        case let point as GeoPoint:
            return ["$geopoint": [point.latitude, point.longitude]]
        case let reference as DocumentReference:
            return ["$reference": reference.path]
        case let data as Data:
            return ["$bytes": data.base64EncodedString()]
        case let dictionary as [String: Any]:
            return try dictionary.mapValues { try normalize($0) }
        case let array as [Any]:
            return try array.map { try normalize($0) }
        case let string as String: return string
        case let number as NSNumber: return number
        case is NSNull: return NSNull()
        default:
            throw NSError(domain: "MerchCatalog", code: 422,
                userInfo: [NSLocalizedDescriptionKey: "Unbekanntes Katalogformat. Bitte neu laden."])
        }
    }

    static func requireUnchanged(_ data: [String: Any]?, expected: String?) throws {
        guard let expected, token(data) == expected else {
            throw NSError(domain: "MerchCatalog", code: 409,
                userInfo: [NSLocalizedDescriptionKey: "Dieser Eintrag oder seine Kosten wurden inzwischen geändert. Deine Änderungen wurden nicht gespeichert. Bitte Editor schließen und neu öffnen."])
        }
    }
}
