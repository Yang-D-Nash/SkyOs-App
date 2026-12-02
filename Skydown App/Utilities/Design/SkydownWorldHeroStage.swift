import SwiftUI

/// Photo-led content belongs to its screen's light world, not another opaque panel.
struct SkydownWorldHeroStage<Footer: View>: View {
    let colorScheme: ColorScheme
    let world: SkydownAtmosphereWorld
    var artDirection: SkydownPhotoArtDirection = .world
    let eyebrow: String
    let title: String
    let subtitle: String
    let detail: String?
    let imageURL: String?
    let imageName: String?
    let marks: [BrandMark]
    let onSurfaceTap: (() -> Void)?
    let footer: Footer
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownCinemaTokens.worldStageSpacing) {
            if let onSurfaceTap {
                Button(action: onSurfaceTap) { header }
                    .buttonStyle(SkydownTactileButtonStyle())
            } else {
                header
            }
            footer
        }
        .padding(SkydownCinemaTokens.worldStagePadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(alignment: .top) {
            SkydownWorldPhoto(colorScheme: colorScheme, world: world, imageURL: imageURL,
                imageName: imageName, artDirection: artDirection)
                .frame(height: typeSize.isAccessibilitySize
                    ? SkydownCinemaTokens.worldPhotoAccessibleHeight : SkydownCinemaTokens.worldPhotoHeight)
                .skydownCinematicArrival()
                // SKYDOWN Deep: the film world looks through a viewfinder.
                .overlay { if world == .video { SkydownCameraHUD(showsFormat: false) } }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: SkydownCinemaTokens.worldStageSpacing) {
            Color.clear.frame(height: typeSize.isAccessibilitySize
                ? SkydownCinemaTokens.openingAccessibleImageRoom : SkydownCinemaTokens.openingImageRoom)
                .accessibilityHidden(true)
            ZStack {
                if let mark = marks.first {
                    Image(mark.imageName).resizable().renderingMode(.original).scaledToFit()
                }
            }
            .frame(width: SkydownCinemaTokens.worldLogoWidth, height: SkydownCinemaTokens.worldLogoHeight).accessibilityHidden(true)
            SkydownCinemaHorizon(colorScheme: colorScheme, world: world)
            if !eyebrow.isEmpty && !title.lowercased().hasPrefix(eyebrow.lowercased()) {
                Text(eyebrow.uppercased()).font(AppTypography.heroEyebrow).tracking(1.15)
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
            }
            Text(title).font(AppTypography.cinemaEditorialTitle)
                .foregroundStyle(AppColors.text(for: colorScheme)).accessibilityAddTraits(.isHeader)
            Text(subtitle).font(AppTypography.sectionHeadline)
                .foregroundStyle(AppColors.secondaryText(for: colorScheme))
            if let detail, !detail.normalizedHeroComparisonText.isEmpty,
               detail.normalizedHeroComparisonText != subtitle.normalizedHeroComparisonText {
                Text(detail).font(AppTypography.body)
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
            }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }
}
