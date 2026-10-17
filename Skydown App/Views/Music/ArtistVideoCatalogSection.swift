import SwiftUI

struct ArtistVideoCatalogSection: View {
    let artistPageID: String
    var onOpenVideo: (() -> Void)? = nil
    @StateObject private var model = ArtistVideoCatalogViewModel()
    @State private var visibleCount = 6
    @State private var selectedVideo: SkydownYouTubeVideoItem?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(AppLocalized.text("artist.catalog.title", fallback: "Songs & Videos"))
                .font(.headline)
            if model.isLoading {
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
                ForEach(model.songs.prefix(visibleCount)) { song in
                    DisclosureGroup {
                        ForEach(song.videos) { video in
                            if let item = video.youTubeItem {
                                Button {
                                    onOpenVideo?()
                                    selectedVideo = item
                                } label: {
                                    HStack(alignment: .top, spacing: 12) {
                                        Image(systemName: "play.circle.fill").accessibilityHidden(true)
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(video.title).multilineTextAlignment(.leading)
                                            Text(video.catalogMetadata.format == "shorts" ? "Shorts" : "YouTube")
                                                .font(.caption).foregroundStyle(.secondary)
                                        }
                                        Spacer(minLength: 0)
                                    }.frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                                }.buttonStyle(.plain)
                            }
                        }
                    } label: {
                        Text(song.title).font(.subheadline.weight(.semibold))
                            .frame(minHeight: 44, alignment: .leading)
                    }
                }
                if model.songs.count > visibleCount {
                    Button(AppLocalized.text("artist.catalog.more", fallback: "Weitere Songs & Videos")) {
                        visibleCount += 6
                    }.frame(minHeight: 44)
                }
            }
        }
        .padding()
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 20))
        .task(id: artistPageID) {
            visibleCount = 6
            selectedVideo = nil
            model.load(artistPageID: artistPageID)
        }
        .onDisappear { model.cancel() }
        .sheet(item: $selectedVideo) { YouTubeEmbedPlayerView(item: $0) }
    }
}
