import Foundation

/// Remembers the signed-in user's own chat profile (handle, name, disabled flag) per account
/// on this device, so Chats open without waiting for the profile callable. Nothing about other
/// people is stored. The server answer always replaces the cached value; realtime access stays
/// governed by the Firestore rules.
struct DirectChatProfileCache {
    private let key: String
    private let defaults: UserDefaults

    init(uid: String, defaults: UserDefaults = .standard) {
        key = "directChat.ownProfile.v1.\(uid)"
        self.defaults = defaults
    }

    func load() -> DirectChatProfile? {
        guard let value = defaults.dictionary(forKey: key),
              let handle = value["handle"] as? String, let name = value["name"] as? String else { return nil }
        return DirectChatProfile(handle: handle, name: name, disabled: value["disabled"] as? Bool ?? false)
    }

    func save(_ profile: DirectChatProfile?) {
        guard let profile else { defaults.removeObject(forKey: key); return }
        defaults.set(["handle": profile.handle, "name": profile.name, "disabled": profile.disabled], forKey: key)
    }
}
