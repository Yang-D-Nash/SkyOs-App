import SwiftUI

/// One photographic opening shot. Content grows with type size; no mandatory intro delay.
struct SkydownOpeningStage: View {
    let title: String
    let message: String
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .center, spacing: SkydownCinemaTokens.worldStageSpacing) {
            // SKYDOWN Deep: the skyline mark rises as the hero of the arrival (finite, reduced-motion aware).
            Image("SkydownBrandLogo").resizable().renderingMode(.original).scaledToFit()
                .frame(width: typeSize.isAccessibilitySize ? SkydownCinemaTokens.worldLogoWidth : SkydownCinemaTokens.openingMarkWidth,
                       height: typeSize.isAccessibilitySize ? SkydownCinemaTokens.worldLogoHeight : SkydownCinemaTokens.openingMarkHeight)
                .frame(maxWidth: .infinity)
                .skydownCinematicArrival()
                .accessibilityHidden(true)
            Color.clear.frame(height: typeSize.isAccessibilitySize
                ? SkydownCinemaTokens.openingAccessibleImageRoom : 8).accessibilityHidden(true)
            SkydownCinemaHorizon(colorScheme: colorScheme).frame(width: SkydownCinemaTokens.openingMarkWidth * 0.6)
            // SKYDOWN Deep: a camera-slate tagline under the mark; an optional statement below it.
            Text(title.uppercased()).font(AppTypography.heroEyebrow).tracking(3.2)
                .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
            if !message.isEmpty {
                Text(message).font(AppTypography.cinemaEditorialTitle).foregroundStyle(AppColors.text(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Color.clear.frame(height: typeSize.isAccessibilitySize ? 0 : SkydownCinemaTokens.openingImageRoom / 4)
                .accessibilityHidden(true)
        }
        .padding(SkydownCinemaTokens.worldStagePadding)
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity, minHeight: typeSize.isAccessibilitySize
            ? SkydownCinemaTokens.openingAccessibleMinHeight : SkydownCinemaTokens.openingMinHeight, alignment: .center)
        .background(alignment: .top) {
            if typeSize.isAccessibilitySize {
                SkydownWorldPhoto(colorScheme: colorScheme, imageName: "SkydownStreetArrival")
                    .frame(height: SkydownCinemaTokens.worldPhotoAccessibleHeight)
                    .skydownCinematicArrival()
            } else {
                // SKYDOWN Deep: no photo behind the mark, only a soft cloud light around it.
                // The light fades out well inside its frame, so no edge of the frame is ever visible.
                RadialGradient(colors: [AppColors.accent(for: colorScheme).opacity(colorScheme == .dark ? 0.28 : 0.16), .clear],
                               center: .center, startRadius: 0, endRadius: SkydownCinemaTokens.openingMarkWidth * 0.75)
                    .frame(width: SkydownCinemaTokens.openingMarkWidth * 1.6, height: SkydownCinemaTokens.openingMarkHeight * 1.6)
                    .offset(y: SkydownCinemaTokens.worldStagePadding - SkydownCinemaTokens.openingMarkHeight * 0.3)
                    .accessibilityHidden(true)
            }
        }
    }
}
