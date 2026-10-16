import SwiftUI

struct VideoCatalogControls: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Binding var query: VideoCatalogQuery
    let videos: [SkydownVideoHubItem]
    let resultCount: Int
    let colorScheme: ColorScheme

    private var channels: [String] { Array(Set(videos.map(\.catalogChannel).filter { !$0.isEmpty })).sorted() }
    private var artists: [String] { Array(Set(videos.flatMap(\.catalogArtistLabels))).sorted() }
    private var categories: [VideoCatalogCategory] {
        VideoCatalogCategory.allCases.filter { category in videos.contains { $0.catalogMetadata.category == category.rawValue } }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
            SkydownTextInput(title: AppLocalized.text("video.catalog.search", fallback: "Katalog durchsuchen"),
                text: $query.text, colorScheme: colorScheme,
                placeholder: AppLocalized.text("video.catalog.placeholder", fallback: "Song, Artist oder Videotitel"),
                capitalization: .never)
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
                    selector("Artist", selection: $query.artist, values: artists.map { ($0, $0) })
                }
                let songs = Dictionary(grouping: videos.filter { !$0.catalogMetadata.songID.isEmpty },
                                       by: { $0.catalogMetadata.songID })
                if !songs.isEmpty {
                    selector(AppLocalized.text("video.catalog.song_filter", fallback: "Song"), selection: $query.songID,
                             values: songs.map { id, media in
                                 (id, media.first?.catalogMetadata.songTitle ?? id)
                             }.sorted { $0.1.localizedStandardCompare($1.1) == .orderedAscending })
                }
                if !categories.isEmpty {
                    selector(AppLocalized.text("video.catalog.category", fallback: "Kategorie"), selection: $query.category,
                             values: categories.map { ($0.rawValue, $0.title) })
                }
            }
            HStack(alignment: .firstTextBaseline) {
                Text("\(resultCount) / \(videos.count)")
                    .font(AppTypography.bodyCaption).foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    .accessibilityLabel(AppLocalized.text("video.catalog.results", fallback: "Treffer") + ": \(resultCount)")
                Spacer()
                if query.isActive {
                    Button(AppLocalized.text("video.catalog.reset", fallback: "Filter zurücksetzen")) { query = .init() }
                        .font(.subheadline).frame(minHeight: 44)
                }
            }
        }
        .accessibilityIdentifier("video.catalog.controls")
    }

    private func selector(_ title: String, selection: Binding<String>, values: [(String, String)]) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(AppTypography.bodyCaption).foregroundStyle(AppColors.secondaryText(for: colorScheme))
            Picker(title, selection: selection) {
                Text(AppLocalized.text("video.catalog.all", fallback: "Alle")).tag("")
                ForEach(values, id: \.0) { value in Text(value.1).tag(value.0) }
            }
            .pickerStyle(.menu).labelsHidden().accessibilityLabel(title)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .background(AppColors.secondaryBackground(for: colorScheme), in: RoundedRectangle(cornerRadius: 12))
        }
    }
}
