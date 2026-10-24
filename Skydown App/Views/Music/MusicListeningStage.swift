import SwiftUI

/// Selected artist, not playback state. The caller owns navigation and links.
struct MusicListeningStage: View {
    let artist: String
    let tagline: String?
    let imageURL: String?
    let colorScheme: ColorScheme
    let onOpenArtist: (() -> Void)?
    let onOpenSpotify: (() -> Void)?
    var compact = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            artwork
            SkydownActionGroup {
                if let onOpenArtist {
                    SkydownBrandActionButton(
                        title: AppLocalized.text("music.experience.enter", fallback: "Explore artist"),
                        systemImage: "arrow.right",
                        accent: AppColors.accent(for: colorScheme), colorScheme: colorScheme,
                        action: onOpenArtist
                    )
                    .accessibilityIdentifier("music.artist.open_page.\(artist)")
                }
                if let onOpenSpotify {
                    SkydownBrandActionButton(
                        title: AppLocalized.text("music.card.spotify", fallback: "In Spotify"),
                        systemImage: "arrow.up.right",
                        accent: AppColors.accent(for: colorScheme), colorScheme: colorScheme,
                        role: .muted, action: onOpenSpotify
                    )
                    .accessibilityIdentifier("music.artist.open_spotify.\(artist)")
                }
            }
            .padding(SkydownLayout.cardPadding)
        }
        .background(AppColors.cardBackground(for: colorScheme))
        .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.elevatedPanelRadius, style: .continuous))
        .accessibilityIdentifier("music.catalog.hero")
    }

    private var artwork: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingRelaxed) {
            HStack {
                Text(AppLocalized.text("music.experience.focus", fallback: "In focus"))
                    .font(AppTypography.sectionEyebrow)
                Spacer()
                Image(systemName: "music.note")
                    .accessibilityHidden(true)
            }
            .foregroundStyle(.white.opacity(0.8))

            Spacer(minLength: typeSize.isAccessibilitySize || compact ? 32 : 128)

            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
                Text(artist)
                    .font(AppTypography.sectionTitle)
                    .contentTransition(.opacity)
                    .foregroundStyle(.white)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                if let tagline, !tagline.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text(tagline)
                        .font(AppTypography.body)
                        .foregroundStyle(.white.opacity(0.9))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

        }
        .padding(SkydownLayout.cardPadding)
        .frame(maxWidth: .infinity, minHeight: typeSize.isAccessibilitySize ? 240 : (compact ? 180 : 300), alignment: .leading)
        .background {
            GeometryReader { geometry in
                ZStack {
                    Color(red: 0.055, green: 0.065, blue: 0.08)
                    Image("SkydownMusicDetail")
                        .resizable().scaledToFill()
                        .frame(width: geometry.size.width, height: geometry.size.height)
                        .clipped()
                    if let imageURL, let url = URL(string: imageURL), url.scheme?.lowercased() == "https" {
                        AsyncImage(url: url) { phase in
                            if let image = phase.image {
                                image.resizable().scaledToFill()
                                    .frame(width: geometry.size.width, height: geometry.size.height, alignment: .top)
                            }
                        }
                        .frame(width: geometry.size.width, height: geometry.size.height)
                        .clipped()
                    }
                    // Stable contrast even with bright photographs; no autoplay or blur.
                    LinearGradient(colors: [.black.opacity(0.18), .black.opacity(0.38), .black.opacity(0.94)],
                                   startPoint: .top, endPoint: .bottom)
                    LinearGradient(colors: [AppColors.accentMystic(for: colorScheme).opacity(0.18), .clear],
                                   startPoint: .topLeading, endPoint: .bottomTrailing)
                }
            }
            .accessibilityHidden(true)
            .allowsHitTesting(false)
        }
        .clipped()
    }
}
