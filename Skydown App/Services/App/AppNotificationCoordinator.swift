import Combine
import FirebaseAuth
import FirebaseFunctions
import FirebaseMessaging
import UserNotifications

@MainActor
final class AppNotificationCoordinator: NSObject, ObservableObject, UNUserNotificationCenterDelegate {
    static let shared = AppNotificationCoordinator()
    @Published private(set) var uid: String?
    @Published var showCenter = false
    @Published private(set) var pendingEventID: String?
    @Published private(set) var hasIncoming = false
    private var pendingUID: String?
    private var authHandle: AuthStateDidChangeListenerHandle?
    private let defaults = UserDefaults.standard
    private var syncing = false
    private var lastSyncKey = ""
    private var lastSyncAt = Date.distantPast
    private var generation: Int { defaults.integer(forKey: "notifications.generation") }
    private func advanceGeneration() { defaults.set(generation + 1, forKey: "notifications.generation"); lastSyncKey = "" }
    private var installation: String {
        if let value = defaults.string(forKey: "notifications.installation") { return value }
        let value = UUID().uuidString; defaults.set(value, forKey: "notifications.installation"); return value
    }
    func start() {
        guard authHandle == nil else { return }
        UNUserNotificationCenter.current().delegate = self
        authHandle = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            let next = user?.isAnonymous == false ? user?.uid : nil
            Task { @MainActor in await self?.accountChanged(next) }
        }
    }
    private func accountChanged(_ next: String?) async {
        let old = uid
        if old != next {
            advanceGeneration()
            showCenter = false; hasIncoming = false
            UNUserNotificationCenter.current().removeAllDeliveredNotifications()
            uid = next
            if let old { await revoke(uid: old) }
        }
        if let next, pendingUID == next { showCenter = true }
        else if next != nil { pendingEventID = nil; pendingUID = nil }
        await syncDevice()
    }
    private func revoke(uid: String) async {
        guard let token = defaults.string(forKey: "notifications.lastToken") else { return }
        let payload: [String: Any] = ["action": "revoke", "uid": uid, "token": token, "installation": installation, "generation": generation]
        defaults.set(payload, forKey: "notifications.pendingRevoke")
        await flushRevocation()
    }
    private func flushRevocation() async {
        guard let payload = defaults.dictionary(forKey: "notifications.pendingRevoke") else { return }
        do {
            _ = try await Functions.functions(region: "us-central1").invokeCallable("notificationsV1", payload: payload)
            if defaults.dictionary(forKey: "notifications.pendingRevoke")?["generation"] as? Int == payload["generation"] as? Int {
                defaults.removeObject(forKey: "notifications.pendingRevoke")
            }
        } catch { /* Persist until a later explicit session/foreground refresh, even signed out. */ }
    }
    func syncDevice() async {
        guard !syncing else { return }; syncing = true
        defer { syncing = false }
        await flushRevocation()
        guard let user = Auth.auth().currentUser, !user.isAnonymous, user.uid == uid else { return }
        let currentUID = user.uid
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        guard [.authorized, .provisional, .ephemeral].contains(settings.authorizationStatus) else {
            if lastSyncKey == "disabled:\(currentUID)" && Date().timeIntervalSince(lastSyncAt) < 21600 { return }
            advanceGeneration()
            await revoke(uid: currentUID)
            lastSyncKey = "disabled:\(currentUID)"; lastSyncAt = Date(); return
        }
        do {
            let token = try await Messaging.messaging().token()
            guard Auth.auth().currentUser?.uid == currentUID else { return }
            let key = "\(currentUID)|\(token)"
            if key == lastSyncKey && Date().timeIntervalSince(lastSyncAt) < 21600 { return }
            advanceGeneration()
            let currentGeneration = generation
            defaults.set(token, forKey: "notifications.lastToken")
            _ = try await Functions.functions(region: "us-central1").invokeCallable("notificationsV1", payload:
                ["action": "register", "uid": currentUID, "token": token, "platform": "ios", "installation": installation, "generation": currentGeneration])
            guard Auth.auth().currentUser?.uid == currentUID, generation == currentGeneration else { return }
            lastSyncKey = key; lastSyncAt = Date()
        } catch { /* No polling; next explicit permission/session refresh retries. */ }
    }
    func open() { pendingEventID = nil; pendingUID = nil; hasIncoming = false; showCenter = true }
    private func accept(_ values: [AnyHashable: Any]) {
        guard values["type"] as? String == "skyos_notification", values["v"] as? String == "1",
              let id = values["eventId"] as? String, id.range(of: "^[a-f0-9]{64}$", options: .regularExpression) != nil,
              let owner = values["uid"] as? String, owner.range(of: "^[A-Za-z0-9_-]{1,128}$", options: .regularExpression) != nil else { return }
        pendingEventID = id; pendingUID = owner
        if owner == uid { showCenter = true; hasIncoming = false }
    }
    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void) {
        let values = response.notification.request.content.userInfo
        Task { @MainActor in self.accept(values); completionHandler() }
    }
    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        let values = notification.request.content.userInfo
        if values["type"] as? String == "skyos_notification" {
            Task { @MainActor in
                if values["uid"] as? String == self.uid { self.hasIncoming = true }
                completionHandler([]) // Live content / local bell instead of duplicate foreground banners.
            }
        } else { completionHandler([.banner, .sound]) }
    }
}
