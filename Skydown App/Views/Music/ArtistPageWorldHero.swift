import SwiftUI

/// A decorative music-world photograph and a separate, fully readable artist identity.
/// Owner copy can expand without stretching the image or changing its fade boundary.
struct ArtistPageWorldHero: View {
    let colorScheme: ColorScheme
    let imageURL: String?
    let profileImageURL: String?
    let artistName: String
    let tagline: String
    let metaLine: String
    let latestReleaseText: String?
    @Environment(\.dynamicTypeSize) private var typeSize

    private var hasPhotograph: Bool {
        imageURL?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownCinemaTokens.worldStageSpacing) {
            Text(metaLine)
                .font(.caption.weight(.semibold))
                .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)

            identityLayout {
                ArtistPageAvatar(
                    imageURL: profileImageURL,
                    fallbackText: artistName,
                    size: 96,
                    colorScheme: colorScheme
                )
                .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingDense) {
                    Text(artistName)
                        .font(AppTypography.cinemaEditorialTitle)
                        .foregroundStyle(AppColors.text(for: colorScheme))
                        .accessibilityAddTraits(.isHeader)

                    Text(tagline)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppColors.secondaryText(for: colorScheme))

                    if let latestReleaseText {
                        Text(latestReleaseText)
                            .font(.caption.weight(.bold))
                            .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .multilineTextAlignment(.leading)
        .padding(.horizontal, SkydownCinemaTokens.worldStagePadding)
        // Artist photography recedes before the opaque identity/avatar reading plane.
        .padding(.top, hasPhotograph ? (typeSize.isAccessibilitySize ? 96 : 160)
            : SkydownCinemaTokens.worldStagePadding)
        .padding(.bottom, SkydownCinemaTokens.worldStagePadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(alignment: .top) {
            if hasPhotograph {
                SkydownWorldPhoto(colorScheme: colorScheme, world: .music,
                    imageURL: imageURL, imageName: nil, artDirection: .artist)
                    .frame(height: typeSize.isAccessibilitySize
                        ? SkydownCinemaTokens.worldPhotoAccessibleHeight : SkydownCinemaTokens.worldPhotoHeight)
            }
        }
    }

    private var identityLayout: AnyLayout {
        if typeSize.isAccessibilitySize {
            AnyLayout(VStackLayout(alignment: .leading, spacing: SkydownLayout.stackSpacingComfortable))
        } else {
            AnyLayout(HStackLayout(alignment: .bottom, spacing: SkydownLayout.stackSpacingComfortable))
        }
    }
}

/// Identity imagery is intentionally not part of the decorative photograph's mask.
private struct ArtistPageAvatar: View {
    let imageURL: String?
    let fallbackText: String
    let size: CGFloat
    let colorScheme: ColorScheme

    var body: some View {
        ZStack {
            Circle()
                .fill(AppColors.cardBackground(for: colorScheme))
                .frame(width: size, height: size)
            Circle()
                .fill(AppColors.accent(for: colorScheme).opacity(0.16))
                .frame(width: size, height: size)

            if let imageURL, let url = URL(string: imageURL) {
                AsyncImage(url: url) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    fallbackLabel
                }
                .frame(width: size, height: size)
                .clipShape(Circle())
            } else {
                fallbackLabel
            }
        }
    }

    private var fallbackLabel: some View {
        Text(String(fallbackText.prefix(1)).uppercased())
            .font(.system(size: size * 0.34, weight: .black, design: .rounded))
            .foregroundStyle(AppColors.accent(for: colorScheme))
    }
}
