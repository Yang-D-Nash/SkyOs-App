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
    var affiliationMark: BrandMark? = nil
    let latestReleaseText: String?
    var onOpenWorks: (() -> Void)? = nil
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var availableWidth: CGFloat = 320
    @StateObject private var imageTint = SkydownImageTintModel()

    private var hasPhotograph: Bool {
        imageURL?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownCinemaTokens.worldStageSpacing) {
            SkydownCinemaHorizon(colorScheme: colorScheme, world: .music)
            let hasMeta = !metaLine.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            if hasMeta || affiliationMark != nil {
                HStack(spacing: SkydownLayout.stackSpacingDense) {
                    if let affiliationMark {
                        ArtistAffiliationBadge(mark: affiliationMark)
                    }
                    if hasMeta {
                        // SKYDOWN Deep: camera-slate meta line.
                        Text(metaLine.uppercased()).font(AppTypography.heroEyebrow).tracking(3)
                            .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            identityLayout {
                ArtistPageAvatar(
                    imageURL: profileImageURL,
                    fallbackText: artistName,
                    size: 96,
                    colorScheme: colorScheme
                )
                .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingDense) {
                    if hasPhotograph && !typeSize.isAccessibilitySize {
                        // Name nie mitten im Wort umbrechen („JANN / O“): größte Bodoni-Stufe, die in eine Zeile passt.
                        ViewThatFits(in: .horizontal) {
                            ForEach(ArtistHeroNameSizes.steps, id: \.self) { size in
                                Text(artistName).font(AppTypography.cinemaEntryTitle(size: size)).skydownLineHeight(.display)
                                    .lineLimit(1).fixedSize(horizontal: true, vertical: false)
                            }
                            Text(artistName).font(AppTypography.cinemaEntryTitle(size: ArtistHeroNameSizes.steps.last ?? 32)).skydownLineHeight(.display)
                        }
                        .foregroundStyle(AppColors.text(for: colorScheme))
                        .accessibilityAddTraits(.isHeader)
                    } else {
                        Text(artistName)
                            .font(AppTypography.cinemaEditorialTitle).skydownLineHeight(.display)
                            .foregroundStyle(AppColors.text(for: colorScheme))
                            .accessibilityAddTraits(.isHeader)
                    }

                    if !tagline.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        Text(tagline).font(.inter(.subheadline).weight(.semibold))
                            .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    }

                    if let latestReleaseText, !latestReleaseText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        Text(latestReleaseText)
                            .font(AppTypography.bodyCaption)
                            .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            if let onOpenWorks {
                SkydownBrandActionButton(
                    title: AppLocalized.text("artist.works.explore", fallback: "Explore songs & videos"),
                    systemImage: "arrow.down", accent: AppColors.accent(for: colorScheme),
                    colorScheme: colorScheme, role: .muted, action: onOpenWorks
                )
                .accessibilityIdentifier("artist.works.explore")
            }
        }
        .multilineTextAlignment(.leading)
        .padding(.horizontal, SkydownCinemaTokens.worldStagePadding)
        // Artist photography recedes before the opaque identity/avatar reading plane.
        .padding(.top, hasPhotograph ? (typeSize.isAccessibilitySize
            ? SkydownCinemaTokens.portraitAccessibleReadingTop : SkydownCinemaTokens.portraitReadingTop)
            : SkydownCinemaTokens.worldStagePadding)
        .padding(.bottom, SkydownCinemaTokens.worldStagePadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { availableWidth = $0 }
        .background(alignment: .top) {
            if hasPhotograph {
                ZStack(alignment: .top) {
                    // Like Apple Music: the photograph's own tone colours the page beneath it.
                    SkydownImageTintWash(tint: imageTint.color, colorScheme: colorScheme)
                        .frame(height: photoHeight * 1.5)
                    SkydownWorldPhoto(colorScheme: colorScheme, world: .music,
                        imageURL: imageURL, imageName: nil, artDirection: .portrait)
                        .frame(height: photoHeight)
                        .skydownCinematicArrival()
                        .id(artistName)
                }
                .containerRelativeFrame(.horizontal)
            }
        }
        .task(id: imageURL) { await imageTint.load(imageURL) }
    }

    private var photoHeight: CGFloat {
        typeSize.isAccessibilitySize
            ? SkydownCinemaTokens.portraitPhotoAccessibleHeight : SkydownCinemaTokens.portraitPhotoHeight
    }

    private var identityLayout: AnyLayout {
        if typeSize >= .xxLarge || availableWidth < 360 {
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
            .font(.inter(fixedSize: size * 0.34, weight: .semibold))
            .foregroundStyle(AppColors.accent(for: colorScheme))
    }
}

/// Bodoni-Stufen für den Künstlernamen im Foto-Hero (Android: `ArtistHeroNameSizes`).
enum ArtistHeroNameSizes {
    static let steps: [CGFloat] = [SkydownCinemaTokens.heroTitleSize, 46, 38, 32]
}


/// Kleines Original-Logo der Crew (ZweiZwei oder Skydown) neben der Meta-Zeile. Android: `ArtistAffiliationBadge` in `ArtistPageScreen.kt`.
struct ArtistAffiliationBadge: View {
    let mark: BrandMark
    private let size: CGFloat = 40

    var body: some View {
        Group {
            switch mark {
            case .zweizwei:
                // Logo liegt auf Schwarz: kreisrund zuschneiden, damit nur das Siegel bleibt.
                Image(mark.imageName).resizable().renderingMode(.original).scaledToFill()
                    .frame(width: size, height: size).clipShape(Circle())
            default:
                // Skydown-Skyline ist dunkelblau und transparent: heller Kreis, damit es auch im Dunkelmodus lesbar ist.
                Image(mark.imageName).resizable().renderingMode(.original).scaledToFit()
                    .padding(5).frame(width: size, height: size)
                    .background(Circle().fill(Color.white))
            }
        }
        .accessibilityElement()
        .accessibilityLabel(mark == .skydown ? "Skydown" : "ZweiZwei")
    }
}
