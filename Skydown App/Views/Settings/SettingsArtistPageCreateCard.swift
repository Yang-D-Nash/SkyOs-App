import SwiftUI

struct SettingsArtistPageCreateCard: View {
    let colorScheme: ColorScheme
    let onCreate: (ArtistPage) async -> Bool

    @State private var artistNameDraft = ""
    @State private var pendingAttempt: ArtistCreationAttempt?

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
                .font(.inter(.caption))
                .foregroundColor(AppColors.secondaryText(for: colorScheme))

            SkydownBrandActionButton(
                title: AppLocalized.text("settings.artist_page.create.add", fallback: "Add artist"),
                systemImage: "plus",
                accent: AppColors.accentMystic(for: colorScheme),
                colorScheme: colorScheme,
                isEnabled: pendingAttempt == nil && !artistNameDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                isLoading: pendingAttempt != nil,
                font: .inter(.subheadline).weight(.semibold),
                cornerRadius: SkydownLayout.denseRadius,
                verticalPadding: 11,
                action: {
                    guard pendingAttempt == nil else { return }
                    pendingAttempt = ArtistCreationAttempt.begin(draft: artistNameDraft, isSaving: false)
                }
            )
        }
        .padding(SkydownLayout.cardPadding)
        .skydownPanelSurface(colorScheme: colorScheme, appearance: .quiet)
        .onDisappear { pendingAttempt = nil }
        .task(id: pendingAttempt) {
            guard let attempt = pendingAttempt else { return }
            let succeeded = await onCreate(.draft(brand: .zweizwei, artistName: attempt.name))
            guard !Task.isCancelled else { return }
            if attempt.shouldClear(currentDraft: artistNameDraft, succeeded: succeeded, contextIsCurrent: true) {
                artistNameDraft = ""
            }
            pendingAttempt = nil
        }
    }
}
