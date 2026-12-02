import SwiftUI

/// Account identity and draft feedback only; no role or save decisions.
struct SettingsAdminAccountHeader: View {
    let username: String
    let email: String
    let roleTitle: String
    let isCurrentUser: Bool
    let isSaving: Bool
    let hasPendingChanges: Bool
    let hasSaved: Bool
    let colorScheme: ColorScheme

    var body: some View {
        SkydownWorldSectionHeader(colorScheme: colorScheme, section: "22KYDWN / ACCOUNT",
            title: username, message: email, world: .administration, role: .workspace) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: SkydownLayout.stackSpacingMicro) { badges }
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) { badges }
            }
        }
        .textSelection(.enabled)
        .background(alignment: .top) { SkydownCinemaHorizon(colorScheme: colorScheme, world: .administration).allowsHitTesting(false) }
    }

    @ViewBuilder private var badges: some View {
        SettingsBadge(text: roleTitle, colorScheme: colorScheme)
        if isCurrentUser { SettingsBadge(text: "Du", colorScheme: colorScheme) }
        if isSaving {
            SettingsBadge(text: "Speichert...", colorScheme: colorScheme)
        } else if hasPendingChanges {
            SettingsBadge(text: "Entwurf", colorScheme: colorScheme)
        } else if hasSaved {
            SettingsBadge(text: "Gespeichert", colorScheme: colorScheme)
        }
    }
}
