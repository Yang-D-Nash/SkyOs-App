import SwiftUI

/// One public work, separate open/share controls; no private notes in the share payload.
struct PortfolioWorkRow: View {
    let work: SkydownYouTubeVideoItem
    let colorScheme: ColorScheme
    let onOpen: (String) -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(spacing: 8) {
            Button { onOpen(work.urlString) } label: {
                HStack(spacing: 12) {
                    if !typeSize.isAccessibilitySize {
                        MusicArtworkThumbnail(imageURL: skydownYouTubeThumbnailURL(from: work.urlString)?.absoluteString,
                            size: 56, fallbackSymbol: "play.rectangle", colorScheme: colorScheme)
                            .accessibilityHidden(true)
                    }
                    Text(work.title).font(AppTypography.buttonLabel)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Image(systemName: "play.circle.fill").accessibilityHidden(true)
                }
                .frame(minHeight: 56).contentShape(Rectangle())
            }.buttonStyle(SkydownTactileButtonStyle())
            .accessibilityLabel(work.title)
            .accessibilityHint(AppLocalized.text("music.catalog.open_player", fallback: "Open video"))

            if let url = skydownYouTubeWatchURL(from: work.urlString) {
                ShareLink(item: url, message: Text(work.title)) {
                    Image(systemName: "square.and.arrow.up")
                        .frame(minWidth: SkydownLayout.minimumTouchTarget, minHeight: SkydownLayout.minimumTouchTarget)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(AppLocalized.text("share.title", fallback: "Share") + ": " + work.title)
            }
        }
        .foregroundStyle(AppColors.text(for: colorScheme))
        .padding(12)
        .skydownPanelSurface(colorScheme: colorScheme, appearance: .quiet)
    }
}
