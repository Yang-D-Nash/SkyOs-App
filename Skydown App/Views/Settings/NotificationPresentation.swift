import SwiftUI

struct NotificationPresentation: ViewModifier {
    @ObservedObject private var coordinator = AppNotificationCoordinator.shared
    @Environment(\.scenePhase) private var scenePhase
    func body(content: Content) -> some View {
        content.onChange(of: scenePhase) { _, phase in
            if phase == .active { Task { await coordinator.syncDevice() } }
        }
    }
}

struct AppNotificationSettingsEntry: View {
    @ObservedObject private var coordinator = AppNotificationCoordinator.shared
    var body: some View {
        Button(action: coordinator.open) {
            Label(coordinator.hasIncoming ? AppLocalized.text("notifications.status.entry_new", fallback: "New notifications and categories") : AppLocalized.text("notifications.status.entry", fallback: "Notifications and categories"),
                systemImage: coordinator.hasIncoming ? "bell.badge" : "bell")
        }
    }
}
