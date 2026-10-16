import SwiftUI

struct SettingsArtistPageCreateCard: View {
    let colorScheme: ColorScheme
    let onCreate: (ArtistPage) -> Void

    @State private var artistNameDraft = ""

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingRelaxed) {
            Text(AppLocalized.text("settings.artist_page.create.title", fallback: "New artist page"))
                .font(AppTypography.cardTitle)
                .accessibilityAddTraits(.isHeader)
                .foregroundColor(AppColors.text(for: colorScheme))

            SkydownPremiumTextInput(
                title: AppLocalized.text("settings.artist_page.create.name_placeholder", fallback: "Artist name (22)"),
                text: $artistNameDraft, colorScheme: colorScheme,
                autocapitalization: .words, autocorrectionDisabled: true
            )

            Text(AppLocalized.text("settings.artist_page.create.visibility_hint", fallback: "Visible directly in Music Hub."))
                .font(.caption)
                .foregroundColor(AppColors.secondaryText(for: colorScheme))

            SkydownBrandActionButton(
                title: AppLocalized.text("settings.artist_page.create.add", fallback: "Add artist"),
                systemImage: "plus",
                accent: AppColors.accentMystic(for: colorScheme),
                colorScheme: colorScheme,
                font: .subheadline.weight(.semibold),
                cornerRadius: SkydownLayout.denseRadius,
                verticalPadding: 11,
                action: {
                    let normalized = String(artistNameDraft.trimmingCharacters(in: .whitespacesAndNewlines).prefix(64))
                    guard !normalized.isEmpty else { return }
                    onCreate(.draft(brand: .zweizwei, artistName: normalized))
                    artistNameDraft = ""
                }
            )
            .skydownInteractiveFeedback()
        }
        .padding(SkydownLayout.cardPadding)
        .skydownPanelSurface(colorScheme: colorScheme, appearance: .quiet)
    }
}
