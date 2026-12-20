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
        return isLoggedIn && !name.isEmpty ? name : AppLocalized.text("settings.hero.title", fallback: "Skydown settings")
    }
    var body: some View {
        SkydownWorldSectionHeader(colorScheme: colorScheme, section: "SKYDOWN / ACCOUNT", title: title,
            message: AppLocalized.text("settings.account_management.subtitle", fallback: "Account, visibility, and support in one place."),
            world: .administration, role: .workspace, flush: true) {
            // Ruhige Statuszeile statt gerahmter Pillen (Premium-Audit 04.12.); Android: SettingsHeroCard.kt.
            Text(statusLine)
                .font(.inter(.footnote).weight(.semibold))
                .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                .lineLimit(1)
                .minimumScaleFactor(0.85)
        }
    }
    private var statusLine: String {
        var parts = [AppLocalized.text(isLoggedIn ? "settings.hero.account_active" : "settings.hero.guest",
            fallback: isLoggedIn ? "Signed in" : "Guest"), appearance]
        if isLoggedIn && isOwner { parts.append(AppLocalized.text("settings.hero.owner", fallback: "Owner access")) }
        return parts.joined(separator: " · ")
    }
}
