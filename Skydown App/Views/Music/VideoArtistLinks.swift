import SwiftUI

/// Real public credits remain readable even when no unambiguous artist destination exists.
struct VideoArtistLinks: View {
    let links: [ArtistMediaLink]
    let colorScheme: ColorScheme
    let onOpen: (ArtistMediaLink) -> Void

    var body: some View {
        if !links.isEmpty {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
                Text(AppLocalized.text("artist.media.links.title", fallback: "Artists"))
                    .font(AppTypography.bodyCaption).foregroundStyle(AppColors.secondaryText(for: colorScheme))
                ForEach(links, id: \.credit) { link in
                    if link.pageID != nil {
                        Button { onOpen(link) } label: {
                            HStack(spacing: SkydownLayout.stackSpacingCompact) {
                                Text(link.title).fixedSize(horizontal: false, vertical: true)
                                Spacer(minLength: SkydownLayout.stackSpacingCompact)
                                Image(systemName: "chevron.forward").accessibilityHidden(true)
                            }
                            .font(AppTypography.buttonLabel)
                            .foregroundStyle(AppColors.text(for: colorScheme))
                            .frame(maxWidth: .infinity, minHeight: SkydownLayout.minimumTouchTarget, alignment: .leading)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(SkydownTactileButtonStyle())
                        .accessibilityHint(AppLocalized.text("artist.media.open_hint", fallback: "Open this artist page"))
                    } else {
                        Text(link.title).font(AppTypography.bodyCaption)
                            .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
    }
}
