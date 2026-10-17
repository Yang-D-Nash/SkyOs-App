import SwiftUI

struct ArtistVideoCatalogSection: View {
    let artistPageID: String
    var onOpenVideo: (() -> Void)? = nil
    var isActive = true
    @StateObject private var model = ArtistVideoCatalogViewModel()
    @State private var visibleCount = 6
    @State private var selectedVideo: SkydownYouTubeVideoItem?
    @State private var search = ""
    @State private var format = ArtistVideoCatalog.Format.all

    private var results: [ArtistVideoCatalog.Song] {
        ArtistVideoCatalog.filteredSongs(model.songs, search: search, format: format)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(AppLocalized.text("artist.catalog.title", fallback: "Songs & Videos"))
                .font(.headline)
            if model.isLoading || model.artistPageID != artistPageID {
                ProgressView()
            } else if model.failed {
                Text(AppLocalized.text("artist.catalog.error", fallback: "Katalog konnte nicht geladen werden."))
                Button(AppLocalized.text("artist.catalog.retry", fallback: "Erneut laden")) {
                    model.load(artistPageID: artistPageID)
                }.frame(minHeight: 44)
            } else if model.songs.isEmpty {
                Text(AppLocalized.text("artist.catalog.empty", fallback: "Noch keine verknüpften Videos."))
                    .font(.subheadline).foregroundStyle(.secondary)
            } else {
                MusicCatalogControls(search: $search, format: $format, resultCount: results.count)
                if results.isEmpty {
                    Text(AppLocalized.text("video.catalog.empty", fallback: "Keine passenden Videos"))
                    Button(AppLocalized.text("video.catalog.reset", fallback: "Filter zurücksetzen")) {
                        search = ""
                        format = .all
                    }.frame(minHeight: 44)
                }
                ForEach(results.prefix(visibleCount)) { song in
                    MusicCatalogSongRow(song: song) { item in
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
        .task(id: "\(artistPageID):\(isActive)") {
            if isActive { model.load(artistPageID: artistPageID) }
            else { model.cancel() }
        }
        .onChange(of: artistPageID) { _, _ in
            visibleCount = 6
            selectedVideo = nil
            search = ""
            format = .all
        }
        .onChange(of: search) { _, _ in visibleCount = 6 }
        .onChange(of: format) { _, _ in visibleCount = 6 }
        .onDisappear { model.cancel() }
        .sheet(item: $selectedVideo) { YouTubeEmbedPlayerView(item: $0) }
    }
}
