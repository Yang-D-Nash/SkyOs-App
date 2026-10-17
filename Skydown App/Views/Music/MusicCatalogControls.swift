import SwiftUI

struct MusicCatalogControls: View {
    @Binding var search: String
    @Binding var format: ArtistVideoCatalog.Format
    let resultCount: Int
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SkydownTextInput(title: AppLocalized.text("music.catalog.search", fallback: "Songs durchsuchen"),
                text: $search, colorScheme: colorScheme,
                placeholder: AppLocalized.text("music.catalog.search_hint", fallback: "Song oder Videotitel"),
                capitalization: .never)
            Picker(AppLocalized.text("video.catalog.format", fallback: "Format"), selection: $format) {
                Text(AppLocalized.text("video.catalog.all", fallback: "Alle")).tag(ArtistVideoCatalog.Format.all)
                Text(AppLocalized.text("video.catalog.videos", fallback: "Videos")).tag(ArtistVideoCatalog.Format.videos)
                Text("Shorts").tag(ArtistVideoCatalog.Format.shorts)
            }.pickerStyle(.menu).frame(minHeight: 44)
                .accessibilityIdentifier("music.catalog.format")
            Text(AppLocalized.text("video.catalog.results", fallback: "Treffer") + ": \(resultCount)")
                .font(.caption).foregroundStyle(AppColors.secondaryText(for: colorScheme))
        }
    }
}
