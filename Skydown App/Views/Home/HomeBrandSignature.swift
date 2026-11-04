import SwiftUI

/// Brand-led finite light beneath the signature; never across the reading axis or controls.
struct HomeBrandSignature: View {
    var body: some View {
        HStack(spacing: HomeOpeningSceneTokens.brandSpacing) {
            Image("SkydownBrandLogo").resizable().renderingMode(.original).scaledToFit()
                .frame(width: HomeOpeningSceneTokens.markWidth, height: HomeOpeningSceneTokens.markHeight)
                .accessibilityHidden(true)
            Text("22kydwn").font(AppTypography.cinemaEntryTitle(size: 24))
            Spacer(minLength: 0)
        }
        .foregroundStyle(.white)
        .background(alignment: .bottom) {
            if !SkydownHomeRivePilot.enabled {
                SkydownLottieAccent(kind: .horizon, tint: .white)
                    .frame(maxWidth: .infinity).frame(height: HomeOpeningSceneTokens.markHeight)
                    .offset(y: HomeOpeningSceneTokens.markHeight / 2).opacity(0.65)
            }
        }
    }
}
