import SwiftUI

/// A genuinely loaded, empty catalog. Not a network error or a closed store.
struct ShopCollectionWaitingView: View {
    let colorScheme: ColorScheme
    let onExploreMusic: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.sectionSpacing) {
            Text("SKYDOWN / MERCH")
                .font(AppTypography.sectionEyebrow)
                .foregroundStyle(AppColors.secondaryText(for: colorScheme))
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingRelaxed) {
                Image(systemName: "tshirt")
                    .font(.system(size: 64, weight: .ultraLight))
                    .foregroundStyle(AppColors.accent(for: colorScheme))
                    .accessibilityHidden(true)
                SkydownScreenHeading(
                    title: AppLocalized.text("shop.waiting.title", fallback: "Sound. Vision. Pieces."),
                    colorScheme: colorScheme,
                    subtitle: AppLocalized.text("shop.waiting.subtitle", fallback: "The same world. Something you can wear.")
                )
            }
            .padding(SkydownLayout.cardPadding)
            .frame(maxWidth: .infinity, minHeight: 260, alignment: .leading)
            .skydownPanelSurface(colorScheme: colorScheme)
            Text(AppLocalized.text("shop.waiting.body", fallback: "No pieces are currently published here. When products are available, you will find the collection, images and options in this space."))
                .font(AppTypography.body)
                .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
            if let onExploreMusic {
                SkydownBrandActionButton(
                    title: AppLocalized.text("shop.waiting.music", fallback: "Explore the sound"),
                    systemImage: "music.note", accent: AppColors.accent(for: colorScheme),
                    colorScheme: colorScheme, role: .muted, action: onExploreMusic
                )
                .accessibilityIdentifier("shop.waiting.music")
            }
        }
        .accessibilityIdentifier("shop.waiting")
    }
}
