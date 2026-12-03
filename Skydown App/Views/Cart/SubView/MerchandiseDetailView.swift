//
//  MerchandiseDetailView.swift
//  Skydown App
//
//  Created by Yang D. Nash on 24.07.25.
//

import SwiftUI

/// Full-screen merchandise product detail: variants, story, add to cart. Not a support/contact form.
struct MerchandiseDetailView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var cartVM: CartViewModel
    @EnvironmentObject var authManager: AuthManager
    let item: MerchandiseItem
    let storeIsOpen: Bool
    let isContextCurrent: () -> Bool
    let onOpenCart: () -> Void
    let onAddedToCart: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var cartAddState: MerchCartAddState = .idle

    private var merchFooterAnimation: Animation {
        reduceMotion ? .linear(duration: 0.01) : .easeInOut(duration: 0.18)
    }

    @State private var selectedSize = ""
    @State private var selectedColor = ""
    @State private var selectedQuantity = 1
    @State private var selectionProductID: String?
    @State private var didInitializeSelection = false
    @State private var selectionSessionIdentity: UUID?

    @State private var selectedHeroImageIndex = 0
    @State private var showingFullscreenGallery = false
    @Namespace private var galleryHeroNamespace
    @State private var pendingRouteToCart = false
    @State private var pendingRouteAccountID: String?
    @State private var pendingRouteSessionIdentity: UUID?

    init(
        item: MerchandiseItem,
        storeIsOpen: Bool,
        isContextCurrent: @escaping () -> Bool = { true },
        onOpenCart: @escaping () -> Void = {},
        onAddedToCart: @escaping () -> Void = {}
    ) {
        self.item = item
        self.storeIsOpen = storeIsOpen
        self.isContextCurrent = isContextCurrent
        self.onOpenCart = onOpenCart
        self.onAddedToCart = onAddedToCart
    }

    private var availableSizes: [String] {
        MerchProductOptions.sizes(for: item, color: selectedColor)
    }

    private var availableColors: [String] {
        MerchProductOptions.colors(for: item)
    }

    private var resolvedVariant: MerchandiseVariant? {
        guard !item.variants.isEmpty else { return nil }
        return try? MerchandiseVariantResolver.resolveVariant(
            for: item,
            size: selectedSize,
            color: selectedColor.trimmedNonEmpty
        )
    }

    // Browsing a prepared colorway must not imply that it can be purchased.
    private var previewVariant: MerchandiseVariant? {
        MerchProductOptions.preview(for: item, size: selectedSize, color: selectedColor)
    }

    private var isSelectionValid: Bool {
        !selectedSize.isEmpty &&
        (availableColors.isEmpty || availableColors.contains(selectedColor)) &&
        (1...10).contains(selectedQuantity) &&
        selectedUnitPrice.isFinite && selectedUnitPrice > 0 &&
        (selectedUnitPrice * Double(selectedQuantity)).isFinite &&
        selectedCurrency == item.currency.trimmingCharacters(in: .whitespacesAndNewlines).uppercased() &&
        (item.variants.isEmpty || resolvedVariant != nil)
    }

    private var selectedUnitPrice: Double { previewVariant?.price ?? item.price }

    private var selectedCurrency: String {
        (previewVariant?.currency ?? item.currency).trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
    }

    /// A price can be known while buying is paused; availability is not a pricing identity.
    private var hasResolvedPrice: Bool {
        !selectedSize.isEmpty && (availableColors.isEmpty || availableColors.contains(selectedColor)) &&
        selectedUnitPrice.isFinite && selectedUnitPrice > 0 &&
        (1...10).contains(selectedQuantity) && (selectedUnitPrice * Double(selectedQuantity)).isFinite &&
        selectedCurrency == item.currency.trimmingCharacters(in: .whitespacesAndNewlines).uppercased() &&
        (item.variants.isEmpty || previewVariant != nil)
    }

    private var canOrder: Bool {
        isSelectionValid && authManager.userSession != nil && storeIsOpen && item.available
            && item.availableForSale && !item.isArchived
            && selectionSessionIdentity == authManager.currentSessionIdentity && isContextCurrent()
    }

    private var publishedForSale: Bool { item.available && item.availableForSale && !item.isArchived }

    private var selectionSummary: String {
        var parts = ["\(selectedQuantity)x", selectedSize.isEmpty
            ? AppLocalized.text("shop.selection.choose_size", fallback: "Größe wählen") : selectedSize]
        if let color = selectedColor.trimmedNonEmpty {
            parts.append(color)
        }
        return parts.joined(separator: " • ")
    }

    private var optionSummary: String {
        let colorCount = availableColors.isEmpty ? 0 : availableColors.count
        if colorCount > 0 {
            return "\(availableSizes.count) \(AppLocalized.text("shop.detail.options.sizes", fallback: "sizes")) • \(colorCount) \(AppLocalized.text("shop.detail.options.colors", fallback: "colors"))"
        }
        return "\(availableSizes.count) \(AppLocalized.text("shop.detail.options.sizes", fallback: "sizes"))"
    }

    private var totalPriceLabel: String {
        hasResolvedPrice ? (selectedUnitPrice * Double(selectedQuantity)).formatted(.currency(code: selectedCurrency))
            : AppLocalized.text("shop.detail.price.after_selection", fallback: "Price after choosing a colour and size.")
    }

    private var purchaseHoldMessage: String {
        if authManager.userSession == nil {
            return AppLocalized.text("shop.detail.notice.login_required", fallback: "Sign in to use cart and checkout in app.")
        }
        if !storeIsOpen {
            return AppLocalized.text("shop.detail.notice.store_paused", fallback: "Store is paused. Products stay visible, checkout is unavailable.")
        }
        if !item.available || !item.availableForSale || item.isArchived {
            return AppLocalized.text("shop.detail.notice.unavailable", fallback: "This drop is currently unavailable for checkout.")
        }
        if selectedSize.isEmpty { return AppLocalized.text("shop.selection.choose_size", fallback: "Choose size") }
        if !item.variants.isEmpty && resolvedVariant == nil {
            return AppLocalized.text("shop.detail.notice.variant_missing", fallback: "Selected variant is unavailable. Check size and color.")
        }
        return AppLocalized.text("shop.detail.footer.prebuy_check", fallback: "Before purchase: check selection and status")
    }

    private var availabilityTrustLine: String {
        if publishedForSale && storeIsOpen {
            return "Drop aktuell verfuegbar."
        }
        if !storeIsOpen {
            return "Drop sichtbar, Checkout pausiert."
        }
        return "Drop aktuell nicht verfuegbar."
    }

    private var shippingTrustLine: String {
        "Bestellung bei unserem Produktionspartner nach bestätigtem Zahlungseingang. Lieferzeit bis zu 6 Wochen ab Zahlungseingang. Versandkosten siehst du vor dem Kauf."
    }

    private var supportTrustLine: String {
        "Support ist jederzeit in den Einstellungen erreichbar."
    }

    private var selectedVariantImageURLs: [String] {
        // Colour previews do not require a purchasable size selection.
        // Prefer an exact size if selected, then another image-bearing variant
        // of the same colour. Never borrow artwork from a different colour.
        MerchProductOptions.colorImages(for: item, size: selectedSize, color: selectedColor)
    }

    private var heroImageURLs: [String] {
        if !selectedVariantImageURLs.isEmpty { return Array(selectedVariantImageURLs.prefix(8)) }
        let images = MerchProductOptions.genericImages(for: item)
        return images.isEmpty ? [""] : images
    }

    private var readinessTitle: String {
        if canOrder {
            return AppLocalized.text("shop.detail.readiness.ready", fallback: "Bereit")
        }
        if authManager.userSession == nil {
            return AppLocalized.text("shop.detail.readiness.login", fallback: "Login")
        }
        if !storeIsOpen {
            return AppLocalized.text("shop.detail.readiness.store_paused", fallback: "Store pausiert")
        }
        if !publishedForSale {
            return AppLocalized.text("shop.detail.readiness.not_live", fallback: "Nicht live")
        }
        if previewVariant?.availableForSale == false {
            return AppLocalized.text("shop.detail.readiness.variant_unavailable", fallback: "Variante nicht verfügbar")
        }
        return AppLocalized.text("shop.detail.readiness.check_selection", fallback: "Auswahl pruefen")
    }

    private var readinessDetail: String {
        if canOrder {
            return AppLocalized.text("shop.detail.readiness.detail.ready", fallback: "Bereit fuer den Warenkorb")
        }
        if authManager.userSession == nil {
            return AppLocalized.text("shop.detail.readiness.detail.login_required", fallback: "Login erforderlich")
        }
        if !storeIsOpen {
            return AppLocalized.text("shop.detail.readiness.detail.store_paused", fallback: "Store pausiert")
        }
        if !publishedForSale {
            return AppLocalized.text("shop.detail.readiness.detail.not_live", fallback: "Nicht live")
        }
        if previewVariant?.availableForSale == false {
            return AppLocalized.text("shop.detail.readiness.detail.variant_unavailable", fallback: "Du kannst die Farbe ansehen, aber diese Größe derzeit nicht in den Warenkorb legen.")
        }
        return AppLocalized.text("shop.detail.readiness.detail.choose_variant", fallback: "Variante waehlen")
    }

    private func addToCart() {
        guard cartAddState != .adding, cartAddState != .added else { return }
        guard canOrder else {
            cartAddState = .failed(MerchCartAddFailure.stateChanged.userMessage)
            return
        }
        cartAddState = .adding
        let result = cartVM.addItem(
            item,
            size: selectedSize,
            color: selectedColor.trimmedNonEmpty,
            quantity: selectedQuantity,
            storeIsOpen: storeIsOpen
        )
        guard selectionSessionIdentity == authManager.currentSessionIdentity, isContextCurrent() else {
            cartAddState = .failed(MerchCartAddFailure.stateChanged.userMessage)
            return
        }
        withAnimation(merchFooterAnimation) {
            switch result {
            case .success:
                cartAddState = .added
                onAddedToCart()
            case .failure(let error): cartAddState = .failed(error.userMessage)
            }
        }
        if case .success = result { SkydownHaptics.notification(.success) }
        else { SkydownHaptics.notification(.warning) }
    }

    private func openCartFromDetail() {
        guard cartAddState != .adding, selectionSessionIdentity == authManager.currentSessionIdentity else { return }
        pendingRouteAccountID = authManager.userSession?.id
        pendingRouteSessionIdentity = authManager.currentSessionIdentity
        pendingRouteToCart = true
        dismiss()
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingComfortable) {
                MerchDetailHeroCard(
                    colorScheme: colorScheme,
                    itemName: item.name,
                    price: hasResolvedPrice ? selectedUnitPrice : nil,
                    currency: selectedCurrency,
                    imageURLs: heroImageURLs,
                    selectedImageIndex: $selectedHeroImageIndex,
                    onOpenFullscreen: {
                        SkydownHeroFeedback.open()
                        showingFullscreenGallery = true
                    }
                )
                .skydownHeroScope(galleryHeroNamespace)

                MerchBuyerSelection(
                    sizes: availableSizes, colors: availableColors,
                    size: $selectedSize, color: $selectedColor,
                    quantity: $selectedQuantity, colorScheme: colorScheme
                )

                if !selectedColor.isEmpty && selectedVariantImageURLs.isEmpty {
                    Label(AppLocalized.text("shop.gallery.generic_color_hint", fallback: "Allgemeine Produktansicht · Für die gewählte Farbe ist noch kein eigenes Farbbild hinterlegt."), systemImage: "photo")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                MerchDetailReadinessStrip(
                    colorScheme: colorScheme,
                    readinessTitle: readinessTitle,
                    readinessDetail: readinessDetail,
                    accountTitle: authManager.userSession != nil
                        ? AppLocalized.text("shop.detail.account.active", fallback: "Aktiv")
                        : AppLocalized.text("shop.detail.account.login", fallback: "Login"),
                    accountDetail: authManager.userSession != nil
                        ? AppLocalized.text("shop.detail.account.detail.in_app", fallback: "Checkout in der App")
                        : AppLocalized.text("shop.detail.account.detail.login_to_order", fallback: "Zum Bestellen anmelden"),
                    selectionTitle: selectionSummary,
                    selectionDetail: optionSummary
                )

                DisclosureGroup(AppLocalized.text("shop.detail.purchase_info", fallback: "Purchase information")) {
                MerchDetailTrustModule(
                    colorScheme: colorScheme,
                    availability: availabilityTrustLine,
                    shipping: shippingTrustLine,
                    support: supportTrustLine
                )
                }
                .font(AppTypography.sectionHeadline)
                .tint(AppColors.accent(for: colorScheme))
                .accessibilityIdentifier("shop.detail.purchase_info.expand")

                if let guide = item.sizeGuide {
                    MerchSizeGuideView(guide: guide)
                        .tint(AppColors.accent(for: colorScheme))
                }

                if let story = item.description.trimmedNonEmpty {
                    MerchDetailSectionCard(title: AppLocalized.text("shop.detail.section.story", fallback: "Story"), colorScheme: colorScheme) {
                        Text(story)
                            .font(.body)
                            .foregroundColor(AppColors.secondaryText(for: colorScheme))

                        HStack(spacing: SkydownLayout.stackSpacingPill) {
                            MerchDetailBadge(
                                text: storeIsOpen
                                    ? AppLocalized.text("shop.detail.badge.live", fallback: "Live")
                                    : AppLocalized.text("shop.detail.badge.paused", fallback: "Pausiert"),
                                colorScheme: colorScheme
                            )
                            MerchDetailBadge(
                                text: item.available
                                    ? AppLocalized.text("shop.detail.badge.visible", fallback: "Sichtbar")
                                    : AppLocalized.text("shop.detail.badge.offline", fallback: "Offline"),
                                colorScheme: colorScheme
                            )
                        }
                    }
                }

                if authManager.userSession == nil {
                    MerchDetailSectionCard(title: AppLocalized.text("shop.detail.section.notice", fallback: "Notice"), colorScheme: colorScheme) {
                        Text(AppLocalized.text("shop.detail.notice.login_required", fallback: "Sign in to use cart and checkout in app."))
                            .font(.body)
                            .foregroundColor(AppColors.secondaryText(for: colorScheme))
                    }
                } else if !storeIsOpen {
                    MerchDetailSectionCard(title: AppLocalized.text("shop.detail.section.store_paused", fallback: "Store paused"), colorScheme: colorScheme) {
                        Text(AppLocalized.text("shop.detail.notice.store_paused", fallback: "Store is paused. Products stay visible, checkout is unavailable."))
                            .font(.body)
                            .foregroundColor(AppColors.secondaryText(for: colorScheme))
                    }
                } else if !publishedForSale {
                    MerchDetailSectionCard(title: AppLocalized.text("shop.detail.section.unavailable", fallback: "Unavailable"), colorScheme: colorScheme) {
                        Text(AppLocalized.text("shop.detail.notice.unavailable", fallback: "This drop is currently unavailable for checkout."))
                            .font(.body)
                            .foregroundColor(AppColors.secondaryText(for: colorScheme))
                    }
                } else if !item.variants.isEmpty && resolvedVariant == nil {
                    MerchDetailSectionCard(title: AppLocalized.text("shop.detail.section.variant_missing", fallback: "Variant missing"), colorScheme: colorScheme) {
                        Text(AppLocalized.text("shop.detail.notice.variant_missing", fallback: "Selected variant is unavailable. Check size and color."))
                            .font(.body)
                            .foregroundColor(AppColors.secondaryText(for: colorScheme))
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .padding(.bottom, 28)
        }
        .scrollIndicators(.hidden)
        .accessibilityIdentifier("shop.merch.detail.root")
        .background {
            AppColors.primaryBackground(for: colorScheme)
                .overlay { SkydownAtmosphereBackdrop(colorScheme: colorScheme, world: .shop) }
                .ignoresSafeArea()
        }
        .navigationTitle(item.name)
        .navigationBarTitleDisplayMode(.inline)
        .skydownNavigationChrome(colorScheme: colorScheme)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                SkydownToolbarAction(
                    title: AppLocalized.text("common.close", fallback: "Close"),
                    systemImage: "xmark",
                    prefersIconOnly: true,
                    action: { dismiss() }
                )
                .accessibilityIdentifier("shop.merch.detail.close")
            }
        }
        .modifier(MerchDetailPurchaseViewport {
            VStack(spacing: SkydownLayout.stackSpacingPill) {

                let summaryLayout = dynamicTypeSize.isAccessibilitySize
                    ? AnyLayout(VStackLayout(alignment: .leading, spacing: SkydownLayout.stackSpacingPill))
                    : AnyLayout(HStackLayout(spacing: SkydownLayout.stackSpacingPill))
                summaryLayout {
                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingHairline) {
                        Text(AppLocalized.text("shop.selection.title", fallback: "Your selection"))
                            .font(AppTypography.bodyCaption)
                            .foregroundColor(AppColors.secondaryText(for: colorScheme))
                        Text(selectionSummary)
                            .font(AppTypography.listTitle)
                            .foregroundColor(AppColors.text(for: colorScheme))
                            .fixedSize(horizontal: false, vertical: true)
                        if hasResolvedPrice {
                            Text("\(selectedQuantity) × \(selectedUnitPrice.formatted(.currency(code: selectedCurrency)))")
                                .font(AppTypography.listMeta).foregroundColor(AppColors.secondaryText(for: colorScheme))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    if !dynamicTypeSize.isAccessibilitySize { Spacer(minLength: 0) }
                    VStack(alignment: .trailing, spacing: SkydownLayout.stackSpacingHairline) {
                        Text(AppLocalized.text("orders.meta.total", fallback: "Total"))
                            .font(AppTypography.bodyCaption)
                            .foregroundColor(AppColors.secondaryText(for: colorScheme))
                        Text(totalPriceLabel)
                            .font(hasResolvedPrice ? AppTypography.primaryAction : AppTypography.bodyCaption)
                            .monospacedDigit()
                            .foregroundColor(hasResolvedPrice ? AppColors.accent(for: colorScheme) : AppColors.secondaryText(for: colorScheme))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.horizontal, 20)

                MerchCartAddFeedback(state: cartAddState, colorScheme: colorScheme,
                    onContinueShopping: { dismiss() }, onGoToCart: openCartFromDetail)
                    .padding(.horizontal, 20)

                if cartAddState != .added {
                SkydownBrandActionButton(
                    title: orderButtonTitle,
                    accent: AppColors.accent(for: colorScheme),
                    colorScheme: colorScheme,
                    isEnabled: canOrder,
                    isLoading: cartAddState == .adding,
                    font: .headline,
                    cornerRadius: SkydownLayout.cardCornerRadius,
                    verticalPadding: 14,
                    action: addToCart
                )
                .frame(minHeight: 50)
                .padding(.horizontal, 20)

                Text(
                    canOrder
                        ? AppLocalized.text("shop.cart.add.ready.detail", fallback: "Zum Warenkorb hinzufügen. Noch kein Kauf.")
                        : purchaseHoldMessage
                )
                    .font(.caption.weight(.semibold))
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.horizontal, 20)
                }
            }
            .padding(.bottom, 14)
            .padding(.top, SkydownLayout.stackSpacingPill)
            // Fläche und weicher Übergang liegen am Viewport (MerchDetailPurchaseViewport), nicht im geclippten Scroll.
            .animation(merchFooterAnimation, value: canOrder)
            .animation(merchFooterAnimation, value: selectedQuantity)
            .animation(merchFooterAnimation, value: selectedSize)
            .animation(merchFooterAnimation, value: selectedColor)
            .animation(merchFooterAnimation, value: cartAddState)
        })
        .onAppear {
            guard !didInitializeSelection || selectionProductID != item.id else { return }
            didInitializeSelection = true
            selectionProductID = item.id
            selectionSessionIdentity = authManager.currentSessionIdentity
            selectedColor = availableColors.first ?? ""
            selectedSize = ""
            selectedQuantity = 1
        }
        .onChange(of: selectedColor) {
            cartAddState = .idle
            selectedSize = MerchProductOptions.retained(selectedSize, in: availableSizes)
        }
        .onChange(of: availableColors) {
            let retainedColor = MerchProductOptions.retained(selectedColor, in: availableColors)
            if retainedColor.isEmpty && !selectedColor.isEmpty {
                selectedSize = ""
            }
            selectedColor = retainedColor
        }
        .onChange(of: availableSizes) {
            selectedSize = MerchProductOptions.retained(selectedSize, in: availableSizes)
        }
        .onChange(of: selectedSize) { cartAddState = .idle }
        .onChange(of: selectedQuantity) { cartAddState = .idle }
        .onChange(of: item.variants) { cartAddState = .idle }
        .onChange(of: selectedUnitPrice) { cartAddState = .idle }
        .onChange(of: selectedCurrency) { cartAddState = .idle }
        .onChange(of: canOrder) { if !canOrder { cartAddState = .idle } }
        .onChange(of: authManager.currentSessionIdentity) {
            cartAddState = .idle
            pendingRouteToCart = false
            pendingRouteAccountID = nil
            pendingRouteSessionIdentity = nil
        }
        .onChange(of: heroImageURLs) { previous, current in
            let selectedURL = previous.indices.contains(selectedHeroImageIndex) ? previous[selectedHeroImageIndex] : nil
            selectedHeroImageIndex = selectedURL.flatMap { current.firstIndex(of: $0) } ?? 0
        }
        .onDisappear {
            guard pendingRouteToCart else { return }
            pendingRouteToCart = false
            let routeAccountID = pendingRouteAccountID
            let routeSessionIdentity = pendingRouteSessionIdentity
            pendingRouteAccountID = nil
            pendingRouteSessionIdentity = nil
            DispatchQueue.main.async {
                guard authManager.userSession?.id == routeAccountID,
                      authManager.currentSessionIdentity == routeSessionIdentity else { return }
                onOpenCart()
            }
        }
        .fullScreenCover(isPresented: $showingFullscreenGallery) {
            NavigationStack {
                MerchDetailFullscreenGalleryView(
                    itemName: item.name,
                    imageURLs: heroImageURLs,
                    selectedImageIndex: $selectedHeroImageIndex
                )
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        SkydownToolbarActionButton(
                            title: AppLocalized.text("common.close", fallback: "Close"),
                            systemImage: "xmark",
                            accent: AppColors.accent(for: colorScheme),
                            colorScheme: colorScheme,
                            role: .muted,
                            font: .subheadline.weight(.semibold),
                            cornerRadius: SkydownLayout.denseRadius,
                            verticalPadding: 8,
                            expandToFullWidth: false,
                            action: { showingFullscreenGallery = false }
                        )
                    }
                }
                .toolbarBackground(.hidden, for: .navigationBar)
                .toolbarColorScheme(.dark, for: .navigationBar)
                .navigationBarTitleDisplayMode(.inline)
            }
            .skydownHeroDestination(SkydownHeroSourceID.merchGallery, in: galleryHeroNamespace)
        }
    }

    private var orderButtonTitle: String {
        if authManager.userSession == nil {
            return AppLocalized.text("shop.detail.cta.account_required", fallback: "Account required")
        }
        if !storeIsOpen {
            return AppLocalized.text("shop.detail.cta.store_closed", fallback: "Store paused")
        }
        if !item.available || !item.availableForSale || item.isArchived {
            return AppLocalized.text("shop.detail.cta.unavailable", fallback: "Unavailable")
        }
        if selectedSize.isEmpty {
            return AppLocalized.text("shop.selection.choose_size", fallback: "Größe wählen")
        }
        return AppLocalized.text("shop.cart.add.action.add_to_cart", fallback: "In den Warenkorb")
    }
}

private extension String {
    var trimmedNonEmpty: String? {
        let trimmed = trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}

#Preview {
    let authManager = AuthManager()
    let cartVM = CartViewModel(authManager: authManager)

    NavigationStack {
        let sampleItem = MerchandiseItem(
            id: "1",
            name: "Skydown Shirt",
            price: 29.99,
            description: "Exklusives T-Shirt in limitierter Auflage",
            imageURLs: [],
            available: true
        )
        MerchandiseDetailView(item: sampleItem, storeIsOpen: true)
            .environmentObject(authManager)
            .environmentObject(cartVM)
    }
}

private struct MerchDetailHeroCard: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @State private var availableWidth: CGFloat = ShopCollectionSceneTokens.galleryMaximumHeight
    let colorScheme: ColorScheme
    let itemName: String
    let price: Double?
    let currency: String
    let imageURLs: [String]
    @Binding var selectedImageIndex: Int
    let onOpenFullscreen: () -> Void

    private var galleryHeight: CGFloat {
        if dynamicTypeSize.isAccessibilitySize || verticalSizeClass == .compact {
            return ShopCollectionSceneTokens.galleryMinimumHeight
        }
        return min(ShopCollectionSceneTokens.galleryMaximumHeight,
                   max(ShopCollectionSceneTokens.galleryMinimumHeight,
                       availableWidth * ShopCollectionSceneTokens.galleryWidthScale))
    }

    private var merchHeroGalleryAnimation: Animation {
        reduceMotion ? .linear(duration: 0.01) : .easeInOut(duration: 0.22)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingComfortable) {
            ZStack(alignment: .bottomTrailing) {
                TabView(selection: $selectedImageIndex) {
                    ForEach(Array(imageURLs.enumerated()), id: \.offset) { index, imageURL in
                        MerchDetailHeroImage(
                            imageURL: imageURL,
                            colorScheme: colorScheme
                        )
                        .padding(.horizontal, 18).padding(.top, 14).padding(.bottom, 34)
                        .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(height: galleryHeight)
                .skydownHeroSource(SkydownHeroSourceID.merchGallery)
                .background { MerchSpatialStage(colorScheme: colorScheme, selection: selectedImageIndex) }
                // SKYDOWN Deep: Bühne ohne Haarlinie – das Produktfoto liegt wie ein Print auf weichem Licht.
                .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.elevatedPanelRadius, style: .continuous))

                VStack(spacing: SkydownLayout.stackSpacingMicro) {
                    Button(action: onOpenFullscreen) {
                        Image(systemName: "arrow.up.left.and.arrow.down.right")
                            .font(.caption2.weight(.bold))
                            .foregroundColor(AppColors.text(for: colorScheme))
                            .frame(minWidth: SkydownActionTokens.minimumTarget, minHeight: SkydownActionTokens.minimumTarget)
                            .background(AppColors.cardBackground(for: colorScheme))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .skydownTactileAction()
                    .accessibilityLabel(AppLocalized.text("shop.image.inspect", fallback: "Produktbild ansehen"))
                    .accessibilityIdentifier("shop.merch.fullscreen.open")

                    if imageURLs.count > 1 {
                        Text("\(selectedImageIndex + 1) / \(imageURLs.count)")
                            .font(AppTypography.bodyCaption).monospacedDigit()
                            .foregroundStyle(AppColors.text(for: colorScheme))
                            .padding(8)
                            .background(AppColors.cardBackground(for: colorScheme), in: Capsule())
                    }
                }
                .padding(14)
            }

            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
                // Geschützter Bindestrich: „Full-Zip“ bricht nicht als „Full- / Zip“ um.
                Text(itemName.replacingOccurrences(of: "-", with: "\u{2011}"))
                    .font(AppTypography.cinemaEditorialTitle)
                    .foregroundColor(AppColors.text(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                if let price {
                    Text(price.formatted(.currency(code: currency)))
                        .font(AppTypography.primaryAction)
                        .monospacedDigit()
                        .foregroundColor(AppColors.accent(for: colorScheme))
                } else {
                    Text(AppLocalized.text("shop.detail.price.after_selection", fallback: "Price after choosing a colour and size."))
                        .font(AppTypography.bodyCaption).foregroundColor(AppColors.secondaryText(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { availableWidth = $0 }
        .animation(merchHeroGalleryAnimation, value: selectedImageIndex)
    }
}

private struct MerchDetailHeroImage: View {
    let imageURL: String
    let colorScheme: ColorScheme

    var body: some View {
        Group {
            if let url = merchImageURL(imageURL) {
                AsyncImage(url: url, transaction: Transaction(animation: nil)) { phase in
                    switch phase {
                    case .empty:
                        heroPlaceholder
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius, style: .continuous))
                            .shadow(color: .black.opacity(colorScheme == .dark ? 0.35 : 0.12), radius: 18, y: 10)
                    case .failure:
                        heroPlaceholder
                    @unknown default:
                        heroPlaceholder
                    }
                }
            } else {
                heroPlaceholder
            }
        }
    }

    private var heroPlaceholder: some View {
        RoundedRectangle(cornerRadius: SkydownLayout.elevatedPanelRadius, style: .continuous)
            .fill(AppColors.secondaryBackground(for: colorScheme))
            .overlay {
                Image(systemName: "photo")
                    .font(.title2.weight(.semibold))
                    .foregroundColor(AppColors.secondaryText(for: colorScheme).opacity(0.34))
            }
    }
}

private struct MerchDetailFullscreenGalleryView: View {
    let itemName: String
    let imageURLs: [String]
    @Binding var selectedImageIndex: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TabView(selection: $selectedImageIndex) {
            if imageURLs.isEmpty {
                Text(AppLocalized.text("shop.image.unavailable", fallback: "Produktbild nicht verfügbar"))
                    .foregroundStyle(.white).tag(0)
            }
            ForEach(Array(imageURLs.enumerated()), id: \.offset) { index, imageURL in
                ZStack {
                    Color.black.ignoresSafeArea()
                    MerchGalleryImage(urlString: imageURL, isActive: selectedImageIndex == index)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .tag(index)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .background(Color.black.ignoresSafeArea())
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 0) {
            if imageURLs.count > 1 {
            MerchGalleryNavigation(current: selectedImageIndex, count: imageURLs.count) { target in
                guard imageURLs.indices.contains(target) else { return }
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.2)) { selectedImageIndex = target }
            }
            }
            Text(AppLocalized.text("shop.image.zoom_hint", fallback: "Pinch or double-tap to zoom"))
                .font(.caption).foregroundStyle(.white.opacity(0.75))
                .multilineTextAlignment(.center).padding(.horizontal, 20).padding(.vertical, 8)
                .frame(maxWidth: .infinity).background(Color.black)
            }.frame(maxWidth: .infinity).background(Color.black)
        }
        .onChange(of: imageURLs) { _, images in
            selectedImageIndex = min(max(0, selectedImageIndex), max(0, images.count - 1))
        }
        .navigationTitle(itemName)
        .navigationBarTitleDisplayMode(.inline)
        .skydownNavigationChrome(colorScheme: .dark)
    }
}

private func merchImageURL(_ raw: String) -> URL? {
    let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty, let url = URL(string: trimmed) else { return nil }
    return url
}

private struct MerchGalleryImage: View {
    let urlString: String
    let isActive: Bool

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
                        MerchImageInspector(image: image, isActive: isActive).id(urlString)
                    case .failure:
                        unavailable
                    @unknown default:
                        unavailable
                    }
                }
            } else {
                unavailable
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black)
    }

    private var unavailable: some View {
        VStack(spacing: 12) {
            Image(systemName: "photo").font(.title2).accessibilityHidden(true)
            Text(AppLocalized.text("shop.image.unavailable", fallback: "Produktbild nicht verfügbar"))
                .font(.subheadline).multilineTextAlignment(.center)
        }.foregroundStyle(.white.opacity(0.75)).padding(24)
    }
}

private struct MerchDetailReadinessStrip: View {
    let colorScheme: ColorScheme
    let readinessTitle: String
    let readinessDetail: String
    let accountTitle: String
    let accountDetail: String
    let selectionTitle: String
    let selectionDetail: String

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
            Text(AppLocalized.text("shop.detail.overview.title", fallback: "Overview"))
                .font(.headline)
                .foregroundColor(AppColors.text(for: colorScheme))

            Text(AppLocalized.text("shop.detail.overview.subtitle", fallback: "Selection, account, and availability."))
                .font(.subheadline)
                .foregroundColor(AppColors.secondaryText(for: colorScheme))

            ViewThatFits(in: .horizontal) {
                HStack(spacing: SkydownLayout.stackSpacingCompact) {
                    statusCard(title: readinessTitle, detail: readinessDetail, accent: AppColors.accent(for: colorScheme))
                    statusCard(title: accountTitle, detail: accountDetail, accent: AppColors.accentMystic(for: colorScheme))
                    statusCard(title: selectionTitle, detail: selectionDetail, accent: AppColors.accentHighlight(for: colorScheme))
                }

                VStack(spacing: SkydownLayout.stackSpacingCompact) {
                    statusCard(title: readinessTitle, detail: readinessDetail, accent: AppColors.accent(for: colorScheme))
                    statusCard(title: accountTitle, detail: accountDetail, accent: AppColors.accentMystic(for: colorScheme))
                    statusCard(title: selectionTitle, detail: selectionDetail, accent: AppColors.accentHighlight(for: colorScheme))
                }
            }
        }
    }

    private func statusCard(title: String, detail: String, accent: Color) -> some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
            Text(title)
                .font(.headline.weight(.bold))
                .foregroundColor(AppColors.text(for: colorScheme))
                .lineLimit(2)

            Text(detail)
                .font(.footnote.weight(.medium))
                .foregroundColor(AppColors.secondaryText(for: colorScheme))
                .lineLimit(3)
        }
        .padding(SkydownLayout.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [
                    AppColors.cardBackground(for: colorScheme),
                    accent.opacity(colorScheme == .dark ? 0.18 : 0.10)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .overlay(
            RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius, style: .continuous)
                .stroke(accent.opacity(0.20), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius, style: .continuous))
    }
}

private struct MerchDetailTrustModule: View {
    let colorScheme: ColorScheme
    let availability: String
    let shipping: String
    let support: String

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
            HStack(spacing: SkydownLayout.stackSpacingMicro) {
                Text(AppLocalized.text("shop.detail.trust.title", fallback: "Trust"))
                    .font(.caption2.weight(.bold))
                    .foregroundColor(AppColors.accentHighlight(for: colorScheme))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        Capsule(style: .continuous)
                            .fill(AppColors.accentHighlight(for: colorScheme).opacity(0.12))
                    )
                Text("Kaufklarheit")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(AppColors.text(for: colorScheme))
            }

            trustRow("checkmark.seal.fill", availability)
            trustRow("shippingbox.fill", shipping)
            trustRow("message.fill", support)
        }
        .padding(12)
        .background(AppColors.secondaryBackground(for: colorScheme))
        .overlay(
            RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous)
                .stroke(AppColors.hairline(for: colorScheme), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous))
    }

    private func trustRow(_ icon: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: SkydownLayout.stackSpacingMicro) {
            Image(systemName: icon)
                .font(.caption.weight(.bold))
                .foregroundColor(AppColors.accentHighlight(for: colorScheme))
                .padding(.top, 1)
            Text(text)
                .font(.caption.weight(.medium))
                .foregroundColor(AppColors.secondaryText(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

private struct MerchDetailSectionCard<Content: View>: View {
    let title: String
    let colorScheme: ColorScheme
    @ViewBuilder let content: Content

    var body: some View {
        SkydownSectionCard(title: title, colorScheme: colorScheme) {
            content
        }
    }
}

private struct MerchDetailBadge: View {
    let text: String
    let colorScheme: ColorScheme

    var body: some View {
        SkydownMetaLabel(
            text: text,
            tint: AppColors.accent(for: colorScheme)
        )
    }
}
