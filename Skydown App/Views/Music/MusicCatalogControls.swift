import SwiftUI

struct MusicCatalogControls: View {
    @Binding var search: String
    @Binding var format: ArtistVideoCatalog.Format
    let availableFormats: Set<ArtistVideoCatalog.Format>
    var showsSearch = true
    var showsReset = true
    var hasCategoryFilter = false
    let onResetFilters: () -> Void
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var formats: [ArtistVideoCatalog.Format] {
        ArtistVideoCatalog.Format.allCases.filter { $0 != .all && (availableFormats.contains($0) || $0 == format) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if showsSearch {
                SkydownTextInput(title: AppLocalized.text("music.catalog.search", fallback: "Songs durchsuchen"),
                    text: $search, colorScheme: colorScheme,
                    placeholder: AppLocalized.text("music.catalog.search_hint", fallback: "Song oder Videotitel"),
                    capitalization: .never)
            }
            if availableFormats.count > 1 || format != .all {
                Picker(AppLocalized.text("video.catalog.format", fallback: "Format"), selection: $format.animation(reduceMotion ? nil : SkydownMotion.microInteraction)) {
                    Text(AppLocalized.text("video.catalog.all", fallback: "Alle")).tag(ArtistVideoCatalog.Format.all)
                    ForEach(formats, id: \.rawValue) { value in
                        Text(label(value)).tag(value)
                    }
                }.pickerStyle(.menu).frame(minHeight: 44)
                    .accessibilityIdentifier("music.catalog.format")
            }
            if showsReset && (!search.isEmpty || format != .all || hasCategoryFilter) {
                Button(AppLocalized.text("video.catalog.reset", fallback: "Filter zurücksetzen"), action: onResetFilters)
                    .frame(minHeight: 44).buttonStyle(SkydownTactileButtonStyle())
            }
        }
    }

    private func label(_ value: ArtistVideoCatalog.Format) -> String {
        switch value {
        case .all: return AppLocalized.text("video.catalog.all", fallback: "Alle")
        case .videos: return AppLocalized.text("video.catalog.videos", fallback: "Videos")
        case .shorts: return "Shorts"
        case .streams: return AppLocalized.text("artist.catalog.live", fallback: "Streams")
        }
    }
}
