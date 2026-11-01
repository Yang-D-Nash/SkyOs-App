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
            Picker(AppLocalized.text("home.composition.media", fallback: "Entdecken"), selection: $showsVideo) {
                Text(AppLocalized.text("home.utility.music", fallback: "Music")).tag(false)
                Text(AppLocalized.text("home.utility.videos", fallback: "Videos")).tag(true)
            }
            .pickerStyle(.segmented)
            .accessibilityIdentifier("home.media.selection")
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
                HStack(alignment: .top, spacing: SkydownLayout.compactRadius) {
                    MusicArtworkThumbnail(imageURL: track.artworkUrl100, size: 52,
                                          fallbackSymbol: "music.note", colorScheme: colorScheme)
                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingDense) {
                        Text(track.trackName).font(.subheadline.weight(.semibold)).foregroundColor(AppColors.text(for: colorScheme))
                        Text(track.artistName ?? "—").font(.caption).foregroundColor(AppColors.secondaryText(for: colorScheme))
                        if !metadata.isEmpty {
                            Text(metadata).font(.caption).foregroundColor(AppColors.secondaryText(for: colorScheme))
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
                    .font(.caption).foregroundColor(AppColors.secondaryText(for: colorScheme))
                let actions = dynamicTypeSize.isAccessibilitySize
                    ? AnyLayout(VStackLayout(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro))
                    : AnyLayout(HStackLayout(spacing: SkydownLayout.stackSpacingPill))
                actions {
                    if hasPreview {
                        companionAction(
                            title: needsRetry
                                ? AppLocalized.text("music.player.retry", fallback: "Retry preview")
                                : isSelected
                                ? AppLocalized.text(playbackManager.isPaused ? "music.player.resume" : "music.player.pause", fallback: "Pause")
                                : AppLocalized.text("home.media.play", fallback: "Play"),
                            icon: needsRetry ? "arrow.clockwise" : (isSelected && !playbackManager.isPaused ? "pause.fill" : "play.fill")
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
                    .font(.body).foregroundColor(AppColors.secondaryText(for: colorScheme))
            }
        }
        .padding(.vertical, SkydownLayout.stackSpacingPill)
        .accessibilityIdentifier("home.release.companion")
    }

    private func companionAction(title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .font(AppTypography.buttonLabel)
                .foregroundStyle(AppColors.text(for: colorScheme))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .frame(minHeight: SkydownLayout.minimumTouchTarget)
                .background(AppColors.secondaryBackground(for: colorScheme), in: Capsule())
        }
        .buttonStyle(.plain)
        .skydownInteractiveFeedback()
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
                Text(video.title).font(.headline).foregroundColor(AppColors.text(for: colorScheme))
                if !video.projectName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text(video.projectName).font(.subheadline).foregroundStyle(AppColors.secondaryText(for: colorScheme))
                }
                if !video.notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text(video.notes).font(.caption).foregroundStyle(AppColors.secondaryText(for: colorScheme))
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
                            ? AppLocalized.text("home.media.stop", fallback: "Stop")
                            : AppLocalized.text("home.media.play", fallback: "Play"),
                        icon: playbackManager.isPlaying && playbackManager.currentVideoID == video.id ? "stop.fill" : "play.rectangle.fill",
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
                    .font(.body).foregroundColor(AppColors.secondaryText(for: colorScheme))
            }
        }
        .padding(SkydownLayout.cardPadding)
        .skydownPanelSurface(colorScheme: colorScheme, accent: AppColors.accent(for: colorScheme), cornerRadius: SkydownLayout.cardCornerRadius, shadowRadius: 9, shadowYOffset: 4)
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

final class HomeInlineVideoPlaybackManager: ObservableObject {
    @Published var currentVideoID: String?
    @Published var isPlaying = false
    let player = AVPlayer()
    private var playbackObserver: NSObjectProtocol?
    private lazy var playbackRegistration = SkydownMediaPlaybackCoordinator.shared.makeRegistration { [weak self] in
        self?.stopFromCoordinator()
    }

    deinit {
        clearPlaybackObserver()
        player.pause()
        player.replaceCurrentItem(with: nil)
    }

    func prepare(video: FeaturedHomeVideo?) {
        guard let video,
              let url = URL(string: video.nativePlaybackURLString),
              !video.nativePlaybackURLString.isEmpty else {
            stop()
            player.replaceCurrentItem(with: nil)
            currentVideoID = nil
            return
        }
        guard currentVideoID != video.id || player.currentItem == nil else { return }
        clearPlaybackObserver()
        player.pause()
        player.replaceCurrentItem(with: AVPlayerItem(url: url))
        currentVideoID = video.id
        isPlaying = false
        observePlaybackFinished()
    }

    func togglePlayback(for video: FeaturedHomeVideo) {
        prepare(video: video)
        guard currentVideoID == video.id else { return }
        if isPlaying {
            stop()
        } else {
            playbackRegistration.activate()
            player.play()
            isPlaying = true
        }
    }

    func stop() {
        playbackRegistration.deactivate()
        stopFromCoordinator()
    }

    private func stopFromCoordinator() {
        player.pause()
        player.seek(to: .zero)
        isPlaying = false
    }

    private func observePlaybackFinished() {
        clearPlaybackObserver()
        guard let currentItem = player.currentItem else { return }
        playbackObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: currentItem,
            queue: .main
        ) { [weak self] _ in
            self?.player.seek(to: .zero)
            self?.player.pause()
            self?.isPlaying = false
        }
    }

    private func clearPlaybackObserver() {
        if let playbackObserver {
            NotificationCenter.default.removeObserver(playbackObserver)
            self.playbackObserver = nil
        }
    }
}
