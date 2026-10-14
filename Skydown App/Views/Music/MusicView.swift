//
//  MusicView.swift
//  Skydown App
//
//  Created by Yang D. Nash on 23.07.25.
//

import SwiftUI

enum MusicExperienceBrand {
    case skydown
    case zweizwei

    var navigationTitle: String {
        switch self {
        case .skydown:
            return "Music"
        case .zweizwei:
            return "Music"
        }
    }

    var heroTitle: String {
        navigationTitle
    }

    var heroSubtitle: String {
        switch self {
        case .skydown:
            return "Katalog · Spotify"
        case .zweizwei:
            return "Releases · Tracks · Studio"
        }
    }

    var artists: [String] {
        switch self {
        case .skydown:
            return zweizweiCanonicalArtists
        case .zweizwei:
            return zweizweiCanonicalArtists
        }
    }

    var fallbackArtistName: String {
        switch self {
        case .skydown:
            return "Skydown"
        case .zweizwei:
            return "22"
        }
    }

    var workflowTitle: String? {
        switch self {
        case .skydown:
            return nil
        case .zweizwei:
            return "Studio Services"
        }
    }

    var workflowSubtitle: String? {
        switch self {
        case .skydown:
            return nil
        case .zweizwei:
            return "Record · Mix · Master"
        }
    }

    var showsArtistPages: Bool {
        switch self {
        case .skydown:
            return false
        case .zweizwei:
            return true
        }
    }

    var artistPageBrand: ArtistPageBrand {
        switch self {
        case .skydown:
            return .skydown
        case .zweizwei:
            return .zweizwei
        }
    }
}

struct MusicView: View {
    @StateObject private var viewModel = MusicViewModel()
    @ObservedObject private var artistPagesStore = ArtistPagesStore.shared
    @ObservedObject private var screenHeaderSettingsStore = ScreenHeaderSettingsStore.shared
    @State private var selectedArtist: String
    @State private var artistSearch = ""
    @State private var sheetPresentation = SkydownQueuedPresentation<MusicPresentedSheet>()
    @State private var stageMotionTrigger = 0
    @State private var listMotionRevealed = false
    @EnvironmentObject private var services: AppServices
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.openURL) private var openURL
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let brand: MusicExperienceBrand
    let onBack: (() -> Void)?
    let onOpenCart: (() -> Void)?
    let onOpenProfile: (() -> Void)?
    let onOpenSettings: (() -> Void)?
    let onGuestSignIn: (() -> Void)?
    let onArtistContextChange: ((String) -> Void)?

    init(
        brand: MusicExperienceBrand = .skydown,
        initialArtist: String? = nil,
        onBack: (() -> Void)? = nil,
        onArtistContextChange: ((String) -> Void)? = nil,
        onOpenCart: (() -> Void)? = nil,
        onOpenProfile: (() -> Void)? = nil,
        onOpenSettings: (() -> Void)? = nil,
        onGuestSignIn: (() -> Void)? = nil
    ) {
        self.brand = brand
        self.onBack = onBack
        self.onArtistContextChange = onArtistContextChange
        self.onOpenCart = onOpenCart
        self.onOpenProfile = onOpenProfile
        self.onOpenSettings = onOpenSettings
        self.onGuestSignIn = onGuestSignIn
        let resolvedInitialArtist = initialArtist.flatMap { requestedArtist in
            brand.artists.first { musicArtistKey($0) == musicArtistKey(requestedArtist) }
        } ?? brand.artists.first ?? "Yang D. Nash"
        _selectedArtist = State(initialValue: resolvedInitialArtist)
    }

    private var artists: [String] {
        let liveArtists = artistPagesStore.pages(for: brand.artistPageBrand)
            .map { $0.artistName.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        var uniqueLiveArtists: [String] = []
        for artist in liveArtists where !uniqueLiveArtists.contains(artist) {
            uniqueLiveArtists.append(artist)
        }
        return mergeZweizweiArtists(uniqueLiveArtists.isEmpty ? brand.artists : uniqueLiveArtists)
    }

    var body: some View {
        GeometryReader { proxy in
            let layout = SkydownResponsiveLayout(availableWidth: proxy.size.width)
            let contentWidth = min(
                layout.contentMaxWidth,
                max(proxy.size.width - (layout.horizontalPadding * 2), 0)
            )

            NavigationStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingSection) {
                        if artistSearch.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            catalogHeroBanner
                        }
                        artistsCard
                    }
                    .frame(maxWidth: contentWidth, alignment: .leading)
                    .padding(.horizontal, layout.horizontalPadding)
                    .padding(.top, SkydownLayout.screenTopPadding)
                    .padding(.bottom, SkydownLayout.screenBottomPadding + 24)
                    .frame(maxWidth: .infinity)
                    .skydownSceneMotion(trigger: stageMotionTrigger, axis: .vertical, travel: 20, blurRadius: 3.2)
                    .skydownSelectionFeedback(trigger: selectedArtist)
                }
                .accessibilityIdentifier("music.catalog.root")
                .scrollIndicators(.hidden)
                .searchable(text: $artistSearch, prompt: AppLocalized.text("music.search.artists", fallback: "Künstler suchen"))
                .background(musicBackground)
                .navigationTitle(brand.navigationTitle)
                .navigationBarTitleDisplayMode(.inline)
                .skydownNavigationChrome(colorScheme: colorScheme)
                .toolbar {
                    if let onBack {
                        ToolbarItem(placement: .topBarLeading) {
                            Button(action: onBack) {
                                Image(systemName: "chevron.backward")
                                    .frame(minWidth: SkydownLayout.minimumTouchTarget,
                                           minHeight: SkydownLayout.minimumTouchTarget)
                            }
                            .accessibilityLabel(AppLocalized.text("common.back", fallback: "Zurück"))
                            .accessibilityIdentifier("music.catalog.back")
                            .skydownInteractiveFeedback()
                        }
                    }

                    if let onOpenSettings {
                        ToolbarItem(placement: .topBarTrailing) {
                            AppSessionToolbarActions(
                                onOpenCart: onOpenCart,
                                onOpenProfile: onOpenProfile,
                                onOpenSettings: onOpenSettings,
                                onGuestSignIn: onGuestSignIn
                            )
                        }
                    } else if viewModel.isSpotifyConnected {
                        ToolbarItem(placement: .topBarTrailing) {
                            SkydownBrandActionButton(
                                title: "",
                                systemImage: "rectangle.portrait.and.arrow.right",
                                accent: AppColors.error(for: colorScheme),
                                colorScheme: colorScheme,
                                role: .muted,
                                font: .subheadline.weight(.bold),
                                cornerRadius: SkydownLayout.denseRadius,
                                verticalPadding: 8,
                                expandToFullWidth: false,
                                action: { viewModel.disconnectSpotify() }
                            )
                            .accessibilityLabel(AppLocalized.text("music.spotify.disconnect", fallback: "Disconnect Spotify"))
                        }
                    }
                }
                .onChange(of: selectedArtist) { _, newArtist in
                    onArtistContextChange?(newArtist)
                }
                .onChange(of: artists) { _, updatedArtists in
                    guard !updatedArtists.isEmpty, !updatedArtists.contains(selectedArtist) else { return }
                    selectedArtist = updatedArtists[0]
                }
                .onAppear {
                    stageMotionTrigger += 1
                    if reduceMotion {
                        listMotionRevealed = true
                    } else {
                        withAnimation(SkydownMotion.contentReveal) {
                            listMotionRevealed = true
                        }
                    }
                }
            }
        }
        .fancyToast(
            isPresented: $viewModel.showToast,
            message: viewModel.toastMessage,
            style: viewModel.toastStyle
        )
        .sheet(item: activePresentedSheetBinding) { sheet in
            switch sheet {
            case .artistPage:
                ArtistPageView(
                    authManager: services.authManager,
                    store: artistPagesStore,
                    brand: brand.artistPageBrand,
                    artistName: selectedArtist
                )
            }
        }
    }

    private var activePresentedSheetBinding: Binding<MusicPresentedSheet?> {
        Binding(
            get: { sheetPresentation.activeItem },
            set: { sheetPresentation.updatePresentedItem($0) }
        )
    }

    private func presentSheet(_ sheet: MusicPresentedSheet) {
        sheetPresentation.request(sheet)
    }

    private var musicBackground: some View {
        AppColors.screenGradient(
            for: colorScheme,
            secondaryAccent: AppColors.spotify(for: colorScheme)
        )
        .overlay {
            SkydownAtmosphereBackdrop(colorScheme: colorScheme)
        }
        .ignoresSafeArea()
    }

    private func musicCardBackground(
        accent: Color,
        secondaryAccent: Color? = nil,
        cornerRadius: CGFloat = SkydownLayout.cardCornerRadius
    ) -> some View {
        let secondary = secondaryAccent ?? AppColors.accentHighlight(for: colorScheme)

        return RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [
                        AppColors.cardBackground(for: colorScheme).opacity(colorScheme == .dark ? 0.985 : 0.995),
                        AppColors.secondaryBackground(for: colorScheme).opacity(colorScheme == .dark ? 0.76 : 0.68),
                        accent.opacity(colorScheme == .dark ? 0.12 : 0.07),
                        secondary.opacity(colorScheme == .dark ? 0.08 : 0.05)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(colorScheme == .dark ? 0.06 : 0.14),
                                Color.clear
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottom
                        )
                    )
                    .blendMode(.screen)
            }
    }

    private func musicCardStroke(
        accent: Color,
        secondaryAccent: Color? = nil,
        cornerRadius: CGFloat = SkydownLayout.cardCornerRadius
    ) -> some View {
        let secondary = secondaryAccent ?? AppColors.accentHighlight(for: colorScheme)

        return RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .stroke(
                LinearGradient(
                    colors: [
                        accent.opacity(colorScheme == .dark ? 0.20 : 0.14),
                        secondary.opacity(colorScheme == .dark ? 0.14 : 0.10),
                        Color.white.opacity(colorScheme == .dark ? 0.06 : 0.12)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: 1
            )
    }

    @ViewBuilder
    private var catalogHeroBanner: some View {
        let resolvedEyebrow = screenHeaderSettingsStore.settings.resolvedMusicHubEyebrow ?? "22kydwn"
        let resolvedTitle = screenHeaderSettingsStore.settings.resolvedMusicHubTitle ?? brand.navigationTitle
        let resolvedSubtitle = screenHeaderSettingsStore.settings.resolvedMusicHubSubtitle
            ?? AppLocalized.text("music.hero.subtitle", fallback: "Ein Hub · drei Wege.")
        let resolvedDetail = screenHeaderSettingsStore.settings.resolvedMusicHubDetail
            ?? AppLocalized.text("music.hero.detail", fallback: "Katalog, Releases, Studio.")
        Group {
            BrandHeroSurface(
                colorScheme: colorScheme,
                eyebrow: resolvedEyebrow,
                title: resolvedTitle,
                subtitle: resolvedSubtitle,
                detail: resolvedDetail,
                backgroundImageURL: screenHeaderSettingsStore.settings.resolvedMusicHubImageURL,
                accent: AppColors.spotify(for: colorScheme),
                secondaryAccent: AppColors.accent(for: colorScheme),
                marks: brand == .zweizwei ? [.zweizwei] : [.skydown],
                edgeToEdge: true,
                onSurfaceTap: brand.showsArtistPages
                    ? { presentSheet(.artistPage) }
                    : nil
            ) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: SkydownLayout.stackSpacingMicro) {
                        MusicBadge(
                            text: selectedArtist,
                            isAccent: true,
                            accentOverride: AppColors.spotify(for: colorScheme),
                            accessibilityIdentifier: brand.showsArtistPages
                                ? "music.hero.open_artist_page"
                                : nil
                        ) {
                            if brand.showsArtistPages {
                                presentSheet(.artistPage)
                            }
                        }
                    }
                }
            }
        }
        .accessibilityIdentifier("music.catalog.hero")
        .animation(
            SkydownMotion.preferredStatusTransition(accessibilityReduceMotion: reduceMotion),
            value: selectedArtist
        )
    }

    @ViewBuilder
    private var artistsCard: some View {
        if brand.showsArtistPages {
            artistEinstiegSection
        } else {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
                Text(AppLocalized.text("music.artists.heading", fallback: "Künstler entdecken"))
                    .font(AppTypography.sectionHeadline)

                ForEach(filteredArtists, id: \.self) { artist in
                    artistButton(for: artist)
                }
                if filteredArtists.isEmpty {
                    Text(AppLocalized.text("music.search.empty", fallback: "Keine passenden Künstler. Versuche einen anderen Namen."))
                        .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                        .accessibilityIdentifier("music.search.empty")
                }
            }
            .padding(SkydownLayout.cardPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                musicCardBackground(
                    accent: AppColors.accentHighlight(for: colorScheme),
                    secondaryAccent: AppColors.spotify(for: colorScheme)
                )
            )
            .overlay(
                musicCardStroke(
                    accent: AppColors.accentHighlight(for: colorScheme),
                    secondaryAccent: AppColors.spotify(for: colorScheme)
                )
            )
        }
    }


    private var artistEinstiegSection: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingComfortable) {
            Text(AppLocalized.text("music.artists.heading", fallback: "Künstler entdecken"))
                .font(AppTypography.sectionHeadline)
                .foregroundColor(AppColors.secondaryText(for: colorScheme))
                .opacity(listMotionRevealed ? 1 : 0.4)
                .offset(y: reduceMotion || listMotionRevealed ? 0 : 4)
                .animation(
                    SkydownMotion.preferredContentReveal(accessibilityReduceMotion: reduceMotion),
                    value: listMotionRevealed
                )
            LazyVStack(alignment: .leading, spacing: SkydownLayout.stackSpacingComfortable) {
                ForEach(Array(filteredArtists.enumerated()), id: \.element) { index, artist in
                    artistToPageButton(artist: artist, rowIndex: index)
                }
                if filteredArtists.isEmpty {
                    Text(AppLocalized.text("music.search.empty", fallback: "Keine passenden Künstler. Versuche einen anderen Namen."))
                        .accessibilityIdentifier("music.search.empty")
                        .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                        .padding(.vertical, 16)
                }
            }
        }
    }

    private var filteredArtists: [String] {
        MusicArtistSearch.filter(artists, query: artistSearch)
    }

    private func artistToPageButton(artist: String, rowIndex: Int) -> some View {
        let page = artistPagesStore.page(for: brand.artistPageBrand, artistName: artist)
        let spotifyURL = spotifyURLForArtist(artist).flatMap { URL(string: $0) }
        let stagger = Double(rowIndex) * SkydownMotion.listStaggerDelay
        return MusicArtistDiscoveryCard(
            artist: artist,
            tagline: page.tagline,
            imageURL: page.profileImageURL ?? page.heroImageURL,
            colorScheme: colorScheme,
            isSelected: selectedArtist == artist,
            onOpenArtist: {
                selectedArtist = artist
                presentSheet(.artistPage)
            },
            onOpenSpotify: spotifyURL.map { url in { openURL(url) } }
        )
        .opacity(listMotionRevealed ? 1 : 0)
        .offset(y: reduceMotion || listMotionRevealed ? 0 : 10)
        .animation(reduceMotion ? nil : SkydownMotion.contentReveal.delay(stagger),
                   value: listMotionRevealed)
    }

    private func spotifyURLForArtist(_ artist: String) -> String? {
        let page = artistPagesStore.page(for: brand.artistPageBrand, artistName: artist)
        if let savedSpotify = page.spotifyURL?.trimmingCharacters(in: .whitespacesAndNewlines), !savedSpotify.isEmpty {
            return savedSpotify
        }
        if let knownArtistID = SpotifyMusicConstants.artistIDs[artist] {
            return "https://open.spotify.com/artist/\(knownArtistID)"
        }
        let query = artist.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? artist
        return "https://open.spotify.com/search/\(query)"
    }

    private func artistButton(for artist: String) -> some View {
        let isSelected = selectedArtist == artist

        return Button {
            selectedArtist = artist
        } label: {
            HStack(spacing: SkydownLayout.stackSpacingCompact) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "music.mic")
                    .font(.title3)

                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingHairline) {
                    Text(artist)
                        .font(.headline)
                        .lineLimit(1)

                    Text("Waehlen")
                        .font(.caption)
                        .foregroundColor(
                            isSelected
                            ? Color.white.opacity(0.82)
                            : AppColors.secondaryText(for: colorScheme)
                        )
                }

                Spacer()
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 14)
            .padding(.vertical, 13)
            .background(
                RoundedRectangle(cornerRadius: SkydownLayout.buttonCornerRadius, style: .continuous)
                    .fill(
                        isSelected
                        ? AppColors.accent(for: colorScheme)
                        : AppColors.secondaryBackground(for: colorScheme)
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: SkydownLayout.buttonCornerRadius, style: .continuous)
                    .stroke(
                        isSelected
                        ? AppColors.accent(for: colorScheme)
                        : AppColors.accent(for: colorScheme).opacity(0.18),
                        lineWidth: 1
                    )
            )
            .foregroundColor(isSelected ? .white : AppColors.text(for: colorScheme))
        }
        .buttonStyle(.plain)
        .skydownTactileAction()
    }
}

private enum MusicPresentedSheet: String, Identifiable, Equatable {
    case artistPage

    var id: String { rawValue }
}

#Preview {
    MusicView()
}
