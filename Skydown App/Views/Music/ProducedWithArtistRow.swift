import SwiftUI

struct ProducedWithArtistRow: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let artist: SkydownProducedWithArtist
    let colorScheme: ColorScheme
    var works: [SkydownYouTubeVideoItem] = []
    let onOpenYouTube: (String) -> Void

    private var roleLabel: String {
        let trimmedRole = artist.role.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedRole.isEmpty {
            return AppLocalized.text("videohub.label.collab_default", fallback: "Kollaboration")
        }
        return trimmedRole
    }

    private var imageURL: URL? {
        guard let imageURLString = artist.imageURLString, !imageURLString.isEmpty else {
            return nil
        }

        return URL(string: imageURLString)
    }

    private var spotifyURL: URL? {
        canonicalSpotifyArtistURL(artist.spotifyArtistID)
    }

    private var instagramURL: URL? {
        guard let instagramURLString = artist.instagramURLString, !instagramURLString.isEmpty else {
            return nil
        }

        return URL(string: instagramURLString)
    }

    private var youtubeURL: URL? {
        guard let youtubeURLString = artist.youtubeURLString, !youtubeURLString.isEmpty else {
            return nil
        }

        return URL(string: youtubeURLString)
    }

    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact))
            : AnyLayout(HStackLayout(alignment: .top, spacing: SkydownLayout.stackSpacingCompact))
        layout {
            previewArtwork
                .frame(width: 56, height: 56)
                .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous))

            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
                Text(
                    artist.vibe.isEmpty
                        ? roleLabel
                        : "\(roleLabel) · \(artist.vibe)"
                )
                .font(.caption2.weight(.semibold))
                .foregroundColor(AppColors.secondaryText(for: colorScheme).opacity(0.92))
                Text(artist.name)
                    .font(AppTypography.cardTitle)
                    .foregroundColor(AppColors.text(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)

                if !artist.highlight.isEmpty {
                    Text(artist.highlight)
                        .font(AppTypography.bodyCaption)
                        .foregroundColor(AppColors.secondaryText(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    Text(AppLocalized.text("videohub.collab.highlight.pending", fallback: "Profil wird erweitert."))
                        .font(.caption.weight(.semibold))
                        .foregroundColor(AppColors.secondaryText(for: colorScheme).opacity(0.82))
                        .fixedSize(horizontal: false, vertical: true)
                }

                CollaborationSocialActions(
                    spotifyURL: spotifyURL, instagramURL: instagramURL, youtubeURL: youtubeURL,
                    colorScheme: colorScheme, onOpenYouTube: onOpenYouTube
                )
                if !works.isEmpty {
                    DisclosureGroup {
                        ForEach(works) { work in
                            SkydownBrandActionButton(
                                title: work.title, systemImage: "play.rectangle",
                                accent: AppColors.accentMystic(for: colorScheme),
                                colorScheme: colorScheme, role: .muted,
                                action: { onOpenYouTube(work.urlString) }
                            )
                        }
                    } label: {
                        Text("\(AppLocalized.text("collaboration.works", fallback: "Linked works")) · \(works.count)")
                            .font(AppTypography.buttonLabel)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(minHeight: SkydownLayout.minimumTouchTarget)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [
                    AppColors.cardBackground(for: colorScheme).opacity(colorScheme == .dark ? 0.97 : 0.99),
                    AppColors.secondaryBackground(for: colorScheme).opacity(colorScheme == .dark ? 0.58 : 0.54)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .overlay(
            RoundedRectangle(cornerRadius: SkydownLayout.messageBubbleRadius, style: .continuous)
                .stroke(AppColors.accentMystic(for: colorScheme).opacity(0.09), lineWidth: 0.8)
        )
        .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.messageBubbleRadius, style: .continuous))
    }

    private var previewArtwork: some View {
        Group {
            if let imageURL {
                AsyncImage(url: imageURL) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    default:
                        fallbackArtwork
                    }
                }
            } else {
                fallbackArtwork
            }
        }
    }

    private var fallbackArtwork: some View {
        ZStack {
            LinearGradient(
                colors: [
                    AppColors.accentMystic(for: colorScheme).opacity(0.82),
                    AppColors.accent(for: colorScheme).opacity(0.70)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Text(String(artist.name.prefix(1)).uppercased())
                .font(.title2.weight(.bold))
                .foregroundColor(.white)
        }
    }
}
