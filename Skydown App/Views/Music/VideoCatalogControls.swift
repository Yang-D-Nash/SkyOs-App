import SwiftUI

struct VideoCatalogControls: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Binding var query: VideoCatalogQuery
    let videos: [SkydownVideoHubItem]
    let artistIndex: VideoCatalogArtistIndex
    let resultCount: Int
    let colorScheme: ColorScheme
    var onBrowseRequested: (() -> Void)? = nil
    @State private var showsFilters = false
    private var detailFilterCount: Int {
        [query.channel, query.format, query.songID].filter { !$0.isEmpty }.count +
            ((!query.artist.isEmpty || !query.artistPageID.isEmpty) ? 1 : 0)
    }

    private var channels: [String] { Array(Set(videos.map(\.catalogChannel).filter { !$0.isEmpty })).sorted() }
    private var artists: [VideoCatalogArtistOption] {
        artistIndex.options(credits: Array(Set(videos.flatMap(\.catalogArtistLabels))).sorted(),
                            artist: query.artist, pageID: query.artistPageID)
    }
    private var artistSelection: Binding<String> {
        Binding(get: { artistIndex.selectionID(artist: query.artist, pageID: query.artistPageID) }, set: { id in
            var updated = query
            if id.isEmpty { updated.artist = ""; updated.artistPageID = "" }
            else if let option = artists.first(where: { $0.id == id }) {
                updated.artist = option.artist; updated.artistPageID = option.pageID
            } else { return }
            query = updated
        })
    }
    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
            SkydownTextInput(title: AppLocalized.text("video.catalog.search", fallback: "Katalog durchsuchen"),
                text: $query.text, colorScheme: colorScheme,
                placeholder: AppLocalized.text("video.catalog.placeholder", fallback: "Song, Artist oder Videotitel"),
                capitalization: .never)
            VideoCategoryRail(selection: $query.category, videos: videos, colorScheme: colorScheme,
                onSelect: onBrowseRequested)
            DisclosureGroup(isExpanded: $showsFilters.animation(reduceMotion ? nil : SkydownMotion.statusTransition)) {
              LazyVGrid(columns: dynamicTypeSize.isAccessibilitySize
                ? [GridItem(.flexible(), alignment: .leading)]
                : [GridItem(.adaptive(minimum: 145), alignment: .leading)], alignment: .leading, spacing: 8) {
                selector(AppLocalized.text("video.catalog.channel", fallback: "Kanal"), selection: $query.channel,
                         values: channels.map { ($0, $0) })
                selector(AppLocalized.text("video.catalog.format", fallback: "Format"), selection: $query.format,
                         values: [("videos", AppLocalized.text("video.catalog.videos", fallback: "Videos")), ("shorts", "Shorts"),
                                  ("streams", AppLocalized.text("video.catalog.streams", fallback: "Livestreams"))].filter { format in
                            videos.contains { $0.catalogMetadata.format == format.0 }
                         })
                if !artists.isEmpty {
                    selector("Artist", selection: artistSelection, values: artists.map { ($0.id, $0.title) })
                }
                let songs = Dictionary(grouping: videos.filter { !$0.catalogMetadata.songID.isEmpty },
                                       by: { $0.catalogMetadata.songID })
                if !songs.isEmpty || !query.songID.isEmpty {
                    selector(AppLocalized.text("video.catalog.song_filter", fallback: "Song"), selection: $query.songID,
                             values: songs.map { id, media in
                                 (id, media.first?.catalogMetadata.songTitle ?? id)
                             }.sorted { $0.1.localizedStandardCompare($1.1) == .orderedAscending })
                }
              }
            } label: {
                Text(AppLocalized.text("video.catalog.detail_filters", fallback: "More filters") +
                     (detailFilterCount > 0 ? " (\(detailFilterCount))" : ""))
                    .font(AppTypography.buttonLabel).frame(minHeight: SkydownLayout.minimumTouchTarget)
            }
            VideoCatalogSummary(resultCount: resultCount, loadedCount: videos.count,
                isFiltered: query.isActive, colorScheme: colorScheme, onReset: { query = .init() })
        }
        .accessibilityIdentifier("video.catalog.controls")
        .transaction { if reduceMotion { $0.animation = nil } }
    }

    private func selector(_ title: String, selection: Binding<String>, values: [(String, String)]) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(AppTypography.bodyCaption).foregroundStyle(AppColors.secondaryText(for: colorScheme))
            Picker(title, selection: selection) {
                Text(AppLocalized.text("video.catalog.all", fallback: "Alle")).tag("")
                if !selection.wrappedValue.isEmpty, !values.contains(where: { $0.0 == selection.wrappedValue }) {
                    Text(AppLocalized.text("video.catalog.filter_unavailable", fallback: "No longer in catalog"))
                        .tag(selection.wrappedValue)
                }
                ForEach(values, id: \.0) { value in Text(value.1).tag(value.0) }
            }
            .pickerStyle(.menu).labelsHidden().accessibilityLabel(title)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .background(AppColors.secondaryBackground(for: colorScheme), in: RoundedRectangle(cornerRadius: 12))
        }
    }
}
