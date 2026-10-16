import SwiftUI

struct ShopLandingCuratedModule: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let colorScheme: ColorScheme
    let featuredItem: MerchandiseItem?
    let editorialPicks: [MerchandiseItem]
    let onOpenItem: (MerchandiseItem) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingHero) {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
                SkydownActionGroup {
                    Text(AppLocalized.text("shop.featured.chip", fallback: "Staff picks"))
                        .font(.caption2.weight(.bold))
                        .foregroundColor(AppColors.accentHighlight(for: colorScheme))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule(style: .continuous)
                                .fill(AppColors.accentHighlight(for: colorScheme).opacity(0.12))
                        )
                    Text(AppLocalized.text("shop.featured.title", fallback: "Featured for you"))
                        .font(AppTypography.sectionTitle)
                        .fixedSize(horizontal: false, vertical: true)
                        .foregroundColor(AppColors.text(for: colorScheme))
                    Spacer(minLength: 0)
                }

                Text(AppLocalized.text("shop.featured.hint", fallback: "Start with the highlight, then pick a collection below to narrow the shelf."))
                    .font(.subheadline)
                    .lineSpacing(3)
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
            }

            if let featuredItem {
                let primaryImageString: String = {
                    if !featuredItem.customImageOverride.isEmpty {
                        return featuredItem.customImageOverride
                    }
                    return featuredItem.imageURLs.first ?? ""
                }()
                let displayImageURL = URL(string: primaryImageString)

                Button {
                    onOpenItem(featuredItem)
                } label: {
                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNone) {
                        ZStack(alignment: .bottom) {
                            if let displayImageURL {
                                AsyncImage(url: displayImageURL) { phase in
                                    switch phase {
                                    case .success(let image):
                                        image
                                            .resizable()
                                            .scaledToFill()
                                    default:
                                        AppColors.secondaryBackground(for: colorScheme)
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 288)
                                .clipped()
                            } else {
                                RoundedRectangle(cornerRadius: 0, style: .continuous)
                                    .fill(AppColors.accentMystic(for: colorScheme).opacity(0.1))
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 160)
                            }

                            LinearGradient(
                                colors: [
                                    .clear,
                                    Color.black.opacity(0.22)
                                ],
                                startPoint: .center,
                                endPoint: .bottom
                            )
                        }

                        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
                            Text(AppLocalized.text("shop.featured.badge", fallback: "Highlight"))
                                .font(.caption.weight(.bold))
                                .foregroundColor(AppColors.accent(for: colorScheme))
                                .tracking(0.6)
                            Text(featuredItem.name)
                                .font(AppTypography.sectionTitle)
                                .foregroundColor(AppColors.text(for: colorScheme))
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                            Text("\(featuredItem.currency) \(featuredItem.price, specifier: "%.2f")")
                                .font(.headline)
                                .foregroundColor(AppColors.secondaryText(for: colorScheme))
                        }
                        .padding(.horizontal, 22)
                        .padding(.vertical, 20)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: SkydownLayout.heroCornerRadius, style: .continuous)
                            .fill(AppColors.cardBackground(for: colorScheme).opacity(0.32))
                    )
                    .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.heroCornerRadius, style: .continuous))
                }
                .buttonStyle(.plain)
                .skydownInteractiveFeedback()
            }

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(alignment: .top, spacing: SkydownLayout.stackSpacingCompact) {
                    ForEach(Array(editorialPicks.enumerated()), id: \.offset) { _, item in
                        Button {
                            onOpenItem(item)
                        } label: {
                            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
                                ShopEditorialArtwork(
                                    urlString: item.customImageOverride.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                        ? (item.imageURLs.first ?? "") : item.customImageOverride,
                                    colorScheme: colorScheme
                                )
                                .frame(height: 180)
                                Text(item.name)
                                    .font(AppTypography.listTitle)
                                    .foregroundColor(AppColors.text(for: colorScheme).opacity(0.92))
                                    .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 2)
                                    .fixedSize(horizontal: false, vertical: true)
                                Text("\(item.currency) \(item.price, specifier: "%.2f")")
                                    .font(AppTypography.bodyCaption)
                                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .frame(width: dynamicTypeSize.isAccessibilitySize ? 240 : 180, alignment: .leading)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 9)
                            .background(
                                RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous)
                                    .fill(AppColors.cardBackground(for: colorScheme).opacity(0.45))
                            )
                        }
                        .buttonStyle(.plain)
                        .accessibilityHint(AppLocalized.text("shop.piece.open_hint", fallback: "Open product details and available options"))
                        .skydownInteractiveFeedback()
                    }
                }
            }
            .padding(.top, 2)
        }
    }
}
