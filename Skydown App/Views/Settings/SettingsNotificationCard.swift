import SwiftUI

/// Value-only presentation: system authorization is never simulated by a local toggle.
struct SettingsNotificationCard: View {
    let state: NotificationPermissionState
    let isBusy: Bool
    let requestFailed: Bool
    let colorScheme: ColorScheme
    let onAction: () -> Void

    private var status: (String, String, String) {
        switch state {
        case .checking: return ("checking", "Status wird geladen", "Die Berechtigung wird mit iOS abgeglichen.")
        case .notRequested: return ("not_requested", "Noch nicht angefragt", "Du entscheidest, ob diese App dir Mitteilungen senden darf.")
        case .denied: return ("denied", "In iOS deaktiviert", "Du kannst Mitteilungen für diese App in den iOS-Einstellungen erlauben.")
        case .authorized: return ("authorized", "In iOS erlaubt", "Darstellung, Töne und Vorschauen verwaltest du in den iOS-Einstellungen.")
        case .quiet: return ("quiet", "Leise oder eingeschränkt erlaubt", "Die Berechtigung ist vorhanden, sichtbare Hinweise können eingeschränkt sein. Prüfe die iOS-Einstellungen.")
        case .temporary: return ("temporary", "Vorübergehend erlaubt", "iOS hat Mitteilungen nur vorübergehend erlaubt.")
        case .unknown: return ("unknown", "Status nicht verfügbar", "Prüfe die Mitteilungseinstellungen für diese App in iOS.")
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
            AppNotificationSettingsEntry()
            Text(AppLocalized.text("settings.notifications.title", fallback: "Benachrichtigungen"))
                .font(.inter(.headline)).foregroundStyle(AppColors.text(for: colorScheme))
                .accessibilityAddTraits(.isHeader)
            SkydownStatePanel(
                title: AppLocalized.text("settings.notifications.state.\(status.0)", fallback: status.1),
                message: AppLocalized.text("settings.notifications.detail.\(status.0)", fallback: status.2),
                colorScheme: colorScheme, systemImage: state == .denied ? "bell.slash" : "bell.badge",
                isLoading: state == .checking || isBusy,
                tone: state == .denied || state == .unknown ? .warning : .neutral
            )
            Text(AppLocalized.text("settings.settings_notification_card.system_permission_alone_doesn", fallback: "Die Systemerlaubnis allein bestätigt keinen Pushversand. Deine Kategorien und die Serverfreigabe gelten zusätzlich."))
                .font(.inter(.caption)).foregroundStyle(AppColors.secondaryText(for: colorScheme))
            if requestFailed {
                SkydownStatePanel(title: AppLocalized.text("notifications.status.permission_error", fallback: "Permission request not confirmed"),
                    message: AppLocalized.text("notifications.status.permission_error_detail", fallback: "Check system notification settings before trying again."),
                    colorScheme: colorScheme, tone: .error)
            }
            if state != .checking && !isBusy {
                SkydownBrandActionButton(
                    title: AppLocalized.text(state == .notRequested ? "settings.notifications.allow" : "settings.notifications.manage",
                        fallback: state == .notRequested ? "Mitteilungen erlauben" : "In iOS verwalten"),
                    systemImage: state == .notRequested ? "bell" : "arrow.up.forward.app",
                    accent: AppColors.accent(for: colorScheme), colorScheme: colorScheme,
                    role: state == .notRequested ? .primary : .muted, action: onAction
                ).accessibilityIdentifier("settings.notifications.action")
            }
        }.accessibilityIdentifier("settings.notifications.status")
    }
}
