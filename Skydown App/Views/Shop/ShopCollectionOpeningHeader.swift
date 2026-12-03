import SwiftUI

enum ShopCollectionSceneTokens {
    static let markSize: CGFloat = 52
    static let campaignLead: CGFloat = 230
    static let campaignHeight: CGFloat = 420
    static let featuredHeight: CGFloat = 300
    static let accessibleFeaturedHeight: CGFloat = 240
    static let thumbnailHeight: CGFloat = 112
    static let shelfWidth: CGFloat = 144
    static let accessibleShelfWidth: CGFloat = 200
    static let galleryMaximumHeight: CGFloat = 390
    static let galleryMinimumHeight: CGFloat = 240
    static let galleryWidthScale: CGFloat = 1
}

/// Collection identity, not an operational dashboard. Product selection follows immediately.
struct ShopCollectionOpeningHeader: View {
    let colorScheme: ColorScheme
    let eyebrow: String
    let title: String
    let subtitle: String
    let detail: String?
    let backgroundImageURL: String?

    private var hasCampaign: Bool {
        !(backgroundImageURL?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
            if hasCampaign {
                Color.clear.frame(height: ShopCollectionSceneTokens.campaignLead).accessibilityHidden(true)
            }
            HStack(spacing: SkydownLayout.stackSpacingCompact) {
                Image("SkydownX22BrandLogo")
                    .resizable().scaledToFit()
                    .frame(width: ShopCollectionSceneTokens.markSize, height: ShopCollectionSceneTokens.markSize)
                    .accessibilityHidden(true)
                Text(eyebrow)
                    .font(AppTypography.sectionEyebrow)
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            SkydownCinemaHorizon(colorScheme: colorScheme, world: .shop)
            Text(title)
                .font(AppTypography.cinemaEntryTitle(size: SkydownCinemaTokens.heroTitleSize))
                .foregroundStyle(AppColors.text(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(subtitle)
                .font(AppTypography.body)
                .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
            if let detail, !detail.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Text(detail)
                    .font(AppTypography.bodyCaption)
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(alignment: .top) {
            if hasCampaign {
                SkydownWorldPhoto(colorScheme: colorScheme, world: .shop,
                    imageURL: backgroundImageURL, imageName: nil)
                    .frame(height: ShopCollectionSceneTokens.campaignHeight)
                    // Randlos über die volle Breite, keine Seitenkanten (Owner 03.12.).
                    .containerRelativeFrame(.horizontal)
                    .skydownCinematicArrival()
            }
        }
        .accessibilityIdentifier("shop.collection.opening")
    }
}
