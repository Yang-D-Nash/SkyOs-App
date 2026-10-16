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
        SkydownActionGroup {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
                Text(username)
                    .font(AppTypography.cardTitle)
                    .foregroundStyle(AppColors.text(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(email)
                    .font(AppTypography.bodyCaption)
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                    .textSelection(.enabled)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingDense) {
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
    }
}
