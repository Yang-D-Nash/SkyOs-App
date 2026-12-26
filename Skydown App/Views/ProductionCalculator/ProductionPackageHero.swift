import SwiftUI

struct ProductionPackageHero: View {
    let colorScheme: ColorScheme
    let copy: ProductionPackageCopy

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
            Text(copy["heroKicker"])
                .font(.inter(.caption).weight(.semibold))
                .tracking(1.2)
                .foregroundStyle(AppColors.secondaryText(for: colorScheme))
            Text(copy["heroTitle"])
                .font(AppTypography.cinemaEditorialTitle).skydownLineHeight(.display)
                .accessibilityAddTraits(.isHeader)
            Text(copy["heroBody"])
                .foregroundStyle(AppColors.secondaryText(for: colorScheme))
        }
    }
}
