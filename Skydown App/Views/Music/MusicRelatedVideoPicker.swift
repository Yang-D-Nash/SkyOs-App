import SwiftUI

/// Disclosure only; the feature owns matching, playback and audio interruption.
struct MusicRelatedVideoPicker: View {
    let items: [SkydownYouTubeVideoItem]
    let onSelect: (SkydownYouTubeVideoItem) -> Void
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var expanded = false
    @State private var limit = 3

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if items.count > 1 {
                Button {
                    withAnimation(SkydownMotion.preferredContentReveal(accessibilityReduceMotion: reduceMotion)) {
                        expanded.toggle()
                        if !expanded { limit = 3 }
                    }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "play.rectangle.on.rectangle")
                        Text(AppLocalized.text("music.catalog.related", fallback: "Related videos") + " (\(items.count))")
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 4)
                        Image(systemName: expanded ? "chevron.up" : "chevron.down").accessibilityHidden(true)
                    }
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity, minHeight: SkydownLayout.minimumTouchTarget, alignment: .leading)
                    .contentShape(Rectangle())
                }.buttonStyle(.plain)
                .accessibilityValue(AppLocalized.text(expanded ? "music.related.expanded" : "music.related.collapsed",
                    fallback: expanded ? "Expanded" : "Collapsed"))
            }
            if items.count == 1 || expanded {
                ForEach(items.prefix(limit)) { item in
                    Button { onSelect(item) } label: {
                        HStack(spacing: 12) {
                            MusicArtworkThumbnail(imageURL: skydownYouTubeThumbnailURL(from: item.urlString)?.absoluteString,
                                size: 56, fallbackSymbol: "play.rectangle", colorScheme: scheme).accessibilityHidden(true)
                            Text(item.title).font(AppTypography.bodyCaption).foregroundStyle(AppColors.text(for: scheme))
                                .fixedSize(horizontal: false, vertical: true).frame(maxWidth: .infinity, alignment: .leading)
                            Image(systemName: "play.circle.fill").accessibilityHidden(true)
                        }.frame(minHeight: 56).padding(.vertical, 4).contentShape(Rectangle())
                    }.buttonStyle(SkydownTactileButtonStyle())
                    .accessibilityLabel(item.title)
                    .accessibilityHint(AppLocalized.text("music.catalog.open_player", fallback: "Open YouTube player"))
                }
                if items.count > limit {
                    Button(AppLocalized.text("music.related.more", fallback: "Show more videos")) {
                        limit = min(limit + 3, items.count)
                    }.frame(minHeight: SkydownLayout.minimumTouchTarget)
                }
            }
        }.foregroundStyle(AppColors.youtube(for: scheme))
        .onChange(of: items.map(\.id)) { _, _ in expanded = false; limit = 3 }
    }
}
