import SwiftUI

/// Selected artist and an actual catalog song. The caller owns playback and navigation.
struct MusicListeningStage: View {
    let artist: String
    let tagline: String?
    let imageURL: String?
    let colorScheme: ColorScheme
    let onOpenArtist: (() -> Void)?
    let onOpenSpotify: (() -> Void)?
    var compact = false
    var track: Track? = nil
    var isTrackRequested = false
    var isTrackPlaying = false
    var trackNeedsRetry = false
    var onActivateTrack: (() -> Void)? = nil
    var onOpenOriginalTrack: (() -> Void)? = nil
    var isTrackPaused = false
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack(alignment: .topLeading) {
            SkydownWorldPhoto(
                colorScheme: colorScheme,
                world: .music,
                imageURL: artworkURL,
                imageName: "SkydownMusicDetail",
                artDirection: .artist
            )
            .frame(height: typeSize.isAccessibilitySize
                ? SkydownCinemaTokens.worldPhotoAccessibleHeight : SkydownCinemaTokens.worldPhotoHeight)

            VStack(alignment: .leading, spacing: 0) {
                // Identity meets the protected photo tail; listening remains in the open room.
                Color.clear.frame(height: typeSize.isAccessibilitySize ? 96 : 160)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: compact
                    ? SkydownLayout.stackSpacingRelaxed : SkydownCinemaTokens.worldStageSpacing) {
                    HStack {
                        Text(track == nil ? AppLocalized.text("music.experience.focus", fallback: "In focus") : artist)
                            .font(AppTypography.sectionEyebrow)
                        Spacer()
                        Image(systemName: "music.note")
                            .accessibilityHidden(true)
                    }
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))

                    if track == nil { VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
                        Text(artist)
                            .font(AppTypography.cinemaEditorialTitle)
                            .contentTransition(.opacity)
                            .foregroundStyle(AppColors.text(for: colorScheme))
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityAddTraits(.isHeader)
                        if let tagline, !tagline.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            Text(tagline)
                                .font(AppTypography.body)
                                .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    } }

                    if let track {
                        MusicFocusWork(track: track, artist: artist, isRequested: isTrackRequested,
                            isPlaying: isTrackPlaying, needsRetry: trackNeedsRetry,
                            colorScheme: colorScheme, onActivate: onActivateTrack,
                            onOpenOriginal: onOpenOriginalTrack, isPaused: isTrackPaused)
                    }

                    SkydownActionGroup {
                        if let onOpenArtist {
                            SkydownBrandActionButton(
                                title: AppLocalized.text("music.experience.enter", fallback: "Explore artist"),
                                systemImage: "arrow.right",
                                accent: AppColors.accent(for: colorScheme), colorScheme: colorScheme,
                                role: track == nil ? .primary : .muted, action: onOpenArtist
                            )
                            .accessibilityIdentifier("music.artist.open_page.\(artist)")
                        }
                        if let onOpenSpotify {
                            SkydownBrandActionButton(
                                title: AppLocalized.text("music.journey.spotify", fallback: "Auf Spotify öffnen"),
                                systemImage: "arrow.up.right",
                                accent: AppColors.accent(for: colorScheme), colorScheme: colorScheme,
                                role: .muted, action: onOpenSpotify
                            )
                            .accessibilityIdentifier("music.artist.open_spotify.\(artist)")
                        }
                    }
                }
                .padding(.horizontal, compact ? SkydownLayout.cardPadding : SkydownCinemaTokens.worldStagePadding)
                .padding(.bottom, compact ? SkydownLayout.cardPadding : SkydownCinemaTokens.worldStagePadding)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .animation(SkydownMotion.preferredStatusTransition(accessibilityReduceMotion: reduceMotion), value: artist)
        .accessibilityIdentifier("music.catalog.hero")
    }

    private var artworkURL: String? {
        guard let value = imageURL?.trimmingCharacters(in: .whitespacesAndNewlines),
              let url = URL(string: value), url.scheme?.lowercased() == "https" else { return nil }
        return value
    }
}
