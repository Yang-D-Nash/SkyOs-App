//
//  MerchandiseItemView.swift
//  Skydown App
//
//  Created by Yang D. Nash on 24.07.25.
//

import SwiftUI

struct MerchandiseItemView: View {
    let item: MerchandiseItem
    var shelfSpotlight: Bool = false
    var shelfSettled: Bool = false
    var onOpenSelection: (() -> Void)? = nil
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var selectedImageIndex = 0
    @State private var showingFullscreenGallery = false
    /// Katalogliste: Produkt als großes Plakat über die volle Breite statt Daumennagel (Owner 03.12. „premium“).
    @State private var posterWidth: CGFloat = 320
    /// Alle Katalogzeilen sind Plakate; die alten Größenstufen bleiben nur als Rückfall erhalten.
    private var usesPoster: Bool { true }
    private var imageWidth: CGFloat {
        if usesPoster { return max(posterWidth, 1) }
        if dynamicTypeSize.isAccessibilitySize { return 180 }
        if shelfSpotlight { return 132 }
        if shelfSettled { return 108 }
        return 112
    }
    private var imageHeight: CGFloat {
        if usesPoster { return max(posterWidth, 1) * 1.05 }
        if dynamicTypeSize.isAccessibilitySize { return 200 }
        if shelfSpotlight { return 168 }
        if shelfSettled { return 128 }
        return 132
    }
    private var rowHSpacing: CGFloat { shelfSettled ? 8 : 12 }
    private var imageCorner: CGFloat { shelfSpotlight ? 22 : (shelfSettled ? 16 : 18) }

    private var displayImageURLs: [String] {
        if let customOverride = item.customImageOverride.takeIfNotBlank() {
            return [customOverride] + item.imageURLs.filter { $0 != customOverride }
        }
        return item.imageURLs
    }

    private var safeImageURLs: [String] {
        displayImageURLs.isEmpty ? [""] : displayImageURLs
    }

    /// Featured drops use aurora highlight; core catalog uses primary slate accent.
    private var priceAccentColor: Color {
        item.featured
            ? AppColors.accentHighlight(for: colorScheme)
            : AppColors.accent(for: colorScheme)
    }

    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize || usesPoster
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: SkydownLayout.stackSpacingComfortable))
            : AnyLayout(HStackLayout(alignment: .top, spacing: rowHSpacing))
        return layout {
            imagePager

            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
                badgeStrip

                Text(item.name)
                    .font(usesPoster ? AppTypography.contentTitle : AppTypography.listTitle)
                    .foregroundColor(AppColors.text(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)

                Text(item.price.formatted(.currency(code: item.currency.trimmingCharacters(in: .whitespacesAndNewlines).uppercased())))
                    .font(AppTypography.primaryAction)
                    .foregroundColor(priceAccentColor)

                if !item.description.isEmpty {
                    Text(item.description)
                        .font(AppTypography.bodyCaption)
                        .foregroundColor(AppColors.secondaryText(for: colorScheme))
                        .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 2)
                        .fixedSize(horizontal: false, vertical: true)
                }

                let colors = Set(item.variants.compactMap { $0.color?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }.filter { !$0.isEmpty })
                let sizes = MerchandiseVariantResolver.availableSizes(for: item, includeUnavailable: true)
                if !colors.isEmpty || !sizes.isEmpty {
                    Text("\(colors.count) \(colors.count == 1 ? "Farbe" : "Farben") · \(sizes.count) \(sizes.count == 1 ? "Größe" : "Größen")")
                        .font(AppTypography.bodyCaption)
                        .foregroundColor(AppColors.secondaryText(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                }

                Text(item.hasCuratedMerchCategory ? item.merchCategorySubtitle : "House line")
                    .font(AppTypography.listMeta)
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
                    .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 1)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { posterWidth = $0 }
        .fullScreenCover(isPresented: $showingFullscreenGallery) {
            NavigationStack {
                MerchandiseFullscreenGalleryView(
                    itemName: item.name,
                    imageURLs: safeImageURLs,
                    selectedImageIndex: $selectedImageIndex
                )
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        SkydownToolbarActionButton(
                            title: AppLocalized.text("common.close", fallback: "Schließen"),
                            systemImage: "xmark",
                            accent: AppColors.accent(for: colorScheme),
                            colorScheme: colorScheme,
                            role: .muted,
                            font: .inter(.subheadline).weight(.semibold),
                            cornerRadius: SkydownLayout.denseRadius,
                            verticalPadding: 8,
                            expandToFullWidth: false,
                            action: { showingFullscreenGallery = false }
                        )
                        .accessibilityIdentifier("shop.merch.fullscreen.close")
                    }
                }
                .toolbarBackground(.hidden, for: .navigationBar)
                .toolbarColorScheme(.dark, for: .navigationBar)
                .navigationBarTitleDisplayMode(.inline)
                .skydownNavigationChrome(colorScheme: .dark)
            }
        }
    }

    private var imagePager: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedImageIndex) {
                ForEach(Array(safeImageURLs.enumerated()), id: \.offset) { index, urlString in
                    MerchCatalogThumbImage(
                        urlString: urlString,
                        colorScheme: colorScheme,
                        width: imageWidth,
                        height: imageHeight
                    )
                    .id("\(String(describing: item.id))-\(index)-\(urlString)")
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(width: imageWidth, height: imageHeight)
            .clipShape(RoundedRectangle(cornerRadius: usesPoster ? SkydownLayout.cardCornerRadius : imageCorner, style: .continuous))

            if safeImageURLs.count > 1 {
                HStack(spacing: SkydownLayout.stackSpacingNano) {
                    ForEach(safeImageURLs.indices, id: \.self) { index in
                        Capsule(style: .continuous)
                            .fill(index == selectedImageIndex ? AppColors.accent(for: colorScheme)
                                  : AppColors.secondaryText(for: colorScheme).opacity(0.45))
                            .frame(width: index == selectedImageIndex ? 12 : 5, height: 5)
                    }
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 5)
                .background(AppColors.cardBackground(for: colorScheme).opacity(0.94), in: Capsule())
                .padding(.bottom, 8)
            }

            Button {
                if let onOpenSelection { onOpenSelection() }
                else { showingFullscreenGallery = true }
            } label: {
                Image(systemName: onOpenSelection == nil ? "arrow.up.left.and.arrow.down.right" : "slider.horizontal.3")
                    .font(.caption2.weight(.bold))
                    .foregroundColor(.white)
                    .frame(minWidth: SkydownLayout.minimumTouchTarget, minHeight: SkydownLayout.minimumTouchTarget)
                    .background(Color.black.opacity(0.58))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            .skydownTactileAction()
            .accessibilityLabel(onOpenSelection == nil ? AppLocalized.text("ai.visual.fullscreen.open", fallback: "Open large") : "Farbe, Größe und Anzahl wählen")
            .accessibilityIdentifier("shop.merch.fullscreen.open")
            // Premium-Audit 04.12.: Abstand innerhalb der Bildfläche – vorher rutschte der Knopf 7 pt aus der Ecke.
            .padding(10)
            .frame(width: imageWidth, height: imageHeight, alignment: .topTrailing)
        }
        .frame(width: imageWidth, height: imageHeight)
    }

    private var badgeStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: SkydownLayout.stackSpacingMicro) {
                MerchInfoBadge(
                    text: item.available ? AppLocalized.text("shop.badge.live", fallback: "Live")
                        : AppLocalized.text("shop.badge.sold_out", fallback: "Sold out"),
                    colorScheme: colorScheme,
                    isAccent: item.available,
                    featured: item.featured
                )
                if item.hasCuratedMerchCategory {
                    MerchInfoBadge(
                        text: item.merchCategoryTitle,
                        colorScheme: colorScheme,
                        isAccent: false
                    )
                }
                if safeImageURLs.count > 1 {
                    MerchInfoBadge(
                        text: String(format: AppLocalized.text("shop.badge.images", fallback: "%d images"), safeImageURLs.count),
                        colorScheme: colorScheme,
                        isAccent: false
                    )
                }
                if let customBadge = item.customBadge.takeIfNotBlank() {
                    MerchInfoBadge(
                        text: customBadge,
                        colorScheme: colorScheme,
                        isAccent: false
                    )
                }
            }
        }
    }
}

private func merchImageURL(_ raw: String) -> URL? {
    let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty, let url = URL(string: trimmed) else { return nil }
    return url
}

/// List / card thumbnail: no implicit crossfade, static placeholder (no spinner) for calmer scroll.
private struct MerchCatalogThumbImage: View {
    let urlString: String
    let colorScheme: ColorScheme
    let width: CGFloat
    let height: CGFloat

    var body: some View {
        Group {
            if let url = merchImageURL(urlString) {
                AsyncImage(url: url, transaction: Transaction(animation: nil)) { phase in
                    switch phase {
                    case .empty:
                        thumbPlaceholder
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .padding(height > 200 ? 20 : 0)
                            .frame(width: width, height: height)
                            // Studio-Matte: Produktfotos sind auf Weiß fotografiert; Weiß dahinter vermeidet eine Kante im Bild.
                            .background(Color.white)
                            .clipped()
                    case .failure:
                        thumbPlaceholder
                    @unknown default:
                        thumbPlaceholder
                    }
                }
            } else {
                thumbPlaceholder
            }
        }
        .transaction { $0.animation = nil }
    }

    private var thumbPlaceholder: some View {
        RoundedRectangle(cornerRadius: SkydownLayout.messageBubbleRadius, style: .continuous)
            .fill(AppColors.secondaryBackground(for: colorScheme))
            .overlay {
                Image(systemName: "photo")
                    .font(.title3)
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme).opacity(0.35))
            }
            .frame(width: width, height: height)
    }
}

/// Fullscreen gallery: same no-fade policy; light spinner only while loading large asset.
private struct MerchGalleryImage: View {
    let urlString: String

    var body: some View {
        Group {
            if let url = merchImageURL(urlString) {
                AsyncImage(url: url, transaction: Transaction(animation: nil)) { phase in
                    switch phase {
                    case .empty:
                        SkydownPremiumCircularProgress(
                            tint: .white,
                            colorScheme: .dark,
                            scale: 0.82
                        )
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .padding(.horizontal, SkydownLayout.cardPadding)
                            .padding(.vertical, 40)
                    case .failure:
                        galleryPlaceholder
                    @unknown default:
                        galleryPlaceholder
                    }
                }
            } else {
                galleryPlaceholder
            }
        }
        .transaction { $0.animation = nil }
    }

    private var galleryPlaceholder: some View {
        Image(systemName: "photo")
            .font(.largeTitle)
            .foregroundStyle(.white.opacity(0.35))
    }
}

private struct MerchandiseFullscreenGalleryView: View {
    let itemName: String
    let imageURLs: [String]
    @Binding var selectedImageIndex: Int
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()

            TabView(selection: $selectedImageIndex) {
                ForEach(Array(imageURLs.enumerated()), id: \.offset) { index, urlString in
                    ZStack {
                        Color.black
                            .ignoresSafeArea()

                        MerchGalleryImage(urlString: urlString)
                    }
                    .tag(index)
                }
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .automatic))
        .safeAreaInset(edge: .bottom, spacing: SkydownLayout.stackSpacingNone) {
            HStack {
                Text(itemName)
                    .font(.inter(.subheadline).weight(.semibold))
                    .foregroundColor(.white)
                    .lineLimit(1)

                Spacer()

                Text(AppLocalized.format("shop.merchandise_item.of", fallback: "%1$@ von %2$@", "\(selectedImageIndex + 1)", "\(max(imageURLs.count, 1))"))
                    .font(.inter(.subheadline))
                    .foregroundColor(.white.opacity(0.76))
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(Color.black.opacity(0.72))
        }
        .accessibilityIdentifier("shop.merch.fullscreen.root")
        .toolbar(.hidden, for: .tabBar)
    }
}

private extension String {
    func takeIfNotBlank() -> String? {
        let trimmed = trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}

private struct MerchInfoBadge: View {
    let text: String
    let colorScheme: ColorScheme
    let isAccent: Bool
    var featured: Bool = false

    var body: some View {
        SkydownMetaLabel(
            text: text,
            tint: isAccent
                ? (featured
                    ? AppColors.accentHighlight(for: colorScheme)
                    : AppColors.accent(for: colorScheme))
                : AppColors.secondaryText(for: colorScheme)
        )
    }
}

#Preview {
    let mockItem = MerchandiseItem(
        id: "1",
        name: "Exklusives T-Shirt",
        price: 24.99,
        description: "Ein super cooles T-Shirt für jeden Anlass.",
        imageURLs: [
            "https://i.imgur.com/8QG3tQJ.png",
            "https://i.imgur.com/G20y5iQ.png",
            "https://i.imgur.com/R38w6kS.png"
        ],
        available: true
    )

    MerchandiseItemView(item: mockItem)
        .padding()
}
