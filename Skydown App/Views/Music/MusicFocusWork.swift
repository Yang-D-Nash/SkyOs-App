import SwiftUI

enum MusicFocusWorkTokens {
    static let artworkSize: CGFloat = 64
    static let transportSize: CGFloat = 56
    static let transportIconSize: CGFloat = 20
}

/// A real work, its source and one transport action. No player, IO or synthetic progress.
struct MusicFocusWork: View {
    let track: Track
    let artist: String
    let isRequested: Bool
    let isPlaying: Bool
    let needsRetry: Bool
    let colorScheme: ColorScheme
    let onActivate: (() -> Void)?
    let onOpenOriginal: (() -> Void)?
    var isPaused = false
    var expandedArtwork = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var hasPreview: Bool { track.audioPreviewURL != nil }
    private var creditedArtist: String {
        let value = track.artistName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return value.isEmpty ? artist : value
    }
    private var canActivate: Bool {
        if hasPreview { return onActivate != nil }
        guard onOpenOriginal != nil, let value = track.externalURL, let url = URL(string: value),
              url.scheme?.lowercased() == "https", url.host != nil, url.user == nil else { return false }
        return true
    }
    private var activity: MusicPreviewActivityPresentation {
        .resolve(requested: isRequested, playing: isPlaying, paused: isPaused, failed: needsRetry)
    }
    private var actionTitle: String {
        if !hasPreview { return AppLocalized.text("music.scene.original", fallback: "Original öffnen") }
        return AppLocalized.text(needsRetry ? "music.player.retry" :
            (isPaused ? "music.player.resume" : (isRequested ? "music.player.pause" : "music.player.play")), fallback: "Hörprobe anhören")
    }
    private var status: String {
        if !hasPreview { return AppLocalized.text("music.preview.unavailable", fallback: "Keine Hörprobe verfügbar") }
        if needsRetry { return AppLocalized.text("music.player.failed", fallback: "Hörprobe nicht verfügbar") }
        if isPaused { return AppLocalized.text("music.player.paused", fallback: "Hörprobe pausiert") }
        if isRequested {
            return AppLocalized.text(isPlaying ? "music.player.playing" : "music.player.waiting", fallback: "Hörprobe")
        }
        return AppLocalized.text("music.scene.preview", fallback: "Hörprobe")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingComfortable) {
            if expandedArtwork {
                artwork(size: 200).frame(maxWidth: .infinity)
            }
            Text(track.trackName)
                .font(AppTypography.cinemaEditorialTitle).skydownLineHeight(.display)
                .foregroundStyle(AppColors.text(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("music.stage.work.title")
            HStack(spacing: SkydownLayout.stackSpacingCompact) {
                if !expandedArtwork { artwork(size: MusicFocusWorkTokens.artworkSize) }
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
                    Text(creditedArtist)
                        .font(AppTypography.listTitle)
                        .foregroundStyle(AppColors.text(for: colorScheme))
                    if let collection = track.collectionName?.trimmingCharacters(in: .whitespacesAndNewlines),
                       !collection.isEmpty, collection.caseInsensitiveCompare(track.trackName) != .orderedSame {
                        Text(collection).font(AppTypography.listMeta)
                            .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            Button {
                guard canActivate else { return }
                if hasPreview { onActivate?() } else { onOpenOriginal?() }
            } label: {
                HStack(spacing: SkydownLayout.stackSpacingComfortable) {
                    transportSymbol
                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
                        Text(actionTitle).font(AppTypography.primaryAction).contentTransition(.opacity)
                        Text(status).font(AppTypography.bodyCaption)
                            .contentTransition(.opacity)
                            .foregroundStyle(needsRetry ? AppColors.error(for: colorScheme) : AppColors.secondaryText(for: colorScheme))
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    if hasPreview {
                        MusicPreviewActivityIndicator(activity: activity, colorScheme: colorScheme)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .foregroundStyle(AppColors.text(for: colorScheme))
                .contentShape(Rectangle())
            }
            .buttonStyle(SkydownTactileButtonStyle())
            .disabled(!canActivate)
            .opacity(canActivate ? 1 : 0.6)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(actionTitle + ", " + track.trackName)
            .accessibilityValue(status)
            .accessibilityIdentifier("music.stage.transport")
        }
        .animation(SkydownMotion.preferredStatusTransition(accessibilityReduceMotion: reduceMotion), value: status)
        .accessibilityIdentifier("music.stage.track.\(track.trackId)")
    }

    private func artwork(size: CGFloat) -> some View {
        MusicArtworkThumbnail(imageURL: track.artworkUrl100, size: size,
            fallbackSymbol: "music.note", colorScheme: colorScheme)
            .modifier(MusicWorkArtworkFinish(colorScheme: colorScheme))
            .scaleEffect(!reduceMotion && isPlaying ? 1.03 : 1)
            .animation(SkydownMotion.preferredStatusTransition(accessibilityReduceMotion: reduceMotion), value: isPlaying)
    }

    private var transportSymbol: some View {
        let material = SkydownBrandActionMaterial(accent: AppColors.accent(for: colorScheme),
            base: AppColors.secondaryBackground(for: colorScheme), colorScheme: colorScheme)
        return ZStack {
            Circle().fill(canActivate ? material.surface : AppColors.secondaryBackground(for: colorScheme))
                .modifier(MusicWorkTransportFinish(rim: canActivate ? material.foreground : AppColors.secondaryText(for: colorScheme),
                    active: hasPreview && canActivate && isRequested && !isPaused && !needsRetry, enabled: canActivate))
            Image(systemName: !hasPreview ? "arrow.up.right" :
                (needsRetry ? "arrow.clockwise" : (isRequested && !isPaused ? "pause.fill" : "play.fill")))
                .font(.system(size: MusicFocusWorkTokens.transportIconSize, weight: .semibold))
        }
        .foregroundStyle(canActivate ? material.foreground : AppColors.secondaryText(for: colorScheme))
        .frame(width: MusicFocusWorkTokens.transportSize, height: MusicFocusWorkTokens.transportSize)
        .accessibilityHidden(true)
    }
}
