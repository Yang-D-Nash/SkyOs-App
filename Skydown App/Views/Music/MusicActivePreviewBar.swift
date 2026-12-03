import SwiftUI

/// The active work remains controllable while browsing another artist or a search result.
struct MusicActivePreviewBar: View {
    @EnvironmentObject private var session: MusicPreviewSession
    @Environment(\.colorScheme) private var scheme
    @Environment(\.openURL) private var openURL
    private var originalURL: URL? {
        guard let raw = session.selectedTrack?.externalURL, let url = URL(string: raw),
              url.scheme?.lowercased() == "https", let host = url.host, !host.isEmpty,
              url.user == nil, url.password == nil else { return nil }
        return url
    }
    var body: some View {
        if let track = session.selectedTrack {
            VStack(alignment: .leading, spacing: 8) {
            Rectangle().fill(AppColors.accent(for: scheme).opacity(0.24)).frame(height: 1)
            Text(AppLocalized.text("music.scene.preview", fallback: "Hörprobe"))
                .font(AppTypography.sectionEyebrow)
                .foregroundStyle(AppColors.secondaryText(for: scheme))
            HStack(spacing: SkydownLayout.stackSpacingCompact) {
            MusicPlayerHero(track: track, artist: session.artistContext,
                onActivate: { session.playPreview(for: track, artist: session.artistContext) },
                onOpenOriginal: originalURL.map { url in { session.pause(); openURL(url) } }) {
            MusicPreviewTrackRow(title: track.trackName,
                collection: [track.artistName?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
                    ? track.artistName : session.artistContext,
                    track.collectionName == track.trackName ? nil : track.collectionName]
                    .compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " · "),
                imageURL: track.artworkUrl100, hasPreview: track.audioPreviewURL != nil,
                isRequested: !session.playbackFailed, isPlaying: session.isPlaying,
                needsRetry: session.playbackFailed, colorScheme: scheme,
                onActivate: { session.playPreview(for: track, artist: session.artistContext) },
                onOpenOriginal: originalURL.map { url in { session.pause(); openURL(url) } },
                isPaused: session.isPaused, animatesLayout: false, reservesStatusSpace: true)
                .accessibilityIdentifier("music.active.preview")
            }
            .id(track.trackId)
            SkydownPremiumIconAction(systemImage: "xmark", tint: AppColors.secondaryText(for: scheme),
                colorScheme: scheme, size: SkydownActionTokens.minimumTarget,
                accessibilityLabel: AppLocalized.text("music.player.close", fallback: "Player schließen")) {
                    session.stop()
                }
                .accessibilityIdentifier("music.active.preview.clear")
            }
            }
            .transition(.opacity)
        }
    }
}
