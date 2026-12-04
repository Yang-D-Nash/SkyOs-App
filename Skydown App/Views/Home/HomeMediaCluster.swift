import SwiftUI
import AVKit

struct HomeMediaCluster: View {
    let colorScheme: ColorScheme
    @Binding var showsVideo: Bool
    @ObservedObject var viewModel: HomeViewModel
    @ObservedObject var playbackManager: MusicPreviewSession
    @ObservedObject var videoPlaybackManager: HomeInlineVideoPlaybackManager
    let onOpenVideoHub: (FeaturedHomeVideo) -> Void
    let onOpenOriginal: (FeaturedHomeVideo) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HomeMediaLaneSwitch(showsVideo: $showsVideo, colorScheme: colorScheme)
            // One curated lane at a time; changing lanes never leaves hidden video playing.
            if showsVideo { videoCard } else { releaseCard }
            if playbackManager.selectedTrack != nil,
               showsVideo || viewModel.featuredTrack.map({ playbackManager.isSelected($0, artist: $0.artistName ?? "") }) != true {
                MusicActivePreviewBar()
            }
        }
        .onChange(of: showsVideo) { _, isVideo in
            if isVideo { playbackManager.pause() }
            else { videoPlaybackManager.stop() }
        }
    }

    private var releaseCard: some View {
        HomeReleasePlaybackCompanion(viewModel: viewModel, playbackManager: playbackManager, colorScheme: colorScheme) { track in
                videoPlaybackManager.stop()
                playbackManager.playPreview(for: track)
            }
            .id("release")
    }

    private var videoCard: some View {
        HomeLatestVideoCard(viewModel: viewModel, playbackManager: videoPlaybackManager, colorScheme: colorScheme,
                            isActive: true) { video in
                playbackManager.pause()
                videoPlaybackManager.togglePlayback(for: video)
            } onOpenVideoHub: { video in
                playbackManager.pause()
                videoPlaybackManager.stop()
                onOpenVideoHub(video)
            } onOpenOriginal: { video in
                playbackManager.pause()
                videoPlaybackManager.stop()
                onOpenOriginal(video)
            }
            .id("video")
    }
}
/// A small player identity stays truthful even when the owner replaces the hero's brand copy.
private struct HomeReleasePlaybackCompanion: View {
    @ObservedObject var viewModel: HomeViewModel
    @ObservedObject var playbackManager: MusicPreviewSession
    let colorScheme: ColorScheme
    let onPreviewToggle: (Track) -> Void
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.compactRadius) {
            Text(AppLocalized.text("home.media.music.subtitle", fallback: "Latest release"))
                .font(AppTypography.sectionEyebrow)
                .foregroundStyle(AppColors.secondaryText(for: colorScheme))
            if let track = viewModel.featuredTrack {
                let hasPreview = track.audioPreviewURL != nil
                let hasSpotifyTarget = homeSpotifyTargetURL(for: track) != nil
                let isSelected = playbackManager.isSelected(track, artist: track.artistName ?? "")
                let needsRetry = isSelected && playbackManager.playbackFailed
                let metadata = homeReleaseLine(collectionName: track.collectionName, releaseDate: track.releaseDate)
                // Release als Bühne: großes Cover, Titel in Bodoni, Credits ruhig darunter.
                HStack(alignment: .bottom, spacing: 18) {
                    MusicArtworkThumbnail(imageURL: track.artworkUrl100, size: HomeReleaseStageTokens.coverSize,
                                          fallbackSymbol: "music.note", colorScheme: colorScheme)
                        .shadow(color: .black.opacity(colorScheme == .dark ? 0.5 : 0.18), radius: 18, y: 10)
                        .scaleEffect(isSelected && !playbackManager.isPaused && !reduceMotion ? 1.03 : 1)
                        .animation(reduceMotion ? nil : .spring(response: 0.4, dampingFraction: 0.7), value: isSelected && !playbackManager.isPaused)
                    VStack(alignment: .leading, spacing: 6) {
                        Text(track.trackName)
                            // Track names are content: Inter (Home already carries Sedgwick + Spray).
                            .font(.inter(size: HomeReleaseStageTokens.titleSize, weight: .semibold, relativeTo: .title2))
                            .foregroundColor(AppColors.text(for: colorScheme))
                            .fixedSize(horizontal: false, vertical: true)
                        Text((track.artistName ?? "—").uppercased())
                            .font(AppTypography.sectionEyebrow).tracking(1.8)
                            .foregroundColor(AppColors.secondaryText(for: colorScheme))
                        if !metadata.isEmpty {
                            Text(metadata).font(.inter(.caption)).foregroundColor(AppColors.secondaryText(for: colorScheme))
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                Text(
                    isSelected && playbackManager.isPaused
                        ? AppLocalized.text("music.player.paused", fallback: "Hörprobe pausiert")
                        : isSelected && playbackManager.isLoading
                        ? AppLocalized.text("music.player.waiting", fallback: "Hörprobe wird geladen")
                        : needsRetry
                        ? AppLocalized.text("music.player.failed", fallback: "Preview unavailable · Try again")
                        : hasPreview
                        ? AppLocalized.text("home.track.preview_here", fallback: "Preview here.")
                        : (hasSpotifyTarget
                            ? AppLocalized.text("home.track.open_spotify", fallback: "Open on Spotify.")
                            : AppLocalized.text("home.track.ready", fallback: "Latest track."))
                )
                    .font(.inter(.caption)).foregroundColor(AppColors.secondaryText(for: colorScheme))
                let actions = dynamicTypeSize.isAccessibilitySize
                    ? AnyLayout(VStackLayout(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro))
                    : AnyLayout(HStackLayout(spacing: SkydownLayout.stackSpacingPill))
                actions {
                    if hasPreview {
                        HomeReleasePlayButton(
                            title: needsRetry
                                ? AppLocalized.text("music.player.retry", fallback: "Retry preview")
                                : isSelected
                                ? AppLocalized.text(playbackManager.isPaused ? "music.player.resume" : "music.player.pause", fallback: "Pause")
                                : AppLocalized.text("home.media.play", fallback: "Play"),
                            icon: needsRetry ? "arrow.clockwise" : (isSelected && !playbackManager.isPaused ? "pause.fill" : "play.fill"),
                            isActive: isSelected && !playbackManager.isPaused && !needsRetry,
                            isLoading: isSelected && playbackManager.isLoading,
                            colorScheme: colorScheme
                        ) { onPreviewToggle(track) }
                        .accessibilityIdentifier("home.release.preview")
                    }
                    if let spotifyURL = homeSpotifyTargetURL(for: track) {
                        companionAction(
                            title: AppLocalized.text("home.spotify.open", fallback: "Open Spotify"), icon: "arrow.up.right"
                        ) { playbackManager.pause(); openURL(spotifyURL) }
                        .accessibilityHint(homeSpotifyActionTitle(for: track))
                        .accessibilityIdentifier("home.release.spotify")
                    }
                }
            } else {
                Text(
                    viewModel.homeTrackMessage
                        ?? AppLocalized.text("home.track.placeholder", fallback: "New song soon.")
                )
                    .font(.inter(.body)).foregroundColor(AppColors.secondaryText(for: colorScheme))
            }
        }
        .padding(.vertical, SkydownLayout.stackSpacingPill)
        .accessibilityIdentifier("home.release.companion")
    }

    private func companionAction(title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .font(AppTypography.buttonLabel).lineLimit(1)
                .foregroundStyle(AppColors.text(for: colorScheme))
                .padding(.horizontal, 6)
                .padding(.vertical, 8)
                .frame(minHeight: SkydownLayout.minimumTouchTarget)
                // Premium-Audit 04.12.: kantenloser Textlink statt dunkler Kapsel (Android: TextButton).
                .contentShape(Rectangle())
        }
        .skydownTactileAction()
    }
}

private struct HomeLatestVideoCard: View {
    @ObservedObject var viewModel: HomeViewModel
    @ObservedObject var playbackManager: HomeInlineVideoPlaybackManager
    let colorScheme: ColorScheme
    var isActive = true
    let onPlayToggle: (FeaturedHomeVideo) -> Void
    let onOpenVideoHub: (FeaturedHomeVideo) -> Void
    let onOpenOriginal: (FeaturedHomeVideo) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.compactRadius) {
            HomeSectionBanner(
                title: AppLocalized.text("home.media.video.title", fallback: "Videos"),
                subtitle: AppLocalized.text("home.media.video.subtitle", fallback: "Latest clip"),
                icon: "video.fill",
                colorScheme: colorScheme,
                accent: AppColors.accentHighlight(for: colorScheme)
            )
            if let video = viewModel.featuredVideo {
                Text(video.title).font(.inter(.headline)).foregroundColor(AppColors.text(for: colorScheme))
                if !video.projectName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text(video.projectName).font(.inter(.subheadline)).foregroundStyle(AppColors.secondaryText(for: colorScheme))
                }
                if !video.notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text(video.notes).font(.inter(.caption)).foregroundStyle(AppColors.secondaryText(for: colorScheme))
                }
                if video.usesEmbeddedPreview && isActive {
                    ExternalVideoEmbedSurface(urlString: video.embedURL)
                        .frame(height: 220)
                        .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius, style: .continuous))
                } else if !video.nativePlaybackURLString.isEmpty {
                    VideoPlayer(player: playbackManager.player)
                        .frame(height: 220)
                        .allowsHitTesting(false)
                        .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius, style: .continuous))
                        .onAppear { playbackManager.prepare(video: video) }
                        .onChange(of: video.id) { _, _ in playbackManager.prepare(video: video) }
                }
                if !video.nativePlaybackURLString.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    HomeActionButton(
                        title: playbackManager.isPlaying && playbackManager.currentVideoID == video.id
                            ? AppLocalized.text("videohub.viewer.pause", fallback: "Pause")
                            : AppLocalized.text("home.media.play", fallback: "Play"),
                        icon: playbackManager.isPlaying && playbackManager.currentVideoID == video.id ? "pause.fill" : "play.rectangle.fill",
                        colorScheme: colorScheme,
                        isPrimary: playbackManager.isPlaying && playbackManager.currentVideoID == video.id
                    ) { onPlayToggle(video) }
                } else if !video.openURLString.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || !video.embedURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    HomeActionButton(title: AppLocalized.text("home.video.open", fallback: "Open video"), icon: video.supportsInlinePlayback ? "play.rectangle.fill" : "arrow.up.forward.square", colorScheme: colorScheme, isPrimary: true) { onOpenOriginal(video) }
                } else if video.supportsInlinePlayback {
                    HomeActionButton(title: AppLocalized.text("home.video.open_hub", fallback: "Open videos"), icon: "rectangle.portrait.and.arrow.right", colorScheme: colorScheme, isPrimary: true) { onOpenVideoHub(video) }
                }
            } else {
                Text(
                    viewModel.homeVideoMessage
                        ?? AppLocalized.text("home.video.placeholder", fallback: "New video soon.")
                )
                    .font(.inter(.body)).foregroundColor(AppColors.secondaryText(for: colorScheme))
            }
        }
        .padding(SkydownLayout.cardPadding)
        .skydownPanelSurface(colorScheme: colorScheme, accent: AppColors.accent(for: colorScheme), cornerRadius: SkydownLayout.cardCornerRadius, shadowRadius: 9, shadowYOffset: 4)
        .skydownHeroSource(SkydownHeroSourceID.homeFeaturedVideo)
    }
}

private func homeSpotifyTargetURL(for track: Track) -> URL? {
    if let spotifyTrackID = track.spotifyTrackID, !spotifyTrackID.isEmpty { return URL(string: "https://open.spotify.com/track/\(spotifyTrackID)") }
    if let spotifyArtistID = track.spotifyArtistID, !spotifyArtistID.isEmpty { return URL(string: "https://open.spotify.com/artist/\(spotifyArtistID)") }
    if let externalURL = track.externalURL, let url = URL(string: externalURL) { return url }
    return nil
}

private func homeSpotifyActionTitle(for track: Track) -> String {
    if let spotifyTrackID = track.spotifyTrackID, !spotifyTrackID.isEmpty {
        return AppLocalized.text("home.spotify.song", fallback: "Open song")
    }
    if let spotifyArtistID = track.spotifyArtistID, !spotifyArtistID.isEmpty {
        return AppLocalized.text("home.spotify.artist", fallback: "Open artist")
    }
    if let externalURL = track.externalURL, externalURL.contains("/artist/") {
        return AppLocalized.text("home.spotify.artist", fallback: "Open artist")
    }
    return AppLocalized.text("home.spotify.open", fallback: "Open Spotify")
}

enum HomeActionBrand { case neutral, spotify, instagram, youtube }

struct HomeActionButton: View {
    let title: String
    let subtitle: String?
    let icon: String?
    let colorScheme: ColorScheme
    let brand: HomeActionBrand
    let isPrimary: Bool
    let action: () -> Void

    init(title: String, subtitle: String? = nil, icon: String? = nil, colorScheme: ColorScheme, brand: HomeActionBrand = .neutral, isPrimary: Bool, action: @escaping () -> Void) {
        self.title = title
        self.subtitle = subtitle
        self.icon = icon
        self.colorScheme = colorScheme
        self.brand = brand
        self.isPrimary = isPrimary
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(alignment: .top, spacing: SkydownLayout.stackSpacingPill) {
                if let icon {
                    Image(systemName: icon).font(.footnote.weight(.bold)).foregroundColor(isPrimary ? .white : AppColors.accent(for: colorScheme)).frame(width: 18, height: 18).padding(8).background(RoundedRectangle(cornerRadius: SkydownLayout.tightRadius, style: .continuous).fill(Color.white.opacity(isPrimary ? 0.16 : 0.08)))
                }
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
                    Text(title).font(AppTypography.buttonLabel)
                    if let subtitle, !subtitle.isEmpty {
                        Text(subtitle).font(AppTypography.bodyCaption).foregroundColor(isPrimary ? Color.white.opacity(0.82) : AppColors.secondaryText(for: colorScheme))
                    }
                }
                Spacer()
            }
            .foregroundColor(isPrimary ? .white : AppColors.text(for: colorScheme))
            .padding(.horizontal, 13).padding(.vertical, 12).frame(maxWidth: .infinity)
            .background(RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous).fill(isPrimary ? AppColors.accent(for: colorScheme) : AppColors.cardBackground(for: colorScheme)))
        }
        .buttonStyle(.plain)
        .skydownTactileAction()
    }
}
