import SwiftUI

/// Playback presentation only. The feature owns the audio manager and request state.
struct MusicPreviewTrackRow: View {
    let title: String
    let collection: String
    let imageURL: String?
    let hasPreview: Bool
    let isRequested: Bool
    let isPlaying: Bool
    let needsRetry: Bool
    let colorScheme: ColorScheme
    let onActivate: () -> Void
    var onOpenOriginal: (() -> Void)? = nil
    var relatedVideoCount = 0
    var onOpenRelatedVideo: (() -> Void)? = nil
    var relatedVideoItems: [SkydownYouTubeVideoItem] = []
    var onSelectRelatedVideo: ((SkydownYouTubeVideoItem) -> Void)? = nil
    @Environment(\.dynamicTypeSize) private var typeSize

    private var status: String? {
        if !hasPreview {
            let unavailable = AppLocalized.text("music.preview.unavailable", fallback: "No audio preview available")
            return onOpenOriginal == nil ? unavailable : unavailable + " · " + actionTitle
        }
        if needsRetry { return AppLocalized.text("music.player.failed", fallback: "Preview unavailable · Try again") }
        if isRequested {
            return AppLocalized.text(isPlaying ? "music.player.playing" : "music.player.waiting", fallback: "Preview")
        }
        return nil
    }

    private var actionTitle: String {
        if !hasPreview {
            return onOpenOriginal != nil
                ? AppLocalized.text("music.player.open_spotify", fallback: "Spotify öffnen")
                : AppLocalized.text("music.preview.unavailable", fallback: "No audio preview available")
        }
        return AppLocalized.text(needsRetry ? "music.player.retry" : (isRequested ? "music.player.stop" : "music.player.play"), fallback: "Play preview")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
            Button(action: { if hasPreview { onActivate() } else { onOpenOriginal?() } }) {
                HStack(alignment: .center, spacing: SkydownLayout.stackSpacingCompact) {
                MusicArtworkThumbnail(imageURL: imageURL, size: SkydownLayout.minimumTouchTarget,
                                      fallbackSymbol: "music.note", colorScheme: colorScheme)
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingHairline) {
                    Text(title)
                        .font(AppTypography.listTitle)
                        .foregroundStyle(AppColors.text(for: colorScheme))
                        .lineLimit(typeSize.isAccessibilitySize ? nil : 2)
                    Text(collection)
                        .font(AppTypography.listMeta)
                        .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                        .lineLimit(typeSize.isAccessibilitySize ? nil : 1)
                    if let status {
                        Text(status)
                            .font(AppTypography.bodyCaption)
                            .foregroundStyle(needsRetry ? AppColors.error(for: colorScheme) : AppColors.secondaryText(for: colorScheme))
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                Group {
                    if isRequested && !isPlaying && !needsRetry {
                        ProgressView()
                    } else {
                        Image(systemName: !hasPreview ? (onOpenOriginal == nil ? "music.note" : "arrow.up.right.square") : (needsRetry ? "arrow.clockwise" : (isRequested ? "stop.fill" : "play.fill")))
                            .font(.subheadline.weight(.semibold))
                    }
                }
                .foregroundStyle(AppColors.accent(for: colorScheme))
                .accessibilityHidden(true)
                }
                .padding(.vertical, 8)
                .frame(minHeight: SkydownLayout.minimumTouchTarget)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(!hasPreview && onOpenOriginal == nil)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel([title, collection, status].compactMap { $0 }.joined(separator: ", "))
            .accessibilityHint(actionTitle)

            if relatedVideoCount > 0, let onOpenRelatedVideo {
                if relatedVideoItems.count > 1, let onSelectRelatedVideo {
                    Menu {
                        ForEach(relatedVideoItems) { item in
                            Button(item.title) { onSelectRelatedVideo(item) }
                        }
                    } label: {
                        relatedVideoLabel
                    }
                    .accessibilityHint("Zugehörige Videos auswählen")
                } else {
                    Button(action: onOpenRelatedVideo) {
                        relatedVideoLabel
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint("Öffnet das verknüpfte Musikvideo in der App")
                }
            }
        }
    }

    private var relatedVideoLabel: some View {
        Label(relatedVideoCount == 1 ? "Zugehöriges Video" : "\(relatedVideoCount) zugehörige Videos",
              systemImage: "play.rectangle.fill")
            .font(.caption.weight(.semibold))
            .foregroundStyle(AppColors.youtube(for: colorScheme))
            .frame(minHeight: SkydownLayout.minimumTouchTarget, alignment: .leading)
    }
}
