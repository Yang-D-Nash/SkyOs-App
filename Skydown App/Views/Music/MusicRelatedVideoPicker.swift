import SwiftUI

/// Disclosure only; the feature owns matching, playback and audio interruption.
struct MusicRelatedVideoPicker: View {
    let items: [SkydownYouTubeVideoItem]
    var alwaysDisclose = false
    var disclosureTitle: String? = nil
    let onSelect: (SkydownYouTubeVideoItem) -> Void
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var expanded = false
    @State private var limit = 3

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if items.count > 1 || (alwaysDisclose && !items.isEmpty) {
                Button {
                    withAnimation(SkydownMotion.preferredContentReveal(accessibilityReduceMotion: reduceMotion)) {
                        expanded.toggle()
                        if !expanded { limit = 3 }
                    }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "play.rectangle.on.rectangle")
                        Text((disclosureTitle ?? AppLocalized.text("music.catalog.related", fallback: "Related videos")) + " (\(items.count))")
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 4)
                        Image(systemName: expanded ? "chevron.up" : "chevron.down").accessibilityHidden(true)
                    }
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity, minHeight: SkydownLayout.minimumTouchTarget, alignment: .leading)
                    .contentShape(Rectangle())
                }.buttonStyle(SkydownTactileButtonStyle())
                .accessibilityValue(AppLocalized.text(expanded ? "music.related.expanded" : "music.related.collapsed",
                    fallback: expanded ? "Expanded" : "Collapsed"))
            }
            if (items.count == 1 && !alwaysDisclose) || expanded {
                ForEach(items.prefix(limit)) { item in
                    MusicVideoClipRow(title: item.title, metadata: item.subtitle,
                        artworkURL: skydownYouTubeThumbnailURL(from: item.urlString)?.absoluteString,
                        identifier: "music.catalog.variant.\(item.id)", colorScheme: scheme,
                        onSelect: { onSelect(item) })
                }
                if items.count > limit {
                    Button(AppLocalized.text("music.related.more", fallback: "Show more videos")) {
                        limit = min(limit + 3, items.count)
                    }.frame(minHeight: SkydownLayout.minimumTouchTarget)
                }
            }
        }.foregroundStyle(AppColors.secondaryText(for: scheme))
        .onChange(of: items.map(\.id)) { previous, current in
            if Set(previous).isDisjoint(with: current) {
                expanded = false
                limit = 3
            } else {
                limit = max(3, min(limit, current.count))
            }
        }
    }
}
