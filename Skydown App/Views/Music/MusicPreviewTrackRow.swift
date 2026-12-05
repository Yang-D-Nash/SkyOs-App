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
    var relatedVideoSelection = ArtistVideoSelection()
    var relatedVideoWindow: Binding<MusicRelatedVideoWindow>? = nil
    var onSelectRelatedVideo: ((SkydownYouTubeVideoItem) -> Void)? = nil
    var isPaused = false
    var animatesLayout = true
    var reservesStatusSpace = false
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var status: String? {
        if !hasPreview {
            let unavailable = AppLocalized.text("music.preview.unavailable", fallback: "No audio preview available")
            return onOpenOriginal == nil ? unavailable : unavailable + " · " + actionTitle
        }
        if needsRetry { return AppLocalized.text("music.player.failed", fallback: "Preview unavailable · Try again") }
        if isPaused { return AppLocalized.text("music.player.paused", fallback: "Hörprobe pausiert") }
        if isRequested {
            let playback = AppLocalized.text(isPlaying ? "music.player.playing" : "music.player.waiting", fallback: "Preview")
            return isPlaying ? playback : playback + " · " + actionTitle
        }
        return nil
    }

    private var actionTitle: String {
        if !hasPreview {
            return onOpenOriginal != nil
                ? AppLocalized.text("music.scene.original", fallback: "Original öffnen")
                : AppLocalized.text("music.preview.unavailable", fallback: "No audio preview available")
        }
        return AppLocalized.text(needsRetry ? "music.player.retry" : (isPaused ? "music.player.resume" : (isRequested ? "music.player.pause" : "music.player.play")), fallback: "Play preview")
    }

    private var activity: MusicPreviewActivityPresentation {
        .resolve(requested: isRequested, playing: isPlaying, paused: isPaused, failed: needsRetry)
    }
    private var actionSymbol: String { activity.actionSymbol(hasPreview: hasPreview, hasOriginal: onOpenOriginal != nil) }
    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
            Button(action: { if hasPreview { onActivate() } else { onOpenOriginal?() } }) {
                HStack(alignment: .center, spacing: SkydownLayout.stackSpacingCompact) {
                MusicArtworkThumbnail(imageURL: imageURL, size: SkydownLayout.minimumTouchTarget,
                                      fallbackSymbol: "music.note", colorScheme: colorScheme)
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingHairline) {
                    Text(title).font(AppTypography.listTitle).foregroundStyle(AppColors.text(for: colorScheme))
                        .lineLimit(typeSize.isAccessibilitySize ? nil : 2)
                    Text(collection).font(AppTypography.listMeta).foregroundStyle(AppColors.secondaryText(for: colorScheme))
                        .lineLimit(typeSize.isAccessibilitySize ? nil : 1)
                    if let status {
                        Group {
                            if reservesStatusSpace && !typeSize.isAccessibilitySize {
                                Text(status).lineLimit(2, reservesSpace: true)
                            } else { Text(status) }
                        }
                            .font(AppTypography.bodyCaption)
                            .foregroundStyle(needsRetry ? AppColors.error(for: colorScheme) : AppColors.secondaryText(for: colorScheme))
                            .contentTransition(.opacity)
                            .animation(SkydownMotion.preferredStatusTransition(accessibilityReduceMotion: reduceMotion), value: status)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                if hasPreview {
                    MusicPreviewActivityIndicator(activity: activity, colorScheme: colorScheme)
                }
                Image(systemName: actionSymbol)
                .font(.system(size: 18, weight: .semibold))
                .contentTransition(.opacity)
                .animation(SkydownMotion.preferredStatusTransition(accessibilityReduceMotion: reduceMotion), value: actionSymbol)
                .frame(width: SkydownActionTokens.minimumTarget, height: SkydownActionTokens.minimumTarget)
                .foregroundStyle(AppColors.accent(for: colorScheme))
                .accessibilityHidden(true)
                }
                .padding(.vertical, 8)
                .frame(minHeight: SkydownActionTokens.minimumTarget)
                .contentShape(Rectangle())
            }
            .buttonStyle(SkydownTactileButtonStyle())
            .disabled(!hasPreview && onOpenOriginal == nil)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel([title, collection, status].compactMap { $0 }.joined(separator: ", "))
            .accessibilityHint(actionTitle)
            if relatedVideoCount > 0, let onOpenRelatedVideo {
                if !relatedVideoItems.isEmpty, let onSelectRelatedVideo {
                    MusicRelatedVideoPicker(items: relatedVideoItems, selection: relatedVideoSelection,
                        retainedWindow: relatedVideoWindow, onSelect: onSelectRelatedVideo)
                } else {
                    Button(action: onOpenRelatedVideo) { relatedVideoLabel }
                    .buttonStyle(SkydownTactileButtonStyle())
                    .accessibilityHint(AppLocalized.text("music.music_preview_track_row.opens_the_linked_music", fallback: "Öffnet das verknüpfte Musikvideo in der App"))
                }
            }
        }
        .animation(reduceMotion || !animatesLayout ? nil : SkydownMotion.statusTransition, value: status)
    }

    private var relatedVideoLabel: some View {
        Label(relatedVideoCount == 1 ? "Zugehöriges Video" : "\(relatedVideoCount) zugehörige Videos",
              systemImage: "play.rectangle.fill")
            .font(.inter(.caption).weight(.semibold))
            .foregroundStyle(AppColors.accent(for: colorScheme))
            .frame(minHeight: SkydownActionTokens.minimumTarget, alignment: .leading)
    }
}
