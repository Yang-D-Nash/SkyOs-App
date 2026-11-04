import Foundation
import Security
import CryptoKit

/// One unresolved intent per owner. Never silently discard it after an ambiguous response.
final class KeychainDirectOrderJournal: DirectOrderJournalPersisting {
    private static let lock = NSLock()
    private let service = "com.skydown.direct-order.v1"
    private func query(_ owner: String) -> [String: Any] {
        [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: service,
         kSecAttrAccount as String: owner, kSecAttrSynchronizable as String: false]
    }
    func load(owner: String) throws -> DirectOrderIntent? {
        var request = query(owner)
        request[kSecReturnData as String] = true
        request[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: CFTypeRef?
        let status = SecItemCopyMatching(request as CFDictionary, &result)
        if status == errSecItemNotFound { return nil }
        guard status == errSecSuccess, let data = result as? Data, data.count <= 262144 else {
            throw DirectOrderJournalFailure.conflictingIntent
        }
        return try JSONDecoder().decode(DirectOrderIntent.self, from: data)
    }
    func save(_ intent: DirectOrderIntent) throws {
        let data = try JSONEncoder().encode(intent)
        guard data.count <= 262144 else { throw DirectOrderJournalFailure.conflictingIntent }
        let attributes: [String: Any] = [kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly]
        let status = SecItemUpdate(query(intent.owner) as CFDictionary, attributes as CFDictionary)
        if status == errSecSuccess { return }
        guard status == errSecItemNotFound else { throw DirectOrderJournalFailure.conflictingIntent }
        guard SecItemAdd(query(intent.owner).merging(attributes) { _, new in new } as CFDictionary, nil) == errSecSuccess else {
            throw DirectOrderJournalFailure.conflictingIntent
        }
    }
    func remove(owner: String) throws {
        let status = SecItemDelete(query(owner) as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else { throw DirectOrderJournalFailure.conflictingIntent }
    }
    static func removeDeletedOwner(_ owner: String) throws {
        lock.lock(); defer { lock.unlock() }
        try KeychainDirectOrderJournal().remove(owner: owner)
    }
    static func complete(owner: String, orderID: String) throws {
        lock.lock(); defer { lock.unlock() }
        let adapter = KeychainDirectOrderJournal()
        guard let intent = try adapter.load(owner: owner) else { throw DirectOrderJournalFailure.conflictingIntent }
        let expected = try expectedOrderID(owner: owner, requestID: intent.requestID)
        guard orderID == expected else { throw DirectOrderJournalFailure.conflictingIntent }
        try DirectOrderJournal(persistence: adapter).release(owner: owner, requestID: intent.requestID, persistCartCompletion: {})
    }
    static func expectedOrderID(owner: String, requestID: UUID) throws -> String {
        let data = try JSONSerialization.data(withJSONObject: [owner, requestID.uuidString.lowercased()], options: [.withoutEscapingSlashes])
        return "direct_" + SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }
    static func prepare(owner: String, payload: [String: Any]) throws -> DirectOrderIntent {
        lock.lock(); defer { lock.unlock() }
        let bytes = try JSONSerialization.data(withJSONObject: payload, options: [.sortedKeys])
        return try DirectOrderJournal(persistence: KeychainDirectOrderJournal()).reserve(owner: owner, payload: bytes)
    }
}
