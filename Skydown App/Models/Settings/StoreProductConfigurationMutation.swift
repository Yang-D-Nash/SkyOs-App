import Foundation
import CoreFoundation

enum StoreProductConfigurationMutation {
    static func same(_ lhs: Any?, _ rhs: Any?) -> Bool {
        if lhs == nil || rhs == nil { return lhs == nil && rhs == nil }
        if let a = lhs as? [String: Any], let b = rhs as? [String: Any] {
            return Set(a.keys) == Set(b.keys) && a.keys.allSatisfy { same(a[$0], b[$0]) }
        }
        if let a = lhs as? [Any], let b = rhs as? [Any] { return a.count == b.count && zip(a, b).allSatisfy { same($0, $1) } }
        if let a = lhs as? String, let b = rhs as? String { return a.utf16.elementsEqual(b.utf16) }
        if let a = lhs as? NSNumber, let b = rhs as? NSNumber {
            return CFGetTypeID(a) == CFGetTypeID(b) && String(cString: a.objCType) == String(cString: b.objCType) && a == b
        }
        guard let a = lhs as? NSObject, let b = rhs as? NSObject else { return false }
        return type(of: a) == type(of: b) && a.isEqual(b)
    }
    static func prepare(current: [String: Any]?, expected: [String: Any]?, draft: StoreProductConfiguration) throws -> [String: Any] {
        guard same(current, expected) else { throw error("Abo-Konfiguration inzwischen geändert. Entwurf prüfen und Serverstand neu laden.") }
        if let issue = draft.issue { throw error(issue) }
        var result = current ?? [:]
        draft.normalized.values.forEach { result[$0.key] = $0.value }; result["enabled"] = draft.enabled
        return result
    }
    private static func error(_ message: String) -> NSError { NSError(domain: "StoreProductConfiguration", code: 409, userInfo: [NSLocalizedDescriptionKey: message]) }
}
