import SwiftUI

/// Explicit platform actions. Spotify/Instagram leave the app; YouTube retains its existing route.
struct CollaborationSocialActions: View {
    let spotifyURL: URL?
    let instagramURL: URL?
    let youtubeURL: URL?
    let colorScheme: ColorScheme
    let onOpenYouTube: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
            if let spotifyURL {
                destinationLink(title: AppLocalized.text("videohub.social.spotify", fallback: "Spotify"), url: spotifyURL)
            }
            if let instagramURL {
                destinationLink(title: AppLocalized.text("videohub.social.instagram", fallback: "Instagram"), url: instagramURL)
            }
            if let youtubeURL {
                SkydownBrandActionButton(
                    title: AppLocalized.text("videohub.social.youtube", fallback: "YouTube"),
                    systemImage: "play.rectangle", accent: AppColors.youtube(for: colorScheme),
                    colorScheme: colorScheme, role: .muted,
                    action: { onOpenYouTube(youtubeURL.absoluteString) }
                )
            }
            if spotifyURL == nil && instagramURL == nil && youtubeURL == nil {
                Text(AppLocalized.text("videohub.social.pending", fallback: "Social links to follow"))
                    .font(AppTypography.bodyCaption)
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
            }
        }
    }

    private func destinationLink(title: String, url: URL) -> some View {
        Link(destination: url) {
            HStack {
                Text(title)
                    .font(AppTypography.buttonLabel)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                Image(systemName: "arrow.up.right").accessibilityHidden(true)
            }
            .foregroundStyle(AppColors.text(for: colorScheme))
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .frame(minHeight: SkydownLayout.minimumTouchTarget)
            .skydownPanelSurface(colorScheme: colorScheme, appearance: .quiet)
        }
        .accessibilityHint(AppLocalized.text("video.social.external_hint", fallback: "Opens an external service"))
    }
}
