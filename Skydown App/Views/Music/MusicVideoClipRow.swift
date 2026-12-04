import SwiftUI

/// Paired with Android MusicVideoClipTokens; native text scaling remains enabled.
enum MusicVideoClipTokens {
    static let titleSize: CGFloat = 17
    static let metadataSize: CGFloat = 13.4
    static let artworkWidth: CGFloat = 96
    static let artworkHeight: CGFloat = 54
    static let compactBreakpoint: CGFloat = 300
    static let playIconSize: CGFloat = 24
}

/// A single in-app playback action. The feature supplies validated artwork and public copy.
struct MusicVideoClipRow: View {
    let title: String
    let metadata: String?
    let artworkURL: String?
    let identifier: String
    let colorScheme: ColorScheme
    var isSelected = false
    let onSelect: () -> Void
    @ScaledMetric(relativeTo: .body) private var titleSize = MusicVideoClipTokens.titleSize
    @ScaledMetric(relativeTo: .caption) private var metadataSize = MusicVideoClipTokens.metadataSize
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var availableWidth: CGFloat = 320
    private var layout: AnyLayout {
        typeSize >= .xxLarge || availableWidth < MusicVideoClipTokens.compactBreakpoint
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact))
            : AnyLayout(HStackLayout(alignment: .center, spacing: SkydownLayout.stackSpacingCompact))
    }

    private var visibleMetadata: String? {
        guard let value = metadata?.trimmingCharacters(in: .whitespacesAndNewlines),
              !value.isEmpty, value.caseInsensitiveCompare(title.trimmingCharacters(in: .whitespacesAndNewlines)) != .orderedSame else { return nil }
        return value
    }

    var body: some View {
        Button(action: onSelect) {
            layout {
                MusicArtworkThumbnail(imageURL: artworkURL, size: MusicVideoClipTokens.artworkHeight,
                    fallbackSymbol: "play.rectangle", colorScheme: colorScheme,
                    aspectRatio: MusicVideoClipTokens.artworkWidth / MusicVideoClipTokens.artworkHeight)
                HStack(spacing: SkydownLayout.stackSpacingCompact) {
                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
                        Text(title).font(.inter(size: titleSize, weight: .semibold, relativeTo: .body))
                            .foregroundStyle(AppColors.text(for: colorScheme))
                            .fixedSize(horizontal: false, vertical: true)
                        if let visibleMetadata {
                            Text(visibleMetadata).font(.inter(size: metadataSize, weight: .medium, relativeTo: .body))
                                .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        if isSelected {
                            Label(AppLocalized.text("video.selection.selected", fallback: "Selected"), systemImage: "checkmark")
                                .font(AppTypography.bodyCaption)
                                .foregroundStyle(AppColors.accent(for: colorScheme))
                        }
                    }.frame(maxWidth: .infinity, alignment: .leading)
                    Image(systemName: "play.circle.fill")
                        .font(.system(size: MusicVideoClipTokens.playIconSize))
                        .foregroundStyle(AppColors.accent(for: colorScheme))
                        .accessibilityHidden(true)
                }
            }
            .frame(maxWidth: .infinity, minHeight: MusicVideoClipTokens.artworkHeight, alignment: .leading)
            .padding(.vertical, SkydownLayout.stackSpacingNano)
            .contentShape(Rectangle())
        }
        .buttonStyle(SkydownTactileButtonStyle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(visibleMetadata ?? "")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityHint(AppLocalized.text("music.catalog.open_player", fallback: "YouTube-Player öffnen"))
        .accessibilityIdentifier(identifier)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { availableWidth = $0 }
    }
}
