import Foundation
import Security

struct DeviceKeychainStorage: AttemptStorage {
    private func query(service: String, account: String) -> [CFString: Any] {
        [kSecClass: kSecClassGenericPassword, kSecAttrService: service,
         kSecAttrAccount: account, kSecAttrSynchronizable: false]
    }
    func lookup(service: String, account: String) -> JournalLookup {
        var request = query(service: service, account: account)
        request[kSecReturnAttributes] = true
        request[kSecMatchLimit] = kSecMatchLimitOne
        switch SecItemCopyMatching(request as CFDictionary, nil) {
        case errSecSuccess: return .found
        case errSecItemNotFound: return .missing
        default: return .unavailable
        }
    }
    func insert(service: String, account: String, data: Data) -> JournalInsert {
        var request = query(service: service, account: account)
        request[kSecAttrAccessible] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        request[kSecValueData] = data
        switch SecItemAdd(request as CFDictionary, nil) {
        case errSecSuccess: return .inserted
        case errSecDuplicateItem: return .duplicate
        default: return .unavailable
        }
    }
}
