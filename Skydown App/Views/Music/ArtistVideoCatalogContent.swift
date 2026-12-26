import SwiftUI

struct ArtistVideoCatalogContent: View {
    let artistPageID: String
    @ObservedObject var model: ArtistVideoCatalogViewModel
    var artistName: String = ""
    var onOpenVideo: (() -> Void)? = nil
    var onRetry: (() -> Void)? = nil
    var isContextCurrent: () -> Bool = { true }
    @Binding var presentation: ArtistVideoCatalogPresentation
    @State private var selectedVideo: SkydownYouTubeVideoItem?
    private var search: String { presentation.search }
    private var format: ArtistVideoCatalog.Format { ArtistVideoCatalog.Format(rawValue: presentation.formatRawValue) ?? .all }
    private var formatSelection: Binding<ArtistVideoCatalog.Format> {
        Binding(get: { format }, set: { presentation.formatRawValue = $0.rawValue })
    }
    private var category: String { presentation.category }
    private var visibleCount: Int { presentation.visibleCount }
    private var unavailableVideoTitle: String? { presentation.unavailableVideoTitle }
    @Environment(\.colorScheme) private var scheme
    private var results: [ArtistVideoCatalog.Song] {
        ArtistVideoCatalog.filteredSongs(model.songs, search: search, format: format).compactMap { song in
            let videos = song.videos.filter { category.isEmpty || $0.catalogMetadata.category == category }
            return videos.isEmpty ? nil : ArtistVideoCatalog.Song(id: song.id, title: song.title, videos: videos)
        }
    }
    private var videos: [SkydownVideoHubItem] { model.songs.flatMap(\.videos) }
    private var resultVideoCount: Int { results.reduce(0) { $0 + $1.videos.count } }
    private var hasActiveFilters: Bool { !search.isEmpty || format != .all || !category.isEmpty }
    private var catalogControls: some View {
        MusicCatalogControls(search: $presentation.search, format: formatSelection,
            availableFormats: Set(videos.compactMap { ArtistVideoCatalog.Format(rawValue: $0.catalogMetadata.format) }.filter { $0 != .all }),
            showsSearch: !videos.isEmpty || !search.isEmpty, showsReset: !results.isEmpty,
            hasCategoryFilter: !category.isEmpty, onResetFilters: resetFilters)
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // The Artist workspace already names the person, pane and purpose.
            if artistName.isEmpty {
                SkydownScreenHeading(title: AppLocalized.text("artist.catalog.title", fallback: "Songs & Videos"),
                    colorScheme: scheme, subtitle: AppLocalized.text("artist.catalog.context", fallback: "Music videos, live moments and more clips."))
            }
            if let unavailableVideoTitle {
                SkydownStatePanel(title: AppLocalized.text("video.selection.unavailable.title", fallback: "Video nicht mehr im Katalog"), message: "\(unavailableVideoTitle) ist nicht mehr in dieser geladenen Artist-Auswahl verfügbar. Deine Filter bleiben erhalten.",
                    colorScheme: scheme, systemImage: "film", actionTitle: "Hinweis schließen",
                    action: { presentation.unavailableVideoTitle = nil })
            }
            if model.isLoading || model.artistPageID != artistPageID {
                SkydownStatePanel(title: "Songs & Videos werden geladen", message: "Die Verknüpfungen werden abgerufen. Es startet keine Wiedergabe.",
                    colorScheme: scheme, systemImage: "music.note", isLoading: true)
            } else if model.failed {
                SkydownStatePanel(title: AppLocalized.text("artist.catalog.error", fallback: "Katalog konnte nicht geladen werden."),
                    message: AppLocalized.text("media.notice.catalog_failed", fallback: "Check your connection, then reload the catalog. This won’t start playback."), colorScheme: scheme,
                    actionTitle: AppLocalized.text("artist.catalog.retry", fallback: "Erneut laden"),
                    action: { guard isContextCurrent() else { return }; (onRetry ?? { model.retry(artistPageID: artistPageID) })() }, tone: .error)
            } else if model.songs.isEmpty {
                if !category.isEmpty { ArtistVideoCategoryPicker(selection: $presentation.category, videos: videos, colorScheme: scheme) }
                if hasActiveFilters { catalogControls }
                SkydownStatePanel(title: AppLocalized.text("artist.catalog.empty", fallback: "Noch keine verknüpften Videos."),
                    message: "Aktuell werden keine veröffentlichten YouTube-Videos für diese Artist-Seite angezeigt. Entfernte Verknüpfungen werden nicht durch andere Artists ersetzt.", colorScheme: scheme, systemImage: "film",
                    actionTitle: hasActiveFilters ? AppLocalized.text("video.catalog.reset", fallback: "Filter zurücksetzen") : nil, action: hasActiveFilters ? resetFilters : nil)
            } else {
                ArtistVideoCategoryPicker(selection: $presentation.category, videos: videos, colorScheme: scheme)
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
                    MusicCatalogSongRow(song: song, selection: presentation.selection,
                        relatedWindow: $presentation.relatedWindow(for: "song:" + song.id)) { item in
                        guard isContextCurrent(), presentation.artistPageID == artistPageID else { return }
                        guard model.artistPageID == artistPageID, !model.isLoading, !model.failed,
                              let current = SongVideoHandoff.currentVideo(item, songs: model.songs) else {
                            presentation.unavailableVideoTitle = item.title
                            return
                        }
                        presentation.unavailableVideoTitle = nil
                        presentation.selection.select(id: current.id, url: current.urlString)
                        onOpenVideo?()
                        selectedVideo = current
                    }
                }
                if results.count > visibleCount {
                    SkydownBrandActionButton(title: AppLocalized.text("artist.catalog.more", fallback: "Weitere Songs & Videos"), // Phase 8: sichtbarer Zustand
                        systemImage: "chevron.down", accent: AppColors.accent(for: scheme), colorScheme: scheme, role: .muted) { presentation.visibleCount += 6 }
                        .padding(.top, SkydownLayout.stackSpacingCompact).accessibilityIdentifier("artist.catalog.more")
                }
            }
        }
        .padding(.vertical, SkydownLayout.stackSpacingCompact)
        .onAppear { presentation.enter(artistPageID: artistPageID); reconcileSelection() }
        .onChange(of: artistPageID) { _, next in
            presentation.enter(artistPageID: next)
            selectedVideo = nil
        }
        .onChange(of: [search, format.rawValue, category]) { _, _ in presentation.visibleCount = 6 }
        .onChange(of: model.contentRevision) { _, _ in
            reconcileSelection()
            guard model.artistPageID == artistPageID, !model.isLoading, !model.failed,
                  let selectedVideo,
                  SongVideoHandoff.currentVideo(selectedVideo, songs: model.songs) == nil else { return }
            presentation.unavailableVideoTitle = selectedVideo.title
            self.selectedVideo = nil
        }
        .sheet(item: $selectedVideo) { YouTubeEmbedPlayerView(item: $0, originArtist: artistName) }
    }

    private func resetFilters() { presentation.resetFilters() }
    private func reconcileSelection() {
        presentation.selection.reconcile(sources: videos.compactMap(\.youTubeItem).map { ($0.id, $0.urlString) },
            settled: model.artistPageID == artistPageID && !model.isLoading && !model.failed)
    }
}
