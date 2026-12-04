import SwiftUI

/// One opening shot. Content grows with type size; no mandatory intro delay, no ambient loop.
/// Kino-Titel: the mark is revealed by a travelling light edge while the camera settles, then a
/// neutral hairline and the slate tagline follow. One finite progress; Reduce Motion shows the end frame.
struct SkydownOpeningStage: View {
    let title: String
    let message: String
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var progress: Double = 0

    @ViewBuilder private var mark: some View {
        let large = !typeSize.isAccessibilitySize
        Image("SkydownBrandLogo").resizable().renderingMode(.original).scaledToFit()
            .frame(width: large ? SkydownCinemaTokens.openingMarkWidth : SkydownCinemaTokens.worldLogoWidth,
                   height: large ? SkydownCinemaTokens.openingMarkHeight : SkydownCinemaTokens.worldLogoHeight)
            .modifier(SkydownTitleReveal(progress: large ? progress : 1))
            .frame(maxWidth: .infinity)
            .accessibilityHidden(true)
    }

    var body: some View {
        VStack(alignment: .center, spacing: SkydownCinemaTokens.worldStageSpacing) {
            mark
            Color.clear.frame(height: typeSize.isAccessibilitySize
                ? SkydownCinemaTokens.openingAccessibleImageRoom : 4).accessibilityHidden(true)
            SkydownCinemaHorizon(colorScheme: colorScheme, centered: true)
                .frame(width: SkydownCinemaTokens.openingMarkWidth * 0.5)
                .modifier(SkydownPhaseFade(progress: progress, from: 0.50, to: 0.78))
            // The slate tagline arrives last, like the credit under a film title.
            Text(title.uppercased()).font(AppTypography.heroEyebrow).tracking(3.6)
                .foregroundStyle(AppColors.text(for: colorScheme).opacity(0.86))
                .fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
                .modifier(SkydownPhaseFade(progress: progress, from: 0.62, to: 0.92, rise: 6))
            if !message.isEmpty {
                Text(message).font(AppTypography.cinemaEditorialTitle).skydownLineHeight(.display).foregroundStyle(AppColors.text(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                    .modifier(SkydownPhaseFade(progress: progress, from: 0.70, to: 1, rise: 6))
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
                SkydownOpeningAtmosphere(colorScheme: colorScheme, settled: true)
                    .modifier(SkydownPhaseFade(progress: progress, from: 0.10, to: 0.70))
            }
        }
        .onAppear {
            guard progress < 1 else { return }
            if reduceMotion { progress = 1 } else {
                withAnimation(.linear(duration: SkydownTitleRevealTokens.durationMillis / 1000)) { progress = 1 }
            }
        }
    }
}
