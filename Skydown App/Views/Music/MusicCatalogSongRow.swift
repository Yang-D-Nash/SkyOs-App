import SwiftUI

/// One explicit primary action; related clips stay secondary, not a prerequisite to playback.
struct MusicCatalogSongRow: View {
    let song: ArtistVideoCatalog.Song
    let onSelect: (SkydownYouTubeVideoItem) -> Void
    @Environment(\.colorScheme) private var colorScheme

    private var playable: [SkydownVideoHubItem] { song.videos.filter { $0.youTubeItem != nil } }
    private var thumbnailURL: String? {
        guard let id = playable.first?.sourceFileID, id.count == 11,
              id.allSatisfy({ $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "_" || $0 == "-") }) else { return nil }
        return "https://i.ytimg.com/vi/\(id)/mqdefault.jpg"
    }

    var body: some View {
        if let primary = playable.first, let item = primary.youTubeItem {
            VStack(alignment: .leading, spacing: 8) {
                Button { onSelect(item) } label: {
                    HStack(alignment: .center, spacing: 12) {
                        MusicArtworkThumbnail(imageURL: thumbnailURL, size: 56,
                                              fallbackSymbol: "play.rectangle", colorScheme: colorScheme)
                            .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(song.title).font(.headline)
                                .foregroundStyle(AppColors.text(for: colorScheme))
                            Text(primary.catalogMetadata.format == "shorts" ? "YouTube · Shorts" : "YouTube · Video")
                                .font(.caption).foregroundStyle(AppColors.secondaryText(for: colorScheme))
                        }.fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                        Image(systemName: "play.circle.fill").font(.title2)
                            .foregroundStyle(AppColors.accent(for: colorScheme)).accessibilityHidden(true)
                    }.frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityHint(AppLocalized.text("music.catalog.open_player", fallback: "YouTube-Player öffnen"))
                .accessibilityIdentifier("music.catalog.play.\(primary.id)")
                if playable.count > 1 {
                    DisclosureGroup {
                        ForEach(Array(playable.dropFirst())) { video in
                            if let item = video.youTubeItem {
                                Button { onSelect(item) } label: {
                                    Label(video.title, systemImage: video.catalogMetadata.format == "shorts" ? "play.rectangle.on.rectangle" : "play.rectangle")
                                        .font(.subheadline).multilineTextAlignment(.leading)
                                        .fixedSize(horizontal: false, vertical: true)
                                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                                }.buttonStyle(.plain)
                            }
                        }
                    } label: {
                        Text(AppLocalized.text("music.catalog.related", fallback: "Weitere Videos") + " (\(playable.count - 1))")
                            .font(.subheadline).frame(minHeight: 44)
                    }
                }
            }
            .padding(14)
            .skydownPanelSurface(colorScheme: colorScheme,
                                 cornerRadius: SkydownLayout.cardCornerRadius, appearance: .quiet)
        }
    }
}
