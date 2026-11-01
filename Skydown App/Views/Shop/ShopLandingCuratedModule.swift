import SwiftUI

/// One real garment leads the collection; the full catalog remains below.
struct ShopLandingCuratedModule: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let colorScheme: ColorScheme
    let featuredItem: MerchandiseItem?
    let editorialPicks: [MerchandiseItem]
    let onOpenItem: (MerchandiseItem) -> Void

    private var secondaryPicks: [MerchandiseItem] {
        Array(editorialPicks.prefix(5)).filter { item in
            guard let featuredID = featuredItem?.id else { return true }
            return item.id != featuredID
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingHero) {
            if let featuredItem {
                Button { onOpenItem(featuredItem) } label: {
                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
                        ShopEditorialArtwork(
                            urlString: featuredItem.customImageOverride.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                ? (featuredItem.imageURLs.first ?? "") : featuredItem.customImageOverride,
                            colorScheme: colorScheme, blendsWithWorld: true
                        )
                        .frame(height: dynamicTypeSize.isAccessibilitySize
                            ? ShopCollectionSceneTokens.accessibleFeaturedHeight : ShopCollectionSceneTokens.featuredHeight)
                        Text(AppLocalized.text("shop.scene.featured", fallback: "Aus der Kollektion"))
                            .font(AppTypography.sectionEyebrow)
                            .foregroundStyle(AppColors.accentHighlight(for: colorScheme))
                        Text(featuredItem.name)
                            .font(AppTypography.sectionTitle)
                            .foregroundStyle(AppColors.text(for: colorScheme))
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        if featuredItem.price.isFinite && featuredItem.price > 0 {
                            Text(featuredItem.price, format: .currency(code: featuredItem.currency))
                                .font(.headline)
                                .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                        }
                        HStack {
                            Text(AppLocalized.text("shop.scene.open", fallback: "Piece ansehen"))
                                .font(AppTypography.buttonLabel)
                            Spacer(minLength: 8)
                            Image(systemName: "arrow.right").accessibilityHidden(true)
                        }
                        .foregroundStyle(AppColors.accentHighlight(for: colorScheme))
                        .frame(minHeight: SkydownActionTokens.minimumTarget)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(SkydownTactileButtonStyle())
                .accessibilityHint(AppLocalized.text("shop.piece.open_hint", fallback: "Open product details and available options"))
                .accessibilityIdentifier("shop.collection.featured")
            }

            if !secondaryPicks.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(alignment: .top, spacing: SkydownLayout.stackSpacingCompact) {
                        ForEach(Array(secondaryPicks.enumerated()), id: \.offset) { _, item in
                            Button { onOpenItem(item) } label: {
                                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
                                    ShopEditorialArtwork(
                                        urlString: item.customImageOverride.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                            ? (item.imageURLs.first ?? "") : item.customImageOverride,
                                        colorScheme: colorScheme
                                    )
                                    .frame(height: ShopCollectionSceneTokens.thumbnailHeight)
                                    Text(item.name)
                                        .font(AppTypography.listMeta)
                                        .foregroundStyle(AppColors.text(for: colorScheme))
                                        .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 2)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                .frame(width: dynamicTypeSize.isAccessibilitySize
                                    ? ShopCollectionSceneTokens.accessibleShelfWidth : ShopCollectionSceneTokens.shelfWidth,
                                    alignment: .leading)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(SkydownTactileButtonStyle())
                            .accessibilityHint(AppLocalized.text("shop.piece.open_hint", fallback: "Open product details and available options"))
                        }
                    }
                }
            }
        }
    }
}
