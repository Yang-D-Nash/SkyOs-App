import SwiftUI

struct VideoCatalogEditor: View {
    @State private var expanded = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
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
        DisclosureGroup(isExpanded: $expanded.animation(reduceMotion ? nil : SkydownMotion.statusTransition)) {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
                Text(AppLocalized.text("music.video_catalog_editor.local_assignment_save_via", fallback: "Lokale Zuordnung · über den Videoeditor speichern. Aufheben lässt Titel und Artistnamen stehen."))
                    .font(.inter(.caption)).foregroundStyle(AppColors.secondaryText(for: colorScheme))
                if !linkedSongs.isEmpty || !metadata.songID.isEmpty {
                    SkydownEditorChoiceField(label: AppLocalized.text("video.catalog.song_filter", fallback: "Song"),
                        selection: selectedSong, choices: songChoices, colorScheme: colorScheme)
                }
                SkydownTextInput(title: AppLocalized.text("video.catalog.channel", fallback: "Kanal"),
                    text: $metadata.channel, colorScheme: colorScheme, placeholder: "Skydown / ZweiZwei")
                SkydownEditorChoiceField(label: AppLocalized.text("video.catalog.format", fallback: "Format"),
                    selection: $metadata.format, choices: [unassigned,
                        .init(id: "videos", title: AppLocalized.text("video.catalog.videos", fallback: "Video")),
                        .init(id: "shorts", title: "Short"),
                        .init(id: "streams", title: AppLocalized.text("video.catalog.streams", fallback: "Livestream"))], colorScheme: colorScheme)
                SkydownEditorChoiceField(label: AppLocalized.text("video.catalog.category", fallback: "Kategorie"),
                    selection: $metadata.category, choices: [unassigned] + VideoCatalogCategory.allCases.map {
                        .init(id: $0.rawValue, title: $0.title)
                    }, colorScheme: colorScheme)
                SkydownTextInput(title: AppLocalized.text("video.catalog.artists", fallback: "Artistnamen, mit Komma getrennt"),
                    text: artistText, colorScheme: colorScheme, placeholder: "MAVE040, JANNO")
                SkydownTextInput(title: AppLocalized.text("video.catalog.song", fallback: "Songtitel (optional)"),
                    text: $metadata.songTitle, colorScheme: colorScheme, placeholder: "")
                Text(AppLocalized.text("video.catalog.editor_hint", fallback: "Namen dienen der Katalogsuche. Sie vergeben keine Artist-Seiten oder Kontorechte."))
                    .font(AppTypography.bodyCaption).foregroundStyle(AppColors.secondaryText(for: colorScheme))
            }.padding(.top, 8)
        } label: {
            Label(AppLocalized.text("video.catalog.organize", fallback: "Katalog-Zuordnung"), systemImage: "square.grid.2x2")
                .font(.inter(.subheadline).weight(.semibold)).frame(minHeight: 48)
        }
        .padding(14).skydownPanelSurface(colorScheme: colorScheme, accent: SkydownAtmosphereWorld.video.palette(for: colorScheme).key,
            cornerRadius: SkydownLayout.elevatedPanelRadius, appearance: .quiet)
        .accessibilityIdentifier("video.catalog.editor")
    }

    private var unassigned: SkydownEditorChoice {
        .init(id: "", title: AppLocalized.text("video.catalog.unspecified", fallback: "Nicht zugeordnet"))
    }
    private var songChoices: [SkydownEditorChoice] {
        let videoTitles = Dictionary(catalogVideos.map { ($0.catalogMetadata.songID, $0.title) },
            uniquingKeysWith: { first, _ in first })
        var choices = [unassigned] + linkedSongs.map { song in
            let fallback = (videoTitles[song.songID] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let title = song.songTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                ? (fallback.isEmpty ? song.songID : fallback) : song.songTitle
            return SkydownEditorChoice(id: song.songID, title: title)
        }
        if !metadata.songID.isEmpty && !choices.contains(where: { $0.id == metadata.songID }) {
            choices.append(.init(id: metadata.songID, title: metadata.songTitle.isEmpty ? metadata.songID : metadata.songTitle))
        }
        return choices
    }
}
