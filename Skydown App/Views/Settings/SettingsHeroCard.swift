import SwiftUI

/// Account context only: signing in does not imply a paid plan or a server change.
struct SettingsHeroCard: View {
    let colorScheme: ColorScheme
    let username: String?
    let isLoggedIn: Bool
    let isOwner: Bool
    let appearance: String

    private var title: String {
        let name = username?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return isLoggedIn && !name.isEmpty ? name : AppLocalized.text("settings.hero.title", fallback: "22kydwn settings")
    }
    var body: some View {
        SkydownWorldSectionHeader(colorScheme: colorScheme, section: "22KYDWN / ACCOUNT", title: title,
            message: AppLocalized.text("settings.account_management.subtitle", fallback: "Account, visibility, and support in one place."),
            world: .administration, role: .workspace) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 10) { badges }
                VStack(alignment: .leading, spacing: 10) { badges }
            }
        }
    }
    @ViewBuilder private var badges: some View {
        SettingsBadge(text: AppLocalized.text(isLoggedIn ? "settings.hero.account_active" : "settings.hero.guest",
            fallback: isLoggedIn ? "Signed in" : "Guest"), colorScheme: colorScheme)
        SettingsBadge(text: appearance, colorScheme: colorScheme)
        if isLoggedIn && isOwner {
            SettingsBadge(text: AppLocalized.text("settings.hero.owner", fallback: "Owner access"), colorScheme: colorScheme)
        }
    }
}
