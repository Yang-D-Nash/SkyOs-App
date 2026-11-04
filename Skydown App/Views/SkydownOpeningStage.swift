import SwiftUI

/// One photographic opening shot. Content grows with type size; no mandatory intro delay.
struct SkydownOpeningStage: View {
    let title: String
    let message: String
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var visible = false

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownCinemaTokens.worldStageSpacing) {
            Color.clear.frame(height: typeSize.isAccessibilitySize
                ? SkydownCinemaTokens.openingAccessibleImageRoom : SkydownCinemaTokens.openingImageRoom).accessibilityHidden(true)
            Image("SkydownBrandLogo").resizable().renderingMode(.original).scaledToFit()
                .frame(width: SkydownCinemaTokens.worldLogoWidth, height: SkydownCinemaTokens.worldLogoHeight).accessibilityHidden(true)
            Text(title).font(AppTypography.cinemaEditorialTitle).foregroundStyle(AppColors.text(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
            Text(message).font(AppTypography.body).foregroundStyle(AppColors.secondaryText(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(SkydownCinemaTokens.worldStagePadding)
        .frame(maxWidth: .infinity, minHeight: typeSize.isAccessibilitySize
            ? SkydownCinemaTokens.openingAccessibleMinHeight : SkydownCinemaTokens.openingMinHeight, alignment: .bottomLeading)
        .background(alignment: .top) {
            SkydownWorldPhoto(colorScheme: colorScheme, imageName: "SkydownStreetArrival")
                .frame(height: typeSize.isAccessibilitySize
                    ? SkydownCinemaTokens.worldPhotoAccessibleHeight : SkydownCinemaTokens.worldPhotoHeight)
                .overlay(alignment: .top) {
                    SkydownLottieAccent(kind: .horizon, tint: AppColors.accent(for: colorScheme))
                        .frame(maxWidth: .infinity).frame(height: SkydownCinemaTokens.worldLogoHeight)
                        .padding(.top, SkydownCinemaTokens.worldStagePadding + (typeSize.isAccessibilitySize
                            ? SkydownCinemaTokens.openingAccessibleImageRoom : SkydownCinemaTokens.openingImageRoom))
                        .opacity(0.65)
                }
        }
        .opacity(reduceMotion || visible ? 1 : 0)
        .onAppear {
            withAnimation(reduceMotion ? nil : .easeOut(duration: SkydownCinemaTokens.openingRevealMillis / 1_000)) {
                visible = true
            }
        }
    }
}
