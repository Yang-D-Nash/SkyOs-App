import Foundation
import CryptoKit

/// SDK-free, type-preserving local CAS encoding. Tokens are not a persisted cross-platform format.
indirect enum ArtistPageDocumentValue {
    case map([String: ArtistPageDocumentValue]), array([ArtistPageDocumentValue])
    case string(String), boolean(Bool), number(type: String, value: String), null
    case timestamp(seconds: Int64, nanoseconds: Int32), geopoint(latitude: String, longitude: String)
    case reference(String), bytes(String)

    var fingerprint: String? {
        guard let data = try? JSONSerialization.data(withJSONObject: tagged, options: [.sortedKeys, .fragmentsAllowed]) else { return nil }
        return SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }

    private var tagged: Any {
        switch self {
        case .map(let values): return ["map": values.mapValues(\.tagged)]
        case .array(let values): return ["array": values.map(\.tagged)]
        case .string(let value): return ["string": value]
        case .boolean(let value): return ["boolean": value]
        case .number(let type, let value): return ["number": [type, value]]
        case .null: return ["null": true]
        case .timestamp(let seconds, let nanos): return ["timestamp": [String(seconds), String(nanos)]]
        case .geopoint(let lat, let lon): return ["geopoint": [lat, lon]]
        case .reference(let value): return ["reference": value]
        case .bytes(let value): return ["bytes": value]
        }
    }
}
