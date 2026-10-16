import SwiftUI

struct VideoCatalogEditor: View {
    @Binding var metadata: VideoCatalogMetadata
    let colorScheme: ColorScheme

    private var artistText: Binding<String> {
        Binding(get: { metadata.artists.joined(separator: ", ") },
                set: { metadata.artists = $0.components(separatedBy: ",") })
    }

    var body: some View {
        DisclosureGroup(AppLocalized.text("video.catalog.organize", fallback: "Katalog-Zuordnung")) {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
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
