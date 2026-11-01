import SwiftUI

struct ArtistVideoCatalogSection: View {
    let artistPageID: String
    @ObservedObject var model: ArtistVideoCatalogViewModel
    var artistName: String = ""
    var onOpenVideo: (() -> Void)? = nil
    @State private var visibleCount = 6
    @State private var selectedVideo: SkydownYouTubeVideoItem?
    @State private var search = ""
    @State private var format = ArtistVideoCatalog.Format.all
    @State private var category = ""
    @State private var unavailableVideoTitle: String?
    @Environment(\.colorScheme) private var scheme
    private var results: [ArtistVideoCatalog.Song] {
        ArtistVideoCatalog.filteredSongs(model.songs, search: search, format: format).compactMap { song in
            let videos = song.videos.filter { category.isEmpty || $0.catalogMetadata.category == category }
            return videos.isEmpty ? nil : ArtistVideoCatalog.Song(id: song.id, title: song.title, videos: videos)
        }
    }
    private var videos: [SkydownVideoHubItem] { model.songs.flatMap(\.videos) }
    private var videoIDs: [String] { videos.map(\.id) }
    private var resultVideoCount: Int { results.reduce(0) { $0 + $1.videos.count } }
    private var hasActiveFilters: Bool { !search.isEmpty || format != .all || !category.isEmpty }
    private var catalogControls: some View {
        MusicCatalogControls(search: $search, format: $format,
            availableFormats: Set(videos.compactMap { ArtistVideoCatalog.Format(rawValue: $0.catalogMetadata.format) }.filter { $0 != .all }),
            showsSearch: !videos.isEmpty || !search.isEmpty, showsReset: !results.isEmpty,
            hasCategoryFilter: !category.isEmpty, onResetFilters: resetFilters)
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingDense) {
                Text(artistName.isEmpty
                    ? AppLocalized.text("artist.catalog.title", fallback: "Songs & Videos")
                    : String(format: AppLocalized.text("artist.catalog.artist_videos", fallback: "Videos von %@"), artistName))
                    .font(AppTypography.sectionHeadline)
                    .foregroundStyle(AppColors.text(for: scheme))
                    .accessibilityAddTraits(.isHeader)
                Text(AppLocalized.text("artist.catalog.context", fallback: "Musikvideos, Live-Momente und weitere Clips."))
                    .font(AppTypography.bodyCaption)
                    .foregroundStyle(AppColors.secondaryText(for: scheme))
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let unavailableVideoTitle {
                SkydownStatePanel(title: "Video nicht mehr im Katalog", message: "\(unavailableVideoTitle) ist nicht mehr in dieser geladenen Artist-Auswahl verfügbar. Deine Filter bleiben erhalten.",
                    colorScheme: scheme, systemImage: "film", actionTitle: "Hinweis schließen",
                    action: { self.unavailableVideoTitle = nil })
            }
            if model.isLoading || model.artistPageID != artistPageID {
                SkydownStatePanel(title: "Songs & Videos werden geladen", message: "Die Verknüpfungen werden abgerufen. Es startet keine Wiedergabe.",
                    colorScheme: scheme, systemImage: "music.note", isLoading: true)
            } else if model.failed {
                SkydownStatePanel(title: AppLocalized.text("artist.catalog.error", fallback: "Katalog konnte nicht geladen werden."),
                    message: "Prüfe deine Verbindung. Erneut laden ruft nur den Katalog ab und startet keine Wiedergabe.", colorScheme: scheme,
                    actionTitle: AppLocalized.text("artist.catalog.retry", fallback: "Erneut laden"),
                    action: { model.load(artistPageID: artistPageID) }, tone: .error)
            } else if model.songs.isEmpty {
                if !category.isEmpty { ArtistVideoCategoryPicker(selection: $category, videos: videos, colorScheme: scheme) }
                if hasActiveFilters { catalogControls }
                SkydownStatePanel(title: AppLocalized.text("artist.catalog.empty", fallback: "Noch keine verknüpften Videos."),
                    message: "Aktuell werden keine veröffentlichten YouTube-Videos für diese Artist-Seite angezeigt. Entfernte Verknüpfungen werden nicht durch andere Artists ersetzt.", colorScheme: scheme, systemImage: "film",
                    actionTitle: hasActiveFilters ? AppLocalized.text("video.catalog.reset", fallback: "Filter zurücksetzen") : nil, action: hasActiveFilters ? resetFilters : nil)
            } else {
                ArtistVideoCategoryPicker(selection: $category, videos: videos, colorScheme: scheme)
                catalogControls
                Text(String(format: AppLocalized.text("artist.catalog.result_summary", fallback: "Videos: %1$d · Werke: %2$d"), resultVideoCount, results.count))
                    .font(AppTypography.bodyCaption)
                    .foregroundStyle(AppColors.secondaryText(for: scheme))
                if results.isEmpty {
                    SkydownStatePanel(title: AppLocalized.text("video.catalog.empty", fallback: "Keine passenden Videos"),
                        message: "Es gibt verknüpfte Videos, aber keine passen zu deiner Auswahl.", colorScheme: scheme, systemImage: "magnifyingglass",
                        actionTitle: AppLocalized.text("video.catalog.reset", fallback: "Filter zurücksetzen"), action: resetFilters)
                }
                ForEach(results.prefix(visibleCount)) { song in
                    MusicCatalogSongRow(song: song) { item in
                        unavailableVideoTitle = nil
                        onOpenVideo?()
                        selectedVideo = item
                    }
                }
                if results.count > visibleCount {
                    Button(AppLocalized.text("artist.catalog.more", fallback: "Weitere Songs & Videos")) {
                        visibleCount += 6
                    }.frame(minHeight: 44)
                }
            }
        }
        .padding(.vertical, SkydownLayout.stackSpacingCompact)
        .onChange(of: artistPageID) { _, _ in
            visibleCount = 6
            selectedVideo = nil
            search = ""
            format = .all
            category = ""
            unavailableVideoTitle = nil
        }
        .onChange(of: [search, format.rawValue, category]) { _, _ in visibleCount = 6 }
        .onChange(of: model.contentRevision) { _, _ in
            guard model.artistPageID == artistPageID, !model.isLoading, !model.failed,
                  let selectedVideo, !videoIDs.contains(selectedVideo.id) else { return }
            unavailableVideoTitle = selectedVideo.title
            self.selectedVideo = nil
        }
        .sheet(item: $selectedVideo) { YouTubeEmbedPlayerView(item: $0) }
    }

    private func resetFilters() {
        search = ""
        format = .all
        category = ""
    }
}
