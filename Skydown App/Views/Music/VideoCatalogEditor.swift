import SwiftUI

struct VideoCatalogEditor: View {
    @Binding var metadata: VideoCatalogMetadata
    let colorScheme: ColorScheme
    var catalogVideos: [SkydownVideoHubItem] = []

    private var linkedSongs: [VideoCatalogMetadata] {
        Dictionary(grouping: catalogVideos.map(\.catalogMetadata).filter { !$0.songID.isEmpty },
                   by: \.songID).compactMap { $0.value.first }
            .sorted { $0.songTitle.localizedStandardCompare($1.songTitle) == .orderedAscending }
    }

    private var selectedSong: Binding<String> {
        Binding(get: { metadata.songID }, set: { id in
            metadata.songID = id
            if let song = linkedSongs.first(where: { $0.songID == id }) {
                metadata.songTitle = song.songTitle
                metadata.artists = song.artists
            }
        })
    }

    private var artistText: Binding<String> {
        Binding(get: { metadata.artists.joined(separator: ", ") },
                set: { metadata.artists = $0.components(separatedBy: ",") })
    }

    var body: some View {
        DisclosureGroup(AppLocalized.text("video.catalog.organize", fallback: "Katalog-Zuordnung")) {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
                if !linkedSongs.isEmpty {
                    Picker(AppLocalized.text("video.catalog.song_filter", fallback: "Song"), selection: selectedSong) {
                        Text(AppLocalized.text("video.catalog.unspecified", fallback: "Nicht zugeordnet")).tag("")
                        ForEach(linkedSongs, id: \.songID) { song in Text(song.songTitle).tag(song.songID) }
                        if !metadata.songID.isEmpty && !linkedSongs.contains(where: { $0.songID == metadata.songID }) {
                            Text(metadata.songTitle).tag(metadata.songID)
                        }
                    }.frame(minHeight: 44)
                }
                SkydownTextInput(title: AppLocalized.text("video.catalog.channel", fallback: "Kanal"),
                    text: $metadata.channel, colorScheme: colorScheme, placeholder: "Skydown / ZweiZwei")
                Picker(AppLocalized.text("video.catalog.format", fallback: "Format"), selection: $metadata.format) {
                    Text(AppLocalized.text("video.catalog.unspecified", fallback: "Nicht zugeordnet")).tag("")
                    Text(AppLocalized.text("video.catalog.videos", fallback: "Video")).tag("videos")
                    Text("Short").tag("shorts")
                    Text(AppLocalized.text("video.catalog.streams", fallback: "Livestream")).tag("streams")
                }
                Picker(AppLocalized.text("video.catalog.category", fallback: "Kategorie"), selection: $metadata.category) {
                    Text(AppLocalized.text("video.catalog.unspecified", fallback: "Nicht zugeordnet")).tag("")
                    ForEach(VideoCatalogCategory.allCases) { category in Text(category.title).tag(category.rawValue) }
                }
                SkydownTextInput(title: AppLocalized.text("video.catalog.artists", fallback: "Artistnamen, mit Komma getrennt"),
                    text: artistText, colorScheme: colorScheme, placeholder: "MAVE040, JANNO")
                SkydownTextInput(title: AppLocalized.text("video.catalog.song", fallback: "Songtitel (optional)"),
                    text: $metadata.songTitle, colorScheme: colorScheme, placeholder: "")
                Text(AppLocalized.text("video.catalog.editor_hint", fallback: "Namen dienen der Katalogsuche. Sie vergeben keine Artist-Seiten oder Kontorechte."))
                    .font(AppTypography.bodyCaption).foregroundStyle(AppColors.secondaryText(for: colorScheme))
            }.padding(.top, 8)
        }
        .accessibilityIdentifier("video.catalog.editor")
    }
}
