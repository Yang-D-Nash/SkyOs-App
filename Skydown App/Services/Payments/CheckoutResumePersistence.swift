import Foundation
import Security

/// Device-local, non-synchronizing Keychain entry, readable only while unlocked.
@MainActor
final class KeychainCheckoutResumePersistence: CheckoutResumePersisting {
    private let service = "com.skydown.checkout-resume.v1"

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
        guard status == errSecSuccess, let data = result as? Data else {
            throw CheckoutResumeFailure.storage
        }
        return try CheckoutResumeCodec.decode(data, uid: uid)
    }

    func save(_ record: CheckoutResumeRecord) throws {
        let data = try CheckoutResumeCodec.encode(record)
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
