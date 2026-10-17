import Foundation
import Security

/// Device-local, non-synchronizing Keychain entry, readable only while unlocked.
@MainActor
final class KeychainCheckoutResumePersistence: CheckoutResumePersisting {
    private let service = "com.skydown.checkout-resume.v1"
    private let maximumBytes = 524_288

    private func query(_ uid: String) -> [String: Any] {
        [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: service,
         kSecAttrAccount as String: uid, kSecAttrSynchronizable as String: false]
    }

    func load(uid: String) throws -> CheckoutResumeRecord? {
        var request = query(uid)
        request[kSecReturnData as String] = true
        request[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: CFTypeRef?
        let status = SecItemCopyMatching(request as CFDictionary, &result)
        if status == errSecItemNotFound { return nil }
        guard status == errSecSuccess, let data = result as? Data, data.count <= maximumBytes else {
            throw CheckoutResumeFailure.storage
        }
        let record = try JSONDecoder().decode(CheckoutResumeRecord.self, from: data)
        guard record.schema == 1, record.ownerUID == uid, record.cart.count <= 100,
              (record.pending?.count ?? 0) <= 100 else { throw CheckoutResumeFailure.invalidRecord }
        return record
    }

    func save(_ record: CheckoutResumeRecord) throws {
        guard record.schema == 1, !record.ownerUID.isEmpty, record.cart.count <= 100,
              (record.pending?.count ?? 0) <= 100 else { throw CheckoutResumeFailure.invalidRecord }
        let data = try JSONEncoder().encode(record)
        guard data.count <= maximumBytes else { throw CheckoutResumeFailure.storage }
        let attributes: [String: Any] = [kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly]
        let status = SecItemUpdate(query(record.ownerUID) as CFDictionary, attributes as CFDictionary)
        if status == errSecSuccess { return }
        guard status == errSecItemNotFound else { throw CheckoutResumeFailure.storage }
        let request = query(record.ownerUID).merging(attributes) { _, new in new }
        guard SecItemAdd(request as CFDictionary, nil) == errSecSuccess else { throw CheckoutResumeFailure.storage }
    }

    func remove(uid: String) throws {
        let status = SecItemDelete(query(uid) as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else { throw CheckoutResumeFailure.storage }
    }
}
