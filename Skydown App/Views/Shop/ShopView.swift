//
//  ShopView.swift
//  Skydown App
//
//  Created by Yang D. Nash on 23.07.25.
//

// swiftlint:disable file_length

import SwiftUI

// Home view moved to Views/Home/*.

struct ShopView: View {
    @ObservedObject private var authManager: AuthManager
    @StateObject private var viewModel: MerchandiseViewModel
    private let onOpenLogin: () -> Void
    private let onOpenCart: () -> Void
    private let onOpenProfile: () -> Void
    private let onOpenSettings: () -> Void
    private let onGuestSignIn: (() -> Void)?
    private let onExploreMusic: (() -> Void)?
    @State private var selectedItem: MerchandiseItem?
    @State private var isCatalogAdminPresented = false
    @State private var selectedCollabLaneID = MerchandiseCollabLane.allID
    @State private var piecePage = 0
    @State private var pieceSearch = ""
    @State private var hasCartAcknowledgement = false
    @Environment(\.colorScheme) private var colorScheme

    init(
        authManager: AuthManager,
        onOpenLogin: @escaping () -> Void = {},
        onOpenCart: @escaping () -> Void = {},
        onOpenProfile: @escaping () -> Void = {},
        onOpenSettings: @escaping () -> Void = {},
        onGuestSignIn: (() -> Void)? = nil,
        onExploreMusic: (() -> Void)? = nil,
        merchandiseService: MerchandiseServicing = FirebaseMerchandiseService()
    ) {
        _authManager = ObservedObject(wrappedValue: authManager)
        self.onOpenLogin = onOpenLogin
        self.onOpenCart = onOpenCart
        self.onOpenProfile = onOpenProfile
        self.onOpenSettings = onOpenSettings
        self.onGuestSignIn = onGuestSignIn
        self.onExploreMusic = onExploreMusic
        _viewModel = StateObject(
            wrappedValue: MerchandiseViewModel(
                merchandiseService: merchandiseService,
                authManager: authManager
            )
        )
    }

    private var isAdmin: Bool {
        authManager.userSession?.isPlatformOwner == true
    }

    private var merchCollabLanes: [MerchandiseCollabLane] {
        MerchandiseCollabLane.build(from: viewModel.merchandiseItems)
    }

    private var selectedCollabLane: MerchandiseCollabLane {
        merchCollabLanes.first { $0.id == selectedCollabLaneID }
            ?? merchCollabLanes.first
            ?? MerchandiseCollabLane(
                id: MerchandiseCollabLane.allID,
                title: "All Drops",
                subtitle: "Alle Collabs und Core Pieces.",
                itemCount: viewModel.merchandiseItems.count,
                isCoreLane: false
            )
    }

    private var filteredMerchandiseItems: [MerchandiseItem] {
        let query = pieceSearch.trimmingCharacters(in: .whitespacesAndNewlines)
        return viewModel.merchandiseItems.filter { item in
            (selectedCollabLaneID == MerchandiseCollabLane.allID || item.belongsToLane(id: selectedCollabLaneID)) &&
            (query.isEmpty || [item.name, item.description, item.category, item.sku ?? ""]
                .contains { $0.localizedStandardContains(query) })
        }
    }

    private var piecePageCount: Int { max(1, (filteredMerchandiseItems.count + 5) / 6) }
    private var currentPiecePage: Int { min(max(0, piecePage), piecePageCount - 1) }
    private var visiblePieces: [MerchandiseItem] {
        Array(filteredMerchandiseItems.dropFirst(currentPiecePage * 6).prefix(6))
    }

    private var featuredDropItem: MerchandiseItem? {
        filteredMerchandiseItems.first(where: { $0.featured && $0.available })
        ?? filteredMerchandiseItems.first(where: { $0.available })
        ?? filteredMerchandiseItems.first
    }

    private var editorialPickItems: [MerchandiseItem] {
        let sorted = filteredMerchandiseItems.sorted { lhs, rhs in
            if lhs.featured != rhs.featured {
                return lhs.featured && !rhs.featured
            }
            if lhs.sortOrder != rhs.sortOrder {
                return lhs.sortOrder < rhs.sortOrder
            }
            return lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
        }
        return Array(sorted.prefix(5))
    }

    private func shopLaneTitle(_ lane: MerchandiseCollabLane) -> String {
        if lane.id == MerchandiseCollabLane.allID {
            return AppLocalized.text("shop.lane.all_drops_title", fallback: "Alle Artikel")
        }
        return lane.title
    }

    var body: some View {
        NavigationStack {
            GeometryReader { proxy in
                let layout = SkydownResponsiveLayout(availableWidth: proxy.size.width)
                let contentWidth = min(
                    layout.contentMaxWidth,
                    max(proxy.size.width - (layout.horizontalPadding * 2), 0)
                )
                let laneSignature = merchCollabLanes.map(\.id).joined(separator: "|")

                Group {
                    if viewModel.isLoading && viewModel.merchandiseItems.isEmpty {
                        SkydownStatePanel(
                            title: AppLocalized.text("shop.loading", fallback: "Shop wird geöffnet…"),
                            message: "Kollektionen, Bilder und verfügbare Optionen werden geladen. Es wird noch nichts bestellt.",
                            colorScheme: colorScheme,
                            isLoading: true
                        )
                        .padding(.horizontal, layout.horizontalPadding)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else if viewModel.merchandiseItems.isEmpty && viewModel.errorMessage == nil && !viewModel.isSyncingCatalog {
                        ScrollView {
                            VStack(spacing: layout.sectionSpacing) {
                            ShopCollectionWaitingView(
                                colorScheme: colorScheme,
                                onExploreMusic: onExploreMusic
                            )
                            if isAdmin {
                                ShopAdminControlsPanel(
                                    colorScheme: colorScheme,
                                    isUpdatingStoreState: viewModel.isUpdatingStoreState,
                                    isStoreOpen: viewModel.isStoreOpen,
                                    isSyncingCatalog: viewModel.isSyncingCatalog,
                                    onToggleStore: { Task { await viewModel.toggleStoreOpen() } },
                                    onRefreshCatalog: { viewModel.fetchData() },
                                    onApproveCosts: { Task { await viewModel.confirmLaunchCostReview() } },
                                    onManageCatalog: { isCatalogAdminPresented = true }
                                )
                            }
                            }
                            .frame(maxWidth: contentWidth)
                            .padding(.horizontal, layout.horizontalPadding)
                            .padding(.vertical, SkydownLayout.screenTopPadding)
                            .frame(maxWidth: .infinity)
                        }
                        .refreshable { viewModel.fetchData() }
                    } else {
                        ScrollView {
                            VStack(alignment: .leading, spacing: layout.sectionSpacing) {
                                if viewModel.isLoading || viewModel.isSyncingCatalog {
                                    SkydownStatePanel(
                                        title: "Kollektion wird aktualisiert",
                                        message: "Du kannst die bereits geladenen Pieces weiter ansehen. Preise und Verfügbarkeit werden beim Kauf erneut geprüft.",
                                        colorScheme: colorScheme, isLoading: true
                                    )
                                }
                                if hasCartAcknowledgement {
                                    SkydownStatePanel(
                                        title: "Auswahl zum Warenkorb hinzugefügt",
                                        message: "Das war noch keine Bestellung oder Zahlung. Prüfe deine Auswahl im Warenkorb, bevor du zur Kasse gehst.",
                                        colorScheme: colorScheme, systemImage: "bag.badge.checkmark",
                                        actionTitle: "Warenkorb ansehen", action: onOpenCart,
                                        secondaryActionTitle: "Ausblenden", secondaryAction: { hasCartAcknowledgement = false },
                                        tone: .success
                                    )
                                }
                                if let errorMessage = viewModel.errorMessage {
                                    SkydownStatePanel(
                                        title: viewModel.merchandiseItems.isEmpty ? "Shop konnte nicht geladen werden" : "Aktualisierung nicht möglich",
                                        message: (viewModel.merchandiseItems.isEmpty ? "Prüfe deine Verbindung und versuche es erneut." : "Die angezeigte Auswahl kann älter sein. Lade sie vor dem Kauf erneut.") + "\n\n" + errorMessage,
                                        colorScheme: colorScheme, systemImage: "exclamationmark.triangle",
                                        actionTitle: "Erneut laden", action: { viewModel.fetchData() },
                                        secondaryActionTitle: authManager.userSession == nil ? "Optional anmelden" : nil,
                                        secondaryAction: authManager.userSession == nil ? onOpenLogin : nil,
                                        tone: .error
                                    )
                                }
                                ShopCollectionIntro(colorScheme: colorScheme)

                                if !filteredMerchandiseItems.isEmpty && pieceSearch.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                    ShopMerchOpeningBlock(
                                        showFeatured: featuredDropItem != nil || !editorialPickItems.isEmpty,
                                        colorScheme: colorScheme,
                                        featuredItem: featuredDropItem,
                                        editorialPicks: editorialPickItems,
                                        onOpenItem: { selectedItem = $0 }
                                    )
                                }

                                if !viewModel.isStoreOpen {
                                    ShopInfoCard(
                                        colorScheme: colorScheme,
                                        title: "Kollektion entdecken",
                                        message: "Farben, Größen und Produktbilder kannst du bereits ansehen. Bestellungen sind momentan pausiert."
                                    )
                                }

                                ShopWelcomeQuickEntryCard(
                                    colorScheme: colorScheme,
                                    lanes: merchCollabLanes,
                                    selectedLaneID: selectedCollabLaneID
                                ) { lane in
                                    selectedCollabLaneID = lane.id
                                }

                                if !filteredMerchandiseItems.isEmpty {
                                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingSnug) {
                                        Text(AppLocalized.text("shop.section.pieces", fallback: "Artikel"))
                                            .font(.caption.weight(.semibold))
                                            .foregroundColor(AppColors.secondaryText(for: colorScheme))
                                            .padding(.top, 2)

                                        LazyVStack(alignment: .leading, spacing: SkydownLayout.stackSpacingSnug) {
                                            ForEach(Array(visiblePieces.enumerated()), id: \.element.id) { index, item in
                                                MerchandiseRowView(
                                                    item: item,
                                                    environmentColorScheme: colorScheme,
                                                    shelfSpotlight: index < 2,
                                                    shelfSettled: index > 2
                                                ) {
                                                    selectedItem = $0
                                                }
                                                .padding(.top, index == 2 ? 8 : 0)
                                            }
                                        }
                                        if piecePageCount > 1 {
                                            SkydownPageControls(page: $piecePage, pageCount: piecePageCount)
                                        }
                                    }
                                } else if !viewModel.merchandiseItems.isEmpty {
                                    SkydownStatePanel(
                                        title: AppLocalized.text("shop.search.empty", fallback: "No matching pieces"),
                                        message: AppLocalized.text("shop.search.empty_hint", fallback: "Try a different name or choose another collection."),
                                        colorScheme: colorScheme, systemImage: "magnifyingglass",
                                        actionTitle: pieceSearch.isEmpty ? nil : AppLocalized.text("common.clear_search", fallback: "Clear search"),
                                        action: pieceSearch.isEmpty ? nil : { pieceSearch = "" }
                                    )
                                }

                                if isAdmin {
                                    ShopAdminControlsPanel(
                                        colorScheme: colorScheme,
                                        isUpdatingStoreState: viewModel.isUpdatingStoreState,
                                        isStoreOpen: viewModel.isStoreOpen,
                                        isSyncingCatalog: viewModel.isSyncingCatalog,
                                        onToggleStore: {
                                            Task { await viewModel.toggleStoreOpen() }
                                        },
                                        onRefreshCatalog: {
                                            viewModel.fetchData()
                                        },
                                        onApproveCosts: { Task { await viewModel.confirmLaunchCostReview() } },
                                        onManageCatalog: { isCatalogAdminPresented = true }
                                    )
                                }

                                if viewModel.merchandiseItems.isEmpty, viewModel.errorMessage == nil {
                                    ShopInfoCard(
                                        colorScheme: colorScheme,
                                        title: viewModel.isSyncingCatalog
                                            ? AppLocalized.text("shop.empty.title.loading", fallback: "Regal wird geladen")
                                            : AppLocalized.text("shop.empty.title.idle", fallback: "Das Regal ist aktuell leer"),
                                        message: isAdmin
                                            ? (viewModel.isSyncingCatalog
                                                ? AppLocalized.text("shop.empty.body.loading.admin", fallback: "Katalog wird aktualisiert.")
                                                : AppLocalized.text("shop.empty.body.idle.guest", fallback: "Sobald neue Artikel live sind, erscheinen sie hier."))
                                            : (viewModel.isSyncingCatalog
                                                ? AppLocalized.text("shop.empty.body.loading.guest", fallback: "Produkte werden geladen.")
                                                : AppLocalized.text("shop.empty.body.idle.guest", fallback: "Sobald neue Artikel live sind, erscheinen sie hier."))
                                    )
                                }
                            }
                            .frame(maxWidth: contentWidth, alignment: .leading)
                            .padding(.horizontal, layout.horizontalPadding)
                            .padding(.top, SkydownLayout.screenTopPadding)
                            .padding(.bottom, SkydownLayout.screenBottomPadding)
                            .frame(maxWidth: .infinity, alignment: .top)
                        }
                        .accessibilityIdentifier("shop.root")
                        .scrollIndicators(.hidden)
                        .refreshable {
                            viewModel.fetchData()
                        }
                    }
                }
                .background(
                    AppColors.screenGradient(
                        for: colorScheme,
                        secondaryAccent: AppColors.accentMystic(for: colorScheme)
                    )
                    .overlay {
                        SkydownAtmosphereBackdrop(colorScheme: colorScheme, world: .shop)
                    }
                    .ignoresSafeArea()
                )
                .navigationBarTitleDisplayMode(.inline)
                .skydownNavigationChrome(colorScheme: colorScheme)
                .toolbar {
                    ToolbarItem(placement: .principal) {
                        VStack(spacing: SkydownLayout.stackSpacingSingle) {
                            Text("Shop")
                                .font(.headline)
                            Text(AppLocalized.text("shop.topbar.subtitle", fallback: "Kuratiert: Drops & Kollektionen"))
                                .font(.caption2)
                                .foregroundColor(AppColors.secondaryText(for: colorScheme))
                        }
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        HStack(spacing: SkydownLayout.stackSpacingPill) {
                            AppSessionToolbarActions(
                                onOpenCart: onOpenCart,
                                onOpenProfile: onOpenProfile,
                                onOpenSettings: onOpenSettings,
                                onGuestSignIn: onGuestSignIn
                            )
                        }
                    }
                }
                .task {
                    if viewModel.merchandiseItems.isEmpty {
                        viewModel.fetchData()
                    }
                }
                .onChange(of: laneSignature) { _, _ in
                    piecePage = 0
                    if !merchCollabLanes.contains(where: { $0.id == selectedCollabLaneID }) {
                        selectedCollabLaneID = MerchandiseCollabLane.allID
                    }
                }
                .onChange(of: selectedCollabLaneID) { _, _ in piecePage = 0 }
                .onChange(of: pieceSearch) { _, _ in piecePage = 0 }
                .onChange(of: viewModel.merchandiseItems.map(\.id)) { _, _ in piecePage = 0 }
                .onChange(of: authManager.currentSessionIdentity) { _, _ in hasCartAcknowledgement = false }
                .sheet(item: $selectedItem) { item in
                    NavigationStack {
                        ShopProductDetailDestination(
                            selectedItem: item,
                            viewModel: viewModel,
                            onOpenCart: onOpenCart,
                            onAddedToCart: { hasCartAcknowledgement = true }
                        )
                            .background(AppColors.primaryBackground(for: colorScheme))
                    }
                }
                .sheet(isPresented: $isCatalogAdminPresented, onDismiss: { viewModel.fetchData() }) {
                    MerchCatalogAdminView()
                }
            }
            .searchable(text: $pieceSearch, prompt: AppLocalized.text("shop.search.prompt", fallback: "Find a piece"))
        }
        .accessibilityIdentifier("shop.screen")
        .fancyToast(
            isPresented: $viewModel.showToast,
            message: viewModel.toastMessage,
            style: viewModel.toastStyle
        )
    }
}

// Home components moved to Views/Home/*.

private struct ShopClosedScreen: View {
    let colorScheme: ColorScheme

    var body: some View {
        VStack(spacing: SkydownLayout.stackSpacingComfortable) {
            Spacer(minLength: SkydownLayout.screenTopPadding)

            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                AppColors.accentMystic(for: colorScheme).opacity(0.34),
                                AppColors.accent(for: colorScheme).opacity(0.12),
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 112, height: 112)

                Circle()
                    .stroke(AppColors.accent(for: colorScheme).opacity(0.24), lineWidth: 1)
                    .frame(width: 112, height: 112)

                Image(systemName: "storefront.fill")
                    .font(.system(size: 38, weight: .semibold))
                    .foregroundColor(AppColors.accentHighlight(for: colorScheme))
            }

            VStack(spacing: SkydownLayout.stackSpacingMicro) {
                Text(AppLocalized.text("shop.closed.eyebrow", fallback: "22KYDWN STORE"))
                    .font(.caption.weight(.bold))
                    .tracking(1.8)
                    .foregroundColor(AppColors.accent(for: colorScheme))

                Text(AppLocalized.text("shop.closed.title", fallback: "Momentan geschlossen"))
                    .font(.largeTitle.weight(.bold))
                    .multilineTextAlignment(.center)
                    .foregroundColor(AppColors.text(for: colorScheme))

                Text(AppLocalized.text(
                    "shop.closed.body",
                    fallback: "Wir bereiten den naechsten Drop vor und sind demnaechst wieder fuer euch da."
                ))
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
                    .frame(maxWidth: 460)
            }

            Text(AppLocalized.text("shop.closed.status", fallback: "BALD WIEDER GEOEFFNET"))
                .font(.caption2.weight(.bold))
                .tracking(1.2)
                .foregroundColor(AppColors.accentHighlight(for: colorScheme))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(
                    Capsule(style: .continuous)
                        .fill(AppColors.accentHighlight(for: colorScheme).opacity(0.12))
                )
                .overlay(
                    Capsule(style: .continuous)
                        .stroke(AppColors.accentHighlight(for: colorScheme).opacity(0.18), lineWidth: 1)
                )

            Spacer(minLength: SkydownLayout.screenBottomPadding)
        }
        .padding(.horizontal, SkydownLayout.cardPadding)
        .padding(.vertical, SkydownLayout.cardPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// Remaining Home media components moved to Views/Home/HomeMediaCluster.swift.

private struct ShopCollectionIntro: View {
    let colorScheme: ColorScheme
    @ObservedObject private var screenHeaderSettingsStore = ScreenHeaderSettingsStore.shared

    var body: some View {
        ShopCollectionOpeningHeader(
            colorScheme: colorScheme,
            eyebrow: screenHeaderSettingsStore.settings.resolvedShopEyebrow ?? "SKYDOWN / PIECES",
            title: screenHeaderSettingsStore.settings.resolvedShopTitle
                ?? AppLocalized.text("shop.scene.title", fallback: "Dein nächstes Piece."),
            subtitle: screenHeaderSettingsStore.settings.resolvedShopSubtitle
                ?? AppLocalized.text("shop.scene.subtitle", fallback: "Eigene Designs. Deine Auswahl."),
            detail: screenHeaderSettingsStore.settings.resolvedShopDetail,
            backgroundImageURL: screenHeaderSettingsStore.settings.resolvedShopImageURL
        )
    }
}

private struct ShopWelcomeQuickEntryCard: View {
    let colorScheme: ColorScheme
    let lanes: [MerchandiseCollabLane]
    let selectedLaneID: String
    let onOpenLane: (MerchandiseCollabLane) -> Void

    private func title(_ lane: MerchandiseCollabLane) -> String {
        lane.id == MerchandiseCollabLane.allID
            ? AppLocalized.text("shop.lane.all_drops_title", fallback: "Alle Artikel") : lane.title
    }

    var body: some View {
        if lanes.count > 1, let selected = lanes.first(where: { $0.id == selectedLaneID }) ?? lanes.first {
            Menu {
                ForEach(lanes, id: \.id) { lane in
                    Button { onOpenLane(lane) } label: {
                        if lane.id == selectedLaneID { Label(title(lane), systemImage: "checkmark") }
                        else { Text(title(lane)) }
                    }
                }
            } label: {
                HStack(spacing: SkydownLayout.stackSpacingCompact) {
                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingHairline) {
                        Text(AppLocalized.text("shop.scene.collections", fallback: "Kollektion wählen"))
                            .font(AppTypography.bodyCaption)
                            .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                        Text(title(selected))
                            .font(AppTypography.listTitle)
                            .foregroundStyle(AppColors.text(for: colorScheme))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 8)
                    Image(systemName: "chevron.down")
                        .foregroundStyle(AppColors.accentHighlight(for: colorScheme)).accessibilityHidden(true)
                }
                .frame(minHeight: SkydownActionTokens.minimumTarget).contentShape(Rectangle())
            }
            .accessibilityLabel(AppLocalized.text("shop.scene.collections", fallback: "Kollektion wählen"))
            .accessibilityValue(title(selected))
            .accessibilityIdentifier("shop.collection.select")
        }
    }
}

private struct ShopCollectionLanePage: View {
    let lane: MerchandiseCollabLane
    let allItems: [MerchandiseItem]
    let colorScheme: ColorScheme
    let onOpenItem: (MerchandiseItem) -> Void
    let onDismiss: () -> Void

    private var laneItems: [MerchandiseItem] {
        if lane.id == MerchandiseCollabLane.allID {
            return allItems
        }
        return allItems.filter { $0.belongsToLane(id: lane.id) }
    }

    private var laneTitle: String {
        if lane.id == MerchandiseCollabLane.allID {
            return AppLocalized.text("shop.lane.all_drops_title", fallback: "Alle Artikel")
        }
        return lane.title
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
                    ShopInfoCard(
                        colorScheme: colorScheme,
                        title: laneTitle,
                        message: lane.subtitle
                    )
                    if laneItems.isEmpty {
                        ShopInfoCard(
                            colorScheme: colorScheme,
                            title: AppLocalized.text("shop.filter.empty.title", fallback: "Nichts in dieser Ansicht"),
                            message: AppLocalized.text("shop.filter.empty.body", fallback: "Aktuell ist in dieser Kollektion kein sichtbares Produkt vorhanden.")
                        )
                    } else {
                        LazyVStack(alignment: .leading, spacing: SkydownLayout.stackSpacingSnug) {
                            ForEach(0..<laneItems.count, id: \.self) { index in
                                let item = laneItems[index]
                                MerchandiseRowView(
                                    item: item,
                                    environmentColorScheme: colorScheme,
                                    shelfSpotlight: index < 2,
                                    shelfSettled: index > 2
                                ) {
                                    onOpenItem($0)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, SkydownLayout.cardPadding)
                .padding(.vertical, SkydownLayout.cardPadding)
            }
            .background(
                AppColors.screenGradient(for: colorScheme, secondaryAccent: AppColors.accentMystic(for: colorScheme))
                    .overlay {
                        SkydownAtmosphereBackdrop(colorScheme: colorScheme, world: .shop)
                    }
                    .ignoresSafeArea()
            )
            .navigationTitle(laneTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    SkydownBrandActionButton(
                        title: AppLocalized.text("common.back", fallback: "Zurueck"),
                        accent: AppColors.accent(for: colorScheme),
                        colorScheme: colorScheme,
                        role: .muted,
                        font: .subheadline.weight(.semibold),
                        cornerRadius: SkydownLayout.denseRadius,
                        verticalPadding: 8,
                        expandToFullWidth: false,
                        action: onDismiss
                    )
                }
            }
        }
    }
}


private struct ShopAdminControlsPanel: View {
    let colorScheme: ColorScheme
    let isUpdatingStoreState: Bool
    let isStoreOpen: Bool
    let isSyncingCatalog: Bool
    let onToggleStore: () -> Void
    let onRefreshCatalog: () -> Void
    let onApproveCosts: () -> Void
    let onManageCatalog: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
            HStack(alignment: .top, spacing: SkydownLayout.stackSpacingMicro) {
                Image(systemName: "arrow.triangle.2.circlepath")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(AppColors.accent(for: colorScheme))
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingTick) {
                    Text(AppLocalized.text("shop.admin.title", fallback: "Store-Steuerung"))
                        .font(AppTypography.sectionHeadline)
                        .foregroundColor(AppColors.text(for: colorScheme))
                    Text(AppLocalized.text("shop.admin.subtitle", fallback: "Store-Status und Aktualisierung."))
                        .font(AppTypography.bodyCaption)
                        .foregroundColor(AppColors.secondaryText(for: colorScheme))
                }
                Spacer(minLength: 0)
                Text(AppLocalized.text("shop.admin.tag", fallback: "ADMIN"))
                    .font(.caption2.weight(.bold))
                    .foregroundColor(AppColors.accentHighlight(for: colorScheme))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        Capsule(style: .continuous)
                            .fill(AppColors.accentHighlight(for: colorScheme).opacity(0.12))
                    )
            }

            MerchStoreApprovalSection(onConfirm: onApproveCosts)
                .disabled(isUpdatingStoreState)
            VStack(spacing: SkydownLayout.stackSpacingPill) {
                HomeActionButton(
                    title: "Pieces & Kategorien",
                    subtitle: "Preise, Kosten, Varianten, Bestand und Sichtbarkeit pflegen.",
                    icon: "square.grid.2x2.fill",
                    colorScheme: colorScheme,
                    brand: .neutral,
                    isPrimary: true
                ) { onManageCatalog() }

                VStack(spacing: SkydownLayout.stackSpacingPill) {
                HomeActionButton(
                    title: isUpdatingStoreState
                        ? AppLocalized.text("shop.admin.store.updating", fallback: "Store wird aktualisiert…")
                        : (isStoreOpen
                            ? AppLocalized.text("shop.admin.store.close", fallback: "Store schliessen")
                            : AppLocalized.text("shop.admin.store.open", fallback: "Store oeffnen")),
                    subtitle: isStoreOpen
                        ? AppLocalized.text("shop.admin.store.close.hint", fallback: "Bestellungen pausieren.")
                        : AppLocalized.text("shop.admin.store.open.hint", fallback: "Bestellungen aktivieren."),
                    icon: isStoreOpen ? "pause.fill" : "play.fill",
                    colorScheme: colorScheme,
                    brand: .neutral,
                    isPrimary: true
                ) { onToggleStore() }
                .disabled(isUpdatingStoreState)

                HomeActionButton(
                    title: isSyncingCatalog
                        ? AppLocalized.text("shop.admin.catalog.loading", fallback: "Katalog wird geladen…")
                        : AppLocalized.text("shop.admin.catalog.refresh", fallback: "Katalog aktualisieren"),
                    subtitle: AppLocalized.text("shop.admin.catalog.hint", fallback: "Eigenen Firebase-Katalog neu laden."),
                    icon: "arrow.triangle.2.circlepath",
                    colorScheme: colorScheme,
                    brand: .neutral,
                    isPrimary: false
                ) { onRefreshCatalog() }
                .disabled(isSyncingCatalog)
                }
            }
        }
        .padding(14)
        .skydownPanelSurface(colorScheme: colorScheme, accent: AppColors.accent(for: colorScheme))
    }
}

private struct ShopMerchOpeningBlock: View {
    let showFeatured: Bool
    let colorScheme: ColorScheme
    let featuredItem: MerchandiseItem?
    let editorialPicks: [MerchandiseItem]
    let onOpenItem: (MerchandiseItem) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingSection) {
            if showFeatured {
                ShopLandingCuratedModule(
                    colorScheme: colorScheme,
                    featuredItem: featuredItem,
                    editorialPicks: editorialPicks,
                    onOpenItem: onOpenItem
                )
            }
        }
        .padding(.vertical, 4)
    }
}


private struct ShopInfoCard: View {
    @Environment(\.accessibilityReduceMotion) private var accessibilityReduceMotion
    let colorScheme: ColorScheme
    let title: String
    let message: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
            HStack(spacing: SkydownLayout.stackSpacingMicro) {
                Image(systemName: "info.circle.fill")
                    .font(.caption.weight(.bold))
                    .foregroundColor(AppColors.accent(for: colorScheme))
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(AppColors.text(for: colorScheme))
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 0)
                Text(AppLocalized.text("shop.info.badge", fallback: "Info"))
                    .font(.caption2.weight(.bold))
                    .foregroundColor(AppColors.accent(for: colorScheme))
                    .padding(.horizontal, 7)
                    .padding(.vertical, 4)
                    .background(
                        Capsule(style: .continuous)
                            .fill(AppColors.accent(for: colorScheme).opacity(0.11))
                    )
            }

            Text(message)
                .font(.body)
                .foregroundColor(AppColors.secondaryText(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)

            if let actionTitle, let action {
                HStack {
                    Spacer(minLength: 0)
                    Button(action: action) {
                        HStack(spacing: SkydownLayout.stackSpacingDense) {
                            Image(systemName: "arrow.right.circle.fill")
                                .font(.caption2.weight(.bold))
                            Text(actionTitle)
                                .font(.caption.weight(.bold))
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 7)
                        .frame(minHeight: SkydownLayout.minimumTouchTarget)
                        .foregroundColor(AppColors.accent(for: colorScheme))
                        .background(
                            Capsule(style: .continuous)
                                .fill(AppColors.accent(for: colorScheme).opacity(colorScheme == .dark ? 0.16 : 0.11))
                        )
                        .overlay(
                            Capsule(style: .continuous)
                                .stroke(AppColors.accent(for: colorScheme).opacity(0.22), lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                    .skydownInteractiveFeedback()
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(AppColors.secondaryBackground(for: colorScheme))
        .overlay(
            RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous)
                .stroke(AppColors.accent(for: colorScheme).opacity(0.085), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous))
        .transition(
            accessibilityReduceMotion
                ? .opacity
                : .opacity.combined(with: .move(edge: .top))
        )
        .animation(
            SkydownMotion.preferredStatusTransition(accessibilityReduceMotion: accessibilityReduceMotion),
            value: message
        )
    }
}


#Preview {
    let services = AppServices()

    ShopView(
        authManager: services.authManager,
        merchandiseService: services.merchandiseService
    )
}
