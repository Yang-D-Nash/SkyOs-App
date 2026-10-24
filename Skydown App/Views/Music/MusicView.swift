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
        AppLocalized.text("home.utility.music", fallback: "Musik")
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
    @StateObject private var audioManager = AudioPlayerManager()
    @StateObject private var videoCatalogViewModel = ArtistVideoCatalogViewModel()
    @ObservedObject private var artistPagesStore = ArtistPagesStore.shared
    @ObservedObject private var screenHeaderSettingsStore = ScreenHeaderSettingsStore.shared
    @State private var selectedArtist: String
    @State private var artistSearch = ""
    @State private var artistPage = 0
    @State private var trackLimit = 4
    @State private var artistRailPosition: String?
    @State private var sheetPresentation = SkydownQueuedPresentation<MusicPresentedSheet>()
    @State private var stageMotionTrigger = 0
    @EnvironmentObject private var services: AppServices
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.openURL) private var openURL
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let brand: MusicExperienceBrand
    let onBack: (() -> Void)?
    let onOpenStudio: (() -> Void)?
    let onOpenCart: (() -> Void)?
    let onOpenProfile: (() -> Void)?
    let onOpenSettings: (() -> Void)?
    let onGuestSignIn: (() -> Void)?
    let onArtistContextChange: ((String) -> Void)?

    init(
        brand: MusicExperienceBrand = .skydown,
        initialArtist: String? = nil,
        onBack: (() -> Void)? = nil,
        onOpenStudio: (() -> Void)? = nil,
        onArtistContextChange: ((String) -> Void)? = nil,
        onOpenCart: (() -> Void)? = nil,
        onOpenProfile: (() -> Void)? = nil,
        onOpenSettings: (() -> Void)? = nil,
        onGuestSignIn: (() -> Void)? = nil
    ) {
        self.brand = brand
        self.onBack = onBack
        self.onOpenStudio = onOpenStudio
        self.onArtistContextChange = onArtistContextChange
        self.onOpenCart = onOpenCart
        self.onOpenProfile = onOpenProfile
        self.onOpenSettings = onOpenSettings
        self.onGuestSignIn = onGuestSignIn
        let resolvedInitialArtist = initialArtist.flatMap { requestedArtist in
            brand.artists.first { musicArtistKey($0) == musicArtistKey(requestedArtist) }
        } ?? brand.artists.first ?? "Yang D. Nash"
        _selectedArtist = State(initialValue: resolvedInitialArtist)
        _artistRailPosition = State(initialValue: resolvedInitialArtist)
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
                            musicMasthead
                        }
                        discoveryShelf
                        if artistSearch.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            listeningStage
                            trackShelf
                            if !AppleReviewCompliance.hidesThirdPartyMediaSurfaces,
                               let catalogArtistID = ArtistVideoCatalog.artistPageID(for: selectedArtist) {
                                ArtistVideoCatalogSection(artistPageID: catalogArtistID,
                                    isActive: sheetPresentation.activeItem == nil)
                            }
                            if let onOpenStudio {
                                SkydownBrandActionButton(
                                    title: AppLocalized.text("music.studio.entry", fallback: "Studio · Record, mix & master"),
                                    systemImage: "slider.horizontal.3",
                                    accent: AppColors.accentMystic(for: colorScheme), colorScheme: colorScheme,
                                    role: .muted, action: onOpenStudio
                                )
                                .accessibilityIdentifier("music.studio.open")
                            }
                        }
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
                    trackLimit = 4
                    audioManager.stop()
                    onArtistContextChange?(newArtist)
                }
                .onChange(of: artists) { _, updatedArtists in
                    guard !updatedArtists.isEmpty, !updatedArtists.contains(selectedArtist) else { return }
                    selectedArtist = updatedArtists[0]
                }
                .onAppear {
                    stageMotionTrigger += 1
                }
                .task(id: selectedArtist) {
                    if let catalogArtistID = ArtistVideoCatalog.artistPageID(for: selectedArtist) {
                        videoCatalogViewModel.load(artistPageID: catalogArtistID)
                    } else {
                        videoCatalogViewModel.cancel()
                    }
                    await viewModel.fetchTracks(for: selectedArtist)
                }
                .onDisappear {
                    audioManager.stop()
                    videoCatalogViewModel.cancel()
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
            case .youTube(let item):
                YouTubeEmbedPlayerView(item: item)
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

    private var musicMasthead: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
            Text(screenHeaderSettingsStore.settings.resolvedMusicHubEyebrow ?? "22KYDWN / SOUND")
                .font(AppTypography.sectionEyebrow)
                .foregroundStyle(AppColors.secondaryText(for: colorScheme))
            SkydownScreenHeading(
                title: screenHeaderSettingsStore.settings.resolvedMusicHubTitle ?? brand.heroTitle,
                colorScheme: colorScheme,
                subtitle: screenHeaderSettingsStore.settings.resolvedMusicHubSubtitle
                    ?? AppLocalized.text("music.experience.subtitle", fallback: "From the studio. To the street.")
            )
            if let detail = screenHeaderSettingsStore.settings.resolvedMusicHubDetail {
                Text(detail)
                    .font(AppTypography.bodyCaption)
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var listeningStage: some View {
        let page = artistPagesStore.page(for: brand.artistPageBrand, artistName: selectedArtist)
        let image = [page.heroImageURL, page.profileImageURL, screenHeaderSettingsStore.settings.resolvedMusicHubImageURL]
            .compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .first { !$0.isEmpty }
        let spotifyURL = spotifyURLForArtist(selectedArtist).flatMap(URL.init(string:))
        return MusicListeningStage(
            artist: selectedArtist, tagline: page.tagline, imageURL: image,
            colorScheme: colorScheme,
            onOpenArtist: brand.showsArtistPages ? { presentSheet(.artistPage) } : nil,
            onOpenSpotify: spotifyURL.map { url in { openURL(url) } }, compact: true
        )
        .animation(SkydownMotion.preferredStatusTransition(accessibilityReduceMotion: reduceMotion), value: selectedArtist)
    }

    /// The hub is a complete music entry point, not only a route to videos or an
    /// artist profile.  A related video appears on the row once the public video
    /// catalogue has an explicit matching release title.
    private var trackShelf: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Songs")
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(AppColors.text(for: colorScheme))
                    Text(viewModel.isLoadingTracks ? "Wird geladen …" : "Direkt hören oder auf Spotify öffnen")
                        .font(AppTypography.bodyCaption)
                        .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                }
                Spacer(minLength: 0)
                if brand.showsArtistPages {
                    Button("Alle") { presentSheet(.artistPage) }
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppColors.spotify(for: colorScheme))
                        .frame(minHeight: 44)
                }
            }

            if viewModel.isLoadingTracks {
                HStack(spacing: SkydownLayout.stackSpacingPill) {
                    ProgressView()
                    Text(AppLocalized.text("music.tracks.loading", fallback: "Preparing songs"))
                        .font(AppTypography.bodyCaption)
                        .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                }
                .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
            } else if !viewModel.tracks.isEmpty {
                ForEach(Array(viewModel.tracks.prefix(trackLimit))) { track in
                    let relatedVideos = videoCatalogViewModel.videos(matchingTrackTitle: track.trackName)
                    MusicPreviewTrackRow(
                        title: track.trackName,
                        collection: track.collectionName ?? selectedArtist,
                        imageURL: track.artworkUrl100,
                        hasPreview: track.audioPreviewURL != nil,
                        isRequested: audioManager.currentlyPlayingId == track.trackId && !audioManager.playbackFailed,
                        isPlaying: audioManager.currentlyPlayingId == track.trackId && audioManager.isPlaying,
                        needsRetry: audioManager.currentlyPlayingId == track.trackId && audioManager.playbackFailed,
                        colorScheme: colorScheme,
                        onActivate: {
                            audioManager.playPreview(for: track)
                        },
                        onOpenOriginal: track.externalURL.flatMap(URL.init(string:)).map { url in {
                            audioManager.stop()
                            openURL(url)
                        } },
                        relatedVideoCount: relatedVideos.count,
                        onOpenRelatedVideo: relatedVideos.first?.youTubeItem.map { item in
                            { presentVideo(item) }
                        },
                        relatedVideoItems: relatedVideos.compactMap(\.youTubeItem),
                        onSelectRelatedVideo: presentVideo
                    )
                    if track.trackId != viewModel.tracks.prefix(trackLimit).last?.trackId {
                        Divider().overlay(AppColors.secondaryText(for: colorScheme).opacity(0.14))
                    }
                }
                if viewModel.tracks.count > trackLimit {
                    Button(AppLocalized.text("music.tracks.more", fallback: "More songs")) {
                        trackLimit = min(trackLimit + 6, viewModel.tracks.count)
                    }
                    .frame(minHeight: SkydownLayout.minimumTouchTarget)
                    .accessibilityIdentifier("music.tracks.more")
                }
                if trackLimit > 4 {
                    Button(AppLocalized.text("music.tracks.less", fallback: "Fewer songs")) { trackLimit = 4 }
                        .frame(minHeight: SkydownLayout.minimumTouchTarget)
                        .accessibilityIdentifier("music.tracks.less")
                }
            } else {
                Text(AppLocalized.text("music.tracks.empty", fallback: "No songs are available for this artist yet."))
                    .font(AppTypography.bodyCaption)
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
            }
        }
        .padding(SkydownLayout.cardPadding)
        .skydownPanelSurface(colorScheme: colorScheme,
                             accent: AppColors.spotify(for: colorScheme),
                             cornerRadius: SkydownLayout.cardCornerRadius)
        .accessibilityIdentifier("music.tracks.shelf")
    }

    private var filteredArtists: [String] {
        MusicArtistSearch.filter(artists, query: artistSearch)
    }

    private var artistPageCount: Int { max(1, (filteredArtists.count + 5) / 6) }
    private var currentArtistPage: Int { min(max(0, artistPage), artistPageCount - 1) }
    private var visibleArtists: [String] {
        Array(filteredArtists.dropFirst(currentArtistPage * 6).prefix(6))
    }

    private var discoveryShelf: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingRelaxed) {
            SkydownScreenHeading(
                title: AppLocalized.text("music.artists.heading", fallback: "Discover artists"),
                colorScheme: colorScheme,
                subtitle: artistSearch.isEmpty
                    ? AppLocalized.text("music.experience.shelf_hint", fallback: "Choose a name. Discover their world.") : nil
            )
            if filteredArtists.isEmpty {
                SkydownStatePanel(
                    title: AppLocalized.text("music.search.empty_title", fallback: "No matching artists"),
                    message: AppLocalized.text("music.search.empty", fallback: "No matching artists. Try a different name."),
                    colorScheme: colorScheme, systemImage: "magnifyingglass",
                    actionTitle: artistSearch.isEmpty ? nil : AppLocalized.text("common.clear_search", fallback: "Clear search"),
                    action: artistSearch.isEmpty ? nil : { artistSearch = "" }
                )
                .accessibilityIdentifier("music.search.empty")
            } else if !artistSearch.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                ForEach(visibleArtists, id: \.self) { artist in
                    let page = artistPagesStore.page(for: brand.artistPageBrand, artistName: artist)
                    let spotifyURL = spotifyURLForArtist(artist).flatMap(URL.init(string:))
                    if brand.showsArtistPages {
                        MusicArtistDiscoveryCard(
                            artist: artist, tagline: page.tagline,
                            imageURL: page.profileImageURL ?? page.heroImageURL,
                            colorScheme: colorScheme, isSelected: selectedArtist == artist,
                            onOpenArtist: {
                                selectedArtist = artist
                                presentSheet(.artistPage)
                            },
                            onOpenSpotify: spotifyURL.map { url in { openURL(url) } }
                        )
                    } else {
                        SkydownBrandActionButton(
                            title: artist, systemImage: "arrow.up.right",
                            accent: AppColors.spotify(for: colorScheme), colorScheme: colorScheme,
                            role: .muted, isEnabled: spotifyURL != nil,
                            action: {
                                selectedArtist = artist
                                if let spotifyURL { openURL(spotifyURL) }
                            }
                        )
                        .accessibilityHint(AppLocalized.text("music.card.spotify", fallback: "In Spotify"))
                        .accessibilityIdentifier("music.artist.open_spotify.\(artist)")
                    }
                }
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(alignment: .top, spacing: SkydownLayout.stackSpacingCompact) {
                        ForEach(filteredArtists, id: \.self) { artist in
                            let page = artistPagesStore.page(for: brand.artistPageBrand, artistName: artist)
                            MusicArtistSelector(
                                artist: artist, imageURL: page.profileImageURL ?? page.heroImageURL,
                                isSelected: selectedArtist == artist, colorScheme: colorScheme,
                                onSelect: { selectedArtist = artist }
                            )
                            .id(artist)
                        }
                    }
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.viewAligned)
                .scrollPosition(id: $artistRailPosition, anchor: .center)
                .accessibilityIdentifier("music.artist.discovery_rail")
            }
            if !artistSearch.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && artistPageCount > 1 {
                SkydownPageControls(page: $artistPage, pageCount: artistPageCount)
            }
        }
        .onChange(of: artistSearch) { _, _ in artistPage = 0 }
        .onChange(of: artists) { _, _ in artistPage = 0 }
        .onChange(of: selectedArtist) { _, artist in
            withAnimation(SkydownMotion.preferredStatusTransition(accessibilityReduceMotion: reduceMotion)) {
                artistRailPosition = artist
            }
        }
    }

    private var musicBackground: some View {
        AppColors.screenGradient(
            for: colorScheme,
            secondaryAccent: AppColors.spotify(for: colorScheme)
        )
        .overlay {
            SkydownAtmosphereBackdrop(colorScheme: colorScheme, world: .music)
        }
        .ignoresSafeArea()
    }

    private func presentVideo(_ item: SkydownYouTubeVideoItem) {
        audioManager.stop()
        // A video is presented in-app so music context remains intact when the
        // listener returns to their current artist and track.
        sheetPresentation.request(.youTube(item))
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

}

private enum MusicPresentedSheet: Identifiable, Equatable {
    case artistPage
    case youTube(SkydownYouTubeVideoItem)

    var id: String {
        switch self {
        case .artistPage: return "artist-page"
        case .youTube(let item): return "youtube-\(item.id)"
        }
    }
}

#Preview {
    MusicView()
}
