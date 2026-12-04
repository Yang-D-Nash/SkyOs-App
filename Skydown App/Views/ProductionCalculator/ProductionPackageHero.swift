import SwiftUI

struct ProductionPackageHero: View {
    let colorScheme: ColorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
            Color.clear.aspectRatio(2.4, contentMode: .fit)
                .overlay {
                    GeometryReader { frame in
                        Image("SkydownLiveProduction")
                            .resizable().scaledToFill()
                            .frame(width: frame.size.width, height: frame.size.height)
                            .clipped()
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.heroCornerRadius))
                .accessibilityHidden(true)
            Text("SKYDOWN · PRODUKTION")
                .font(.inter(.caption).weight(.semibold))
                .tracking(1.2)
                .foregroundStyle(AppColors.secondaryText(for: colorScheme))
            Text("Filmproduktion")
                .font(AppTypography.cinemaEditorialTitle).skydownLineHeight(.display)
                .accessibilityAddTraits(.isHeader)
            Text("Wir filmen vor Ort oder arbeiten mit deinem Material.")
                .foregroundStyle(AppColors.secondaryText(for: colorScheme))
        }
    }
}
