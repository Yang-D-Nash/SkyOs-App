import SwiftUI

struct SettingsAdminCapabilities: View {
    let colorScheme: ColorScheme
    @Binding var canManageMusicCatalog: Bool
    @Binding var canManageVideoCatalog: Bool
    @Binding var canModerateProfiles: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
            Text(AppLocalized.text("settings.owner_control.assigned_functions", fallback: "Assigned functions"))
                .font(.inter(.subheadline).weight(.semibold))
                .foregroundColor(AppColors.text(for: colorScheme))

            SettingsToggleCard(
                colorScheme: colorScheme,
                title: "Music verwalten",
                subtitle: "Beats, Releases und Upload-Freigaben pflegen.",
                isOn: $canManageMusicCatalog
            )

            SettingsToggleCard(
                colorScheme: colorScheme,
                title: "Video verwalten",
                subtitle: "Video Hub, Uploads und Home-Highlights steuern.",
                isOn: $canManageVideoCatalog
            )

            SettingsToggleCard(
                colorScheme: colorScheme,
                title: "Profile moderieren",
                subtitle: "Profile und Galerie-Inhalte für Support und Moderation einsehen.",
                isOn: $canModerateProfiles
            )
        }
    }
}
