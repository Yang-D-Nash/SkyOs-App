import SwiftUI

/// Local discovery first; leaving the app is a distinct, secondary action.
/// Playback and destination availability remain owned by the catalog.
struct MusicStageActions: View {
    let artist: String
    let hasSong: Bool
    let colorScheme: ColorScheme
    let onOpenArtist: (() -> Void)?
    let onOpenSpotify: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
            if let onOpenArtist {
                SkydownBrandActionButton(
                    title: AppLocalized.text("music.experience.enter", fallback: "Explore artist"),
                    systemImage: "arrow.right",
                    accent: AppColors.accent(for: colorScheme), colorScheme: colorScheme,
                    role: hasSong ? .muted : .primary, action: onOpenArtist
                )
                .accessibilityIdentifier("music.artist.open_page.\(artist)")
            }
            if let onOpenSpotify {
                Button(action: onOpenSpotify) {
                    HStack(spacing: SkydownLayout.stackSpacingCompact) {
                        Text(AppLocalized.text("music.journey.spotify", fallback: "Open in Spotify"))
                            .font(AppTypography.bodyCaption)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: SkydownLayout.stackSpacingCompact)
                        Image(systemName: "arrow.up.right")
                            .font(AppTypography.bodyCaption).accessibilityHidden(true)
                    }
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    .padding(.horizontal, SkydownActionTokens.horizontalPadding)
                    .frame(maxWidth: .infinity, minHeight: SkydownLayout.minimumTouchTarget, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(SkydownTactileButtonStyle())
                .accessibilityIdentifier("music.artist.open_spotify.\(artist)")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
