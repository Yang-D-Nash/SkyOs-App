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
    @Environment(\.dynamicTypeSize) private var typeSize

    private var status: String? {
        if !hasPreview { return AppLocalized.text("music.preview.unavailable", fallback: "No audio preview available") }
        if needsRetry { return AppLocalized.text("music.player.failed", fallback: "Preview unavailable · Try again") }
        if isRequested {
            return AppLocalized.text(isPlaying ? "music.player.playing" : "music.player.waiting", fallback: "Preview")
        }
        return nil
    }

    private var actionTitle: String {
        AppLocalized.text(needsRetry ? "music.player.retry" : (isRequested ? "music.player.stop" : "music.player.play"), fallback: "Play preview")
    }

    var body: some View {
        Button(action: onActivate) {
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
                        Image(systemName: !hasPreview ? "music.note" : (needsRetry ? "arrow.clockwise" : (isRequested ? "stop.fill" : "play.fill")))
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
        .disabled(!hasPreview)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([title, collection, status].compactMap { $0 }.joined(separator: ", "))
        .accessibilityHint(hasPreview ? actionTitle : AppLocalized.text("music.preview.unavailable", fallback: "No audio preview available"))
    }
}
