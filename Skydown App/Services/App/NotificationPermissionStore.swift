import Combine
import UIKit
import UserNotifications

@MainActor
final class NotificationPermissionStore: ObservableObject {
    static let shared = NotificationPermissionStore()
    @Published private(set) var authorizationStatus: UNAuthorizationStatus = .notDetermined
    @Published private(set) var isRequestingAuthorization = false
    @Published private(set) var authorizationRequestFailed = false
    @Published private(set) var permissionState: NotificationPermissionState = .checking
    private let center: UNUserNotificationCenter
    private var refreshGeneration = 0

    init(center: UNUserNotificationCenter = .current()) {
        self.center = center
        Task { await refresh() }
    }

    var notificationsEnabled: Bool {
        switch authorizationStatus {
        case .authorized, .provisional, .ephemeral: return true
        case .notDetermined, .denied: return false
        @unknown default: return false
        }
    }

    func refresh() async {
        refreshGeneration += 1
        let generation = refreshGeneration
        let settings = await center.notificationSettings()
        guard generation == refreshGeneration else { return }
        authorizationStatus = settings.authorizationStatus
        switch settings.authorizationStatus {
        case .notDetermined: permissionState = .notRequested
        case .denied: permissionState = .denied
        case .authorized: permissionState = settings.alertSetting == .disabled ? .quiet : .authorized
        case .provisional: permissionState = .quiet
        case .ephemeral: permissionState = .temporary
        @unknown default: permissionState = .unknown
        }
        if notificationsEnabled { authorizationRequestFailed = false }
    }

    func requestAuthorizationIfNeededOnLaunch() async {
        await refresh()
        if notificationsEnabled { UIApplication.shared.registerForRemoteNotifications() }
    }

    @discardableResult
    func requestAuthorization() async -> Bool {
        guard !isRequestingAuthorization else { return false }
        isRequestingAuthorization = true
        authorizationRequestFailed = false
        defer { isRequestingAuthorization = false }
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .badge, .sound])
            await refresh()
            if granted { UIApplication.shared.registerForRemoteNotifications() }
            return granted
        } catch {
            await refresh()
            authorizationRequestFailed = true
            return false
        }
    }

    func openSystemSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }
}
