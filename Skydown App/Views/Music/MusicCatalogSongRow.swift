import SwiftUI

/// One explicit primary action; related clips stay secondary, not a prerequisite to playback.
struct MusicCatalogSongRow: View {
    let song: ArtistVideoCatalog.Song
    var selection = ArtistVideoSelection()
    var relatedWindow: Binding<MusicRelatedVideoWindow>? = nil
    let onSelect: (SkydownYouTubeVideoItem) -> Void
    @Environment(\.colorScheme) private var colorScheme

    private var playable: [SkydownVideoHubItem] { song.videos.filter { $0.youTubeItem != nil } }
    var body: some View {
        if let primary = playable.first, let item = primary.youTubeItem {
            VStack(alignment: .leading, spacing: 8) {
                MusicVideoClipRow(title: song.title,
                    metadata: primary.catalogMetadata.format == "streams"
                        ? "YouTube · " + AppLocalized.text("artist.catalog.live", fallback: "Streams")
                        : primary.catalogMetadata.format == "shorts" ? "YouTube · Shorts" : "YouTube · Video",
                    artworkURL: skydownYouTubeThumbnailURL(from: item.urlString)?.absoluteString,
                    identifier: "music.catalog.play.\(primary.id)", colorScheme: colorScheme,
                    isSelected: selection.matches(id: item.id, url: item.urlString),
                    onSelect: { onSelect(item) })
                if playable.count > 1 {
                    MusicRelatedVideoPicker(items: playable.dropFirst().compactMap(\.youTubeItem), alwaysDisclose: true,
                        disclosureTitle: AppLocalized.text("music.catalog.versions", fallback: "Weitere Versionen"),
                        selection: selection, retainedWindow: relatedWindow, onSelect: onSelect)
                }
            }
            // Keine Kästen (Owner 03.12. „keine Kanten“): ruhige Liste mit feiner Trennlinie statt Karte je Werk.
            .padding(.vertical, 14)
            .overlay(alignment: .bottom) {
                Rectangle().fill(AppColors.hairline(for: colorScheme)).frame(height: 1).accessibilityHidden(true)
            }
        }
    }
}
