import SwiftUI

/// Disclosure only; the feature owns matching, playback and audio interruption.
struct MusicRelatedVideoPicker: View {
    let items: [SkydownYouTubeVideoItem]
    var alwaysDisclose = false
    var disclosureTitle: String? = nil
    var selection = ArtistVideoSelection()
    var retainedWindow: Binding<MusicRelatedVideoWindow>? = nil
    let onSelect: (SkydownYouTubeVideoItem) -> Void
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var localWindow = MusicRelatedVideoWindow()
    private var window: Binding<MusicRelatedVideoWindow> { retainedWindow ?? $localWindow }
    private var expanded: Bool { window.wrappedValue.expanded }
    private var selectedIndex: Int? { items.firstIndex { selection.matches(id: $0.id, url: $0.urlString) } }
    private var hasSelection: Bool { items.contains { selection.matches(id: $0.id, url: $0.urlString) } }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if items.count > 1 || (alwaysDisclose && !items.isEmpty) {
                Button {
                    withAnimation(SkydownMotion.preferredContentReveal(accessibilityReduceMotion: reduceMotion)) {
                        window.wrappedValue.toggle(total: items.count, selectedIndex: selectedIndex)
                    }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "play.rectangle.on.rectangle")
                        Text((disclosureTitle ?? AppLocalized.text("music.catalog.related", fallback: "Related videos")) + " (\(items.count))")
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 4)
                        if hasSelection { Image(systemName: "checkmark.circle.fill").foregroundStyle(AppColors.accent(for: scheme)).accessibilityHidden(true) }
                        Image(systemName: expanded ? "chevron.up" : "chevron.down")
                            .contentTransition(.symbolEffect(.replace))
                            .animation(SkydownMotion.microInteraction, value: expanded)
                            .accessibilityHidden(true)
                    }
                    .font(.inter(.subheadline).weight(.semibold))
                    .frame(maxWidth: .infinity, minHeight: SkydownLayout.minimumTouchTarget, alignment: .leading)
                    .contentShape(Rectangle())
                }.buttonStyle(SkydownTactileButtonStyle())
                .accessibilityValue(AppLocalized.text(expanded ? "music.related.expanded" : "music.related.collapsed",
                    fallback: expanded ? "Expanded" : "Collapsed") +
                    (hasSelection ? ", " + AppLocalized.text("video.selection.selected", fallback: "Selected") : ""))
            }
            if (items.count == 1 && !alwaysDisclose) || expanded {
                ForEach(items[window.wrappedValue.visibleRange(total: items.count)]) { item in
                    MusicVideoClipRow(title: item.title, metadata: item.subtitle,
                        artworkURL: skydownYouTubeThumbnailURL(from: item.urlString)?.absoluteString,
                        identifier: "music.catalog.variant.\(item.id)", colorScheme: scheme,
                        isSelected: selection.matches(id: item.id, url: item.urlString),
                        onSelect: { onSelect(item) })
                }
                if window.wrappedValue.pageCount(total: items.count) > 1 {
                    MusicRelatedVideoNavigation(total: items.count, selectedIndex: selectedIndex, window: window)
                }
            }
        }.foregroundStyle(AppColors.secondaryText(for: scheme))
        .onChange(of: items.map(\.id)) { previous, current in
            window.wrappedValue.reconcile(previous: previous, current: current)
        }
        .onAppear { window.wrappedValue.enter(total: items.count, selectedIndex: selectedIndex) }
    }
}
