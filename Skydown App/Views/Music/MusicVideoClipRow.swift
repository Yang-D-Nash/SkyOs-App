import SwiftUI

/// Paired with Android MusicVideoClipTokens; native text scaling remains enabled.
enum MusicVideoClipTokens {
    static let titleSize: CGFloat = 17
    static let metadataSize: CGFloat = 13.4
    static let artworkSize: CGFloat = 56
    static let playIconSize: CGFloat = 24
}

/// A single in-app playback action. The feature supplies validated artwork and public copy.
struct MusicVideoClipRow: View {
    let title: String
    let metadata: String?
    let artworkURL: String?
    let identifier: String
    let colorScheme: ColorScheme
    let onSelect: () -> Void
    @ScaledMetric(relativeTo: .body) private var titleSize = MusicVideoClipTokens.titleSize
    @ScaledMetric(relativeTo: .caption) private var metadataSize = MusicVideoClipTokens.metadataSize

    private var visibleMetadata: String? {
        guard let value = metadata?.trimmingCharacters(in: .whitespacesAndNewlines),
              !value.isEmpty, value.caseInsensitiveCompare(title.trimmingCharacters(in: .whitespacesAndNewlines)) != .orderedSame else { return nil }
        return value
    }

    var body: some View {
        Button(action: onSelect) {
            HStack(alignment: .center, spacing: SkydownLayout.stackSpacingCompact) {
                MusicArtworkThumbnail(imageURL: artworkURL, size: MusicVideoClipTokens.artworkSize,
                    fallbackSymbol: "play.rectangle", colorScheme: colorScheme)
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
                    Text(title).font(.system(size: titleSize, weight: .semibold))
                        .foregroundStyle(AppColors.text(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                    if let visibleMetadata {
                        Text(visibleMetadata).font(.system(size: metadataSize, weight: .medium))
                            .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                            .lineLimit(2)
                    }
                }.frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "play.circle.fill")
                    .font(.system(size: MusicVideoClipTokens.playIconSize))
                    .foregroundStyle(AppColors.accent(for: colorScheme))
                    .accessibilityHidden(true)
            }
            .frame(maxWidth: .infinity, minHeight: MusicVideoClipTokens.artworkSize, alignment: .leading)
            .padding(.vertical, SkydownLayout.stackSpacingNano)
            .contentShape(Rectangle())
        }
        .buttonStyle(SkydownTactileButtonStyle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(visibleMetadata ?? "")
        .accessibilityHint(AppLocalized.text("music.catalog.open_player", fallback: "YouTube-Player öffnen"))
        .accessibilityIdentifier(identifier)
    }
}
