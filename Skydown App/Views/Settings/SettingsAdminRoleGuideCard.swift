import SwiftUI

struct SettingsAdminRoleGuideCard: View {
    struct Entry {
        let title: String
        let summary: String
    }
    let colorScheme: ColorScheme
    let rows: [Entry]

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
            Text(AppLocalized.text("settings.roles.title", fallback: "Roles in system"))
                .font(AppTypography.cardTitle)
                .accessibilityAddTraits(.isHeader)
                .foregroundColor(AppColors.text(for: colorScheme))

            VStack(spacing: SkydownLayout.stackSpacingPill) {
                ForEach(rows.indices, id: \.self) { index in
                    SkydownActionGroup {
                        SettingsBadge(text: rows[index].title, colorScheme: colorScheme)

                        Text(rows[index].summary)
                            .font(.inter(.footnote))
                            .foregroundColor(AppColors.secondaryText(for: colorScheme))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
        }
        .padding(SkydownLayout.cardPadding)
        .background(AppColors.secondaryBackground(for: colorScheme))
        .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius, style: .continuous))
    }
}
