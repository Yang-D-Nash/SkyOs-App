import SwiftUI

/// Selects an artist, or returns focus to that artist's listening stage.
struct MusicArtistSelector: View {
    let artist: String
    let imageURL: String?
    let isSelected: Bool
    let colorScheme: ColorScheme
    let onSelect: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button(action: onSelect) {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
                MusicArtworkThumbnail(imageURL: imageURL, size: 112, fallbackSymbol: "music.mic", colorScheme: colorScheme)
                    .overlay(alignment: .bottomTrailing) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(AppColors.text(for: colorScheme))
                            .padding(6)
                            .background(AppColors.cardBackground(for: colorScheme), in: Circle())
                            .scaleEffect(reduceMotion || isSelected ? 1 : 0.72, anchor: .bottomTrailing)
                            .opacity(isSelected ? 1 : 0)
                    }
                    .accessibilityHidden(true)
                Text(artist)
                    .font(AppTypography.listTitle)
                    .foregroundStyle(AppColors.text(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(width: 132, alignment: .topLeading)
            .padding(10)
            .background(isSelected ? AppColors.accent(for: colorScheme).opacity(0.10) : .clear,
                        in: RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius))
            .overlay {
                RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius)
                    .strokeBorder(AppColors.accent(for: colorScheme).opacity(isSelected ? 0.55 : 0), lineWidth: 1.5)
            }
        }
        .buttonStyle(SkydownTactileButtonStyle())
        .animation(reduceMotion ? nil : SkydownMotion.microInteraction, value: isSelected)
        .accessibilityLabel(artist)
        .accessibilityHint(AppLocalized.text("music.experience.select_hint", fallback: "Show this artist in focus"))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier("music.artist.select.\(artist)")
    }
}
