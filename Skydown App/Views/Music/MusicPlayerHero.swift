import SwiftUI

/// The entry action only opens the stage. Playback stays with the shared preview session.
struct MusicPlayerHero<Entry: View>: View {
    @EnvironmentObject private var session: MusicPreviewSession
    @Environment(\.colorScheme) private var scheme
    @Namespace private var heroNamespace
    @State private var showsPlayer = false
    let track: Track
    let artist: String
    let onActivate: () -> Void
    let onOpenOriginal: (() -> Void)?
    @ViewBuilder let entry: Entry

    var body: some View {
        HStack(spacing: SkydownLayout.stackSpacingCompact) {
            entry.frame(maxWidth: .infinity, alignment: .leading)
            SkydownPremiumIconAction(systemImage: "arrow.up.left.and.arrow.down.right",
                tint: AppColors.accent(for: scheme), colorScheme: scheme,
                size: SkydownActionTokens.minimumTarget,
                accessibilityLabel: AppLocalized.text("music.player.expand", fallback: "Open listening stage")) {
                    SkydownHeroFeedback.open()
                    showsPlayer = true
                }
                .accessibilityIdentifier("music.player.expand")
        }
        .skydownHeroSource(SkydownHeroSourceID.musicPlayer, in: heroNamespace)
        .fullScreenCover(isPresented: $showsPlayer, onDismiss: SkydownHeroFeedback.dock) {
            ScrollView {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingSection) {
                    HStack {
                        Text(AppLocalized.text("music.scene.preview", fallback: "Preview"))
                            .font(AppTypography.sectionEyebrow)
                        Spacer()
                        SkydownPremiumIconAction(systemImage: "arrow.down.right.and.arrow.up.left",
                            tint: AppColors.accent(for: scheme), colorScheme: scheme,
                            size: SkydownActionTokens.minimumTarget,
                            accessibilityLabel: AppLocalized.text("music.player.collapse", fallback: "Minimize player")) {
                                showsPlayer = false
                            }
                    }
                    let selected = session.isSelected(track, artist: artist)
                    MusicFocusWork(track: track, artist: artist,
                        isRequested: selected && (session.isLoading || session.isPlaying),
                        isPlaying: selected && session.isPlaying, needsRetry: selected && session.playbackFailed,
                        colorScheme: scheme, onActivate: onActivate, onOpenOriginal: onOpenOriginal,
                        isPaused: selected && session.isPaused, expandedArtwork: true)
                }
                .frame(maxWidth: 560, alignment: .leading)
                .padding(SkydownLayout.cardPadding)
                .frame(maxWidth: .infinity)
            }
            .background(AppColors.primaryBackground(for: scheme).ignoresSafeArea())
            .skydownHeroDestination(SkydownHeroSourceID.musicPlayer, in: heroNamespace)
        }
    }
}
