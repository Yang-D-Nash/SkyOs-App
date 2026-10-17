import SwiftUI

struct SettingsHeroCard: View {
    let colorScheme: ColorScheme
    let username: String?
    let isLoggedIn: Bool
    let isOwner: Bool
    let appearance: String

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingComfortable) {
            HStack(alignment: .top, spacing: SkydownLayout.stackSpacingComfortable) {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
                    Text(username ?? AppLocalized.text("settings.hero.title", fallback: "22kydwn Einstellungen"))
                        .font(AppTypography.sectionTitle)
                        .accessibilityAddTraits(.isHeader)
                        .foregroundColor(AppColors.text(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)

                    Text(AppLocalized.text("settings.account_management.subtitle", fallback: "Account, visibility, and support in one place."))
                        .font(.body)
                        .foregroundColor(AppColors.secondaryText(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 0)

                ZStack {
                    RoundedRectangle(cornerRadius: SkydownLayout.messageBubbleRadius, style: .continuous)
                        .fill(AppColors.accentMystic(for: colorScheme).opacity(0.16))
                        .frame(width: 58, height: 58)

                    Image(systemName: "slider.horizontal.3")
                        .font(.title2)
                        .foregroundColor(AppColors.accentMystic(for: colorScheme))
                }
            }

            ViewThatFits(in: .horizontal) {
                HStack(spacing: SkydownLayout.stackSpacingPill) {
                    SettingsBadge(text: accountLabel, colorScheme: colorScheme)
                    SettingsBadge(text: appearance, colorScheme: colorScheme)
                    if isOwner {
                        SettingsBadge(text: ownerLabel, colorScheme: colorScheme)
                    }
                }

                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
                    HStack(spacing: SkydownLayout.stackSpacingPill) {
                        SettingsBadge(text: accountLabel, colorScheme: colorScheme)
                    }

                    HStack(spacing: SkydownLayout.stackSpacingPill) {
                        SettingsBadge(text: appearance, colorScheme: colorScheme)
                        if isOwner {
                            SettingsBadge(text: ownerLabel, colorScheme: colorScheme)
                        }
                    }
                }
            }
        }
        .padding(20)
        .background(cardBackground)
        .overlay(
            RoundedRectangle(cornerRadius: SkydownLayout.sheetHeroRadius, style: .continuous)
                .stroke(AppColors.accentMystic(for: colorScheme).opacity(0.18), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.sheetHeroRadius, style: .continuous))
        .shadow(color: .black.opacity(colorScheme == .dark ? 0.24 : 0.08), radius: 18, y: 8)
    }

    private var cardBackground: some View {
        LinearGradient(
            colors: [
                AppColors.cardBackground(for: colorScheme),
                AppColors.secondaryBackground(for: colorScheme).opacity(0.92)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    private var accountLabel: String {
        AppLocalized.text(isLoggedIn ? "settings.hero.account_active" : "settings.hero.guest",
                          fallback: isLoggedIn ? "Konto aktiv" : "Gast")
    }
    private var ownerLabel: String {
        AppLocalized.text("settings.hero.owner", fallback: "Owner aktiv")
    }
}
