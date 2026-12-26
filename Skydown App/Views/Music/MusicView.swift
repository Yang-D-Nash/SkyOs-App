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
    @EnvironmentObject private var audioManager: MusicPreviewSession
    @StateObject private var videoCatalogViewModel = ArtistVideoCatalogViewModel()
    @ObservedObject private var artistPagesStore = ArtistPagesStore.shared
    @ObservedObject private var screenHeaderSettingsStore = ScreenHeaderSettingsStore.shared
    @State private var selectedArtist: String
    @State private var artistSearch = ""
    @State private var artistPage = 0
    @State private var trackLimit = 4
    @State private var trackLoadFailed = false
    @State private var trackReloadRevision = 0
    @State private var listeningFocusRequest = 0
    @Binding private var handledEntryRequestRevision: Int
    @State private var artistRailPosition: String?
    @State private var sheetPresentation = SkydownQueuedPresentation<MusicPresentedSheet>()
    @State private var relatedVideoTrack: Track?
    @Namespace private var artistHeroNamespace
    /// Phase 5: Quelle der Künstlerseite (Bühnenportrait oder Künstlerkarte); nil = normale Präsentation.
    @State private var artistHeroSourceID: String?
    @EnvironmentObject private var services: AppServices
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.openURL) private var openURL
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let brand: MusicExperienceBrand
    let initialArtist: String?
    let entryRequestRevision: Int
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
        entryRequestRevision: Int = 0,
        handledEntryRequestRevision: Binding<Int> = .constant(0),
        onBack: (() -> Void)? = nil,
        onOpenStudio: (() -> Void)? = nil,
        onArtistContextChange: ((String) -> Void)? = nil,
        onOpenCart: (() -> Void)? = nil,
        onOpenProfile: (() -> Void)? = nil,
        onOpenSettings: (() -> Void)? = nil,
        onGuestSignIn: (() -> Void)? = nil
    ) {
        self.brand = brand
        self.initialArtist = initialArtist
        self.entryRequestRevision = entryRequestRevision
        self._handledEntryRequestRevision = handledEntryRequestRevision
        self.onBack = onBack
        self.onOpenStudio = onOpenStudio
        self.onArtistContextChange = onArtistContextChange
        self.onOpenCart = onOpenCart
        self.onOpenProfile = onOpenProfile
        self.onOpenSettings = onOpenSettings
        self.onGuestSignIn = onGuestSignIn
        let requestedArtist = initialArtist.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .flatMap { $0.isEmpty ? nil : $0 }
        let resolvedInitialArtist = requestedArtist.flatMap { requested in
            brand.artists.first { musicArtistKey($0) == musicArtistKey(requested) } ?? requested
        } ?? brand.artists.first ?? "Yang D. Nash"
        _selectedArtist = State(initialValue: resolvedInitialArtist)
        _artistRailPosition = State(initialValue: resolvedInitialArtist)
    }

    private var artists: [String] {
        var pages = artistPagesStore.pages(for: brand.artistPageBrand)
        for seed in brand.artists {
            if case .found(let page) = ArtistPageCatalogResolver.resolve(name: seed, pages: artistPagesStore.pages),
               !pages.contains(where: { $0.id == page.id }) { pages.append(page) }
        }
        let available = ArtistPageCatalogResolver.orderedNames(pages: pages, seeds: brand.artists)
        let currentName = selectedCatalogPage.artistName
        if case .ambiguous = ArtistPageCatalogResolver.resolve(name: currentName, pages: artistPagesStore.pages) { return available }
        // A returning catalog keeps its focus even while live artist pages refresh.
        return available.contains(where: { ArtistCatalogIdentity.key($0) == ArtistCatalogIdentity.key(currentName) })
            ? available : available + [currentName]
    }

    private func catalogPage(for name: String) -> ArtistPage {
        let fallback = musicCatalogArtistPageBrand(name, fallback: brand.artistPageBrand)
        let pageBrand = ArtistPageCatalogResolver.brand(for: name, pages: artistPagesStore.pages, fallback: fallback)
        return artistPagesStore.page(for: pageBrand, artistName: name)
    }
    private var selectedCatalogPage: ArtistPage { catalogPage(for: selectedArtist) }
    private var catalogLookupName: String { ArtistPageCatalogResolver.providerLookup(for: selectedCatalogPage, pages: artistPagesStore.pages) ?? "" }
    private var catalogVideoNames: [String] { ArtistPageCatalogResolver.acceptedNames(for: selectedCatalogPage, pages: artistPagesStore.pages) }

    var body: some View {
        GeometryReader { proxy in
            let layout = SkydownResponsiveLayout(availableWidth: proxy.size.width)
            let contentWidth = min(
                layout.contentMaxWidth,
                max(proxy.size.width - (layout.horizontalPadding * 2), 0)
            )

            NavigationStack {
                ScrollViewReader { scrollProxy in
                    ScrollView {
                        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingSection) {
                            if let onOpenStudio {
                                studioServiceEntry(onOpenStudio)
                            }
                            if artistSearch.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                musicMasthead
                            }
                            if audioManager.selectedTrack != nil, audioManager.track(for: catalogLookupName) == nil {
                                MusicActivePreviewBar()
                            }
                            if artistSearch.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                listeningStage
                            } else {
                                searchPlayback
                            }
                            discoveryShelf
                            if artistSearch.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                trackShelf
                                if !AppleReviewCompliance.hidesThirdPartyMediaSurfaces,
                                   !catalogVideoNames.isEmpty {
                                    let catalogArtistID = selectedCatalogPage.id
                                    ArtistVideoCatalogSection(artistPageID: catalogArtistID,
                                        model: videoCatalogViewModel)
                                }
                            }
                        }
                        .id("music.catalog.start")
                        .frame(maxWidth: contentWidth, alignment: .leading)
                        .padding(.horizontal, layout.horizontalPadding)
                        .padding(.top, SkydownLayout.screenTopPadding)
                        .padding(.bottom, SkydownLayout.screenBottomPadding + SkydownLayout.reelClearance)
                        .frame(maxWidth: .infinity)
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
                                SkydownToolbarActionButton(
                                    title: "",
                                    systemImage: "rectangle.portrait.and.arrow.right",
                                    accent: AppColors.error(for: colorScheme),
                                    colorScheme: colorScheme,
                                    role: .muted,
                                    font: .inter(.subheadline).weight(.bold),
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
                    .onChange(of: selectedCatalogPage.id) { _, _ in trackLimit = 4; closeRelatedVideo() }
                    .onChange(of: videoCatalogViewModel.contentRevision) { _, _ in validateRelatedVideo() }
                    .onChange(of: viewModel.isLoadingTracks) { _, loading in if !loading { validateRelatedVideo() } }
                    .onChange(of: MusicEntryRequestID(artist: initialArtist, revision: entryRequestRevision), initial: true) { _, request in
                        guard let decision = MusicCatalogEntryDecision.resolve(requestedArtist: request.artist,
                            selectedArtist: selectedArtist, requestRevision: request.revision,
                            handledRevision: handledEntryRequestRevision,
                            identity: { catalogPage(for: $0).id }) else { return }
                        handledEntryRequestRevision = decision.handledRevision
                        if decision.shouldSelectArtist {
                            selectedArtist = catalogPage(for: decision.requestedArtist).artistName
                        }
                        if decision.shouldResetContext {
                            artistSearch = ""
                            artistPage = 0
                            scrollProxy.scrollTo("music.catalog.start", anchor: .top)
                        }
                    }
                    .onChange(of: listeningFocusRequest) { _, _ in
                        withAnimation(SkydownMotion.preferredScreenTransition(accessibilityReduceMotion: reduceMotion)) {
                            scrollProxy.scrollTo("music.catalog.start", anchor: .top)
                        }
                    }
                    .onChange(of: ArtistVideoCatalogIdentity(pageID: selectedCatalogPage.id, names: catalogVideoNames), initial: true) { _, identity in
                        videoCatalogViewModel.load(artistPageID: identity.pageID, artistNames: identity.names)
                    }
                    .task(id: MusicTrackRequestID(artist: catalogLookupName, revision: trackReloadRevision)) {
                        let requestedArtist = catalogLookupName
                        let requestedRevision = trackReloadRevision
                        trackLoadFailed = false
                        await viewModel.fetchTracks(for: requestedArtist)
                        guard !Task.isCancelled, requestedArtist == catalogLookupName,
                              requestedRevision == trackReloadRevision else { return }
                        if case .error = viewModel.toastStyle {
                            trackLoadFailed = true
                        }
                    }
                    .onDisappear {
                        videoCatalogViewModel.cancel()
                    }
                }
            }
        }
        .fancyToast(
            isPresented: $viewModel.showToast,
            message: viewModel.toastMessage,
            style: viewModel.toastStyle
        )
        .sheet(item: activePresentedSheetBinding, onDismiss: {
            guard artistHeroSourceID != nil else { return }
            SkydownHeroFeedback.dock()
            artistHeroSourceID = nil
        }) { sheet in
            switch sheet {
            case .artistPage(let name, let brand, let pageID):
                ArtistPageView(
                    authManager: services.authManager,
                    store: artistPagesStore,
                    brand: brand,
                    artistName: name,
                    boundPageID: pageID
                )
                // Phase 5: Portrait wächst in die Künstlerseite und kehrt beim Schließen zurück.
                .skydownHeroDestination(artistHeroSourceID, in: artistHeroNamespace)
            case .youTube(let item):
                YouTubeEmbedPlayerView(item: item)
            }
        }
    }

    private var activePresentedSheetBinding: Binding<MusicPresentedSheet?> {
        Binding(
            get: { sheetPresentation.activeItem },
            set: { sheetPresentation.updatePresentedItem($0); if $0 == nil { relatedVideoTrack = nil } }
        )
    }

    private func presentSheet(_ sheet: MusicPresentedSheet) {
        if case .youTube = sheet { audioManager.pause() }
        sheetPresentation.request(sheet)
    }

    private func openArtistPage(_ page: ArtistPage, source: String? = nil) {
        guard sheetPresentation.activeItem == nil else { return }
        artistHeroSourceID = source
        if source != nil { SkydownHeroFeedback.open() }
        presentSheet(.artistPage(name: page.artistName, brand: page.brand,
                                 pageID: page.isPlaceholder ? nil : page.id))
    }

    private var musicMasthead: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
            Text(screenHeaderSettingsStore.settings.resolvedMusicHubEyebrow ?? "22 / SKYDOWN SOUND")
                .font(AppTypography.sectionEyebrow)
                .foregroundStyle(AppColors.secondaryText(for: colorScheme))
            if let title = screenHeaderSettingsStore.settings.resolvedMusicHubTitle {
                SkydownScreenHeading(title: title, colorScheme: colorScheme,
                    subtitle: screenHeaderSettingsStore.settings.resolvedMusicHubSubtitle)
            } else if let subtitle = screenHeaderSettingsStore.settings.resolvedMusicHubSubtitle {
                Text(subtitle).font(AppTypography.bodyCaption)
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
            }
            if let detail = screenHeaderSettingsStore.settings.resolvedMusicHubDetail {
                Text(detail)
                    .font(AppTypography.bodyCaption)
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var listeningStage: some View {
        let page = selectedCatalogPage
        let track = audioManager.track(for: catalogLookupName) ?? viewModel.tracks.first
        let isSessionTrack = track.map { audioManager.isSelected($0, artist: catalogLookupName) } ?? false
        let image = [page.heroImageURL, page.profileImageURL, track?.artworkUrl100, screenHeaderSettingsStore.settings.resolvedMusicHubImageURL]
            .compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .first { !$0.isEmpty }
        let spotifyURL = spotifyURLForArtist(selectedArtist).flatMap(URL.init(string:))
        return MusicListeningStage(
            artist: page.artistName, tagline: page.tagline, imageURL: image,
            colorScheme: colorScheme,
            onOpenArtist: brand.showsArtistPages && !catalogLookupName.isEmpty ? {
                openArtistPage(page, source: SkydownHeroSourceID.artistPortrait("stage.\(page.artistName)"))
            } : nil,
            onOpenSpotify: spotifyURL.map { url in { audioManager.pause(); openURL(url) } }, compact: true,
            track: track,
            isTrackRequested: isSessionTrack,
            isTrackPlaying: isSessionTrack && audioManager.isPlaying,
            trackNeedsRetry: isSessionTrack && audioManager.playbackFailed,
            onActivateTrack: track.map { selectedTrack in { audioManager.playPreview(for: selectedTrack, artist: catalogLookupName) } },
            onOpenOriginalTrack: track?.externalURL.flatMap(URL.init(string:)).map { url in {
                audioManager.pause()
                openURL(url)
            } }, isTrackPaused: isSessionTrack && audioManager.isPaused
        )
        .animation(SkydownMotion.preferredStatusTransition(accessibilityReduceMotion: reduceMotion), value: selectedArtist)
        .skydownHeroSource(SkydownHeroSourceID.artistPortrait("stage.\(page.artistName)"), in: artistHeroNamespace)
    }

    /// Searching artists does not discard the in-screen preview; its stop action stays visible.
    @ViewBuilder private var searchPlayback: some View {
        if let track = audioManager.track(for: catalogLookupName) {
            MusicPreviewTrackRow(title: track.trackName, collection: track.collectionName ?? selectedArtist,
                imageURL: track.artworkUrl100, hasPreview: track.audioPreviewURL != nil,
                isRequested: !audioManager.playbackFailed, isPlaying: audioManager.isPlaying,
                needsRetry: audioManager.playbackFailed, colorScheme: colorScheme,
                onActivate: { audioManager.playPreview(for: track, artist: catalogLookupName) },
                onOpenOriginal: track.externalURL.flatMap(URL.init(string:)).map { url in {
                    audioManager.pause(); openURL(url)
                } }, isPaused: audioManager.isPaused)
            .accessibilityIdentifier("music.search.playback")
        }
    }

    /// The hub is a complete music entry point, not only a route to videos or an
    /// artist profile.  A related video appears on the row once the public video
    /// catalogue has an explicit matching release title.
    private var trackShelf: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(AppLocalized.text("artist.workspace.songs", fallback: "Songs"))
                        .font(.inter(.headline).weight(.semibold))
                        .foregroundStyle(AppColors.text(for: colorScheme))
                    Text(viewModel.isLoadingTracks ? AppLocalized.text("music.ui.songs_loading", fallback: "Loading songs…")
                        : AppLocalized.text("music.ui.preview_hint", fallback: "Preview when available · Open Spotify for the full song"))
                        .font(AppTypography.bodyCaption)
                        .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                }
                Spacer(minLength: 0)
                if brand.showsArtistPages {
                    Button(AppLocalized.text("music.card.artist_page", fallback: "Artist page")) { openArtistPage(selectedCatalogPage) }
                        .font(.inter(.subheadline).weight(.semibold))
                        .foregroundStyle(AppColors.spotify(for: colorScheme))
                        .frame(minHeight: 44)
                }
            }

            if viewModel.isLoadingTracks {
                SkydownStatePanel(title: AppLocalized.text("artist.workspace.loading.title", fallback: "Songs werden geladen"),
                    message: AppLocalized.text("artist.workspace.loading.body", fallback: "Die Songauswahl wird abgerufen. Es startet keine Wiedergabe."),
                    colorScheme: colorScheme, systemImage: "music.note", isLoading: true)
            } else if trackLoadFailed {
                SkydownStatePanel(title: AppLocalized.text("artist.workspace.error.title", fallback: "Songs konnten nicht geladen werden"),
                    message: AppLocalized.text("music.ui.catalog_error", fallback: "The song catalog could not be loaded. Reloading does not start playback."),
                    colorScheme: colorScheme, systemImage: "wifi.exclamationmark",
                    actionTitle: AppLocalized.text("artist.catalog.retry", fallback: "Erneut versuchen"),
                    action: { trackReloadRevision += 1 }, tone: .error)
            } else if !viewModel.tracks.isEmpty {
                ForEach(Array(viewModel.tracks.prefix(trackLimit))) { track in
                    let relatedVideos = videoCatalogViewModel.videos(matchingTrackTitle: track.trackName)
                    MusicPlayerHero(track: track, artist: catalogLookupName,
                        onActivate: { audioManager.playPreview(for: track, artist: catalogLookupName) },
                        onOpenOriginal: track.externalURL.flatMap(URL.init(string:)).map { url in {
                            audioManager.pause()
                            openURL(url)
                        } }) {
                        MusicPreviewTrackRow(
                            title: track.trackName,
                            collection: track.collectionName ?? selectedArtist,
                            imageURL: track.artworkUrl100,
                            hasPreview: track.audioPreviewURL != nil,
                            isRequested: audioManager.isSelected(track, artist: catalogLookupName) && !audioManager.playbackFailed,
                            isPlaying: audioManager.isSelected(track, artist: catalogLookupName) && audioManager.isPlaying,
                            needsRetry: audioManager.isSelected(track, artist: catalogLookupName) && audioManager.playbackFailed,
                            colorScheme: colorScheme,
                            onActivate: {
                                audioManager.playPreview(for: track, artist: catalogLookupName)
                            },
                            onOpenOriginal: track.externalURL.flatMap(URL.init(string:)).map { url in {
                                audioManager.pause()
                                openURL(url)
                            } },
                            relatedVideoCount: relatedVideos.count,
                            onOpenRelatedVideo: relatedVideos.first?.youTubeItem.map { item in
                                { presentVideo(item, for: track) }
                            },
                            relatedVideoItems: relatedVideos.compactMap(\.youTubeItem),
                            onSelectRelatedVideo: { presentVideo($0, for: track) },
                            isPaused: audioManager.isSelected(track, artist: catalogLookupName) && audioManager.isPaused
                        )
                    }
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
                SkydownStatePanel(title: AppLocalized.text("music.ui.empty_title", fallback: "No songs to show"),
                    message: AppLocalized.text("music.ui.empty_body", fallback: "Choose another artist or check this artist’s page."),
                    colorScheme: colorScheme, systemImage: "music.note")
            }
        }
        .accessibilityIdentifier("music.tracks.shelf")
    }

    private func studioServiceEntry(_ action: @escaping () -> Void) -> some View {
        // Studio als Kino-Plakat (Owner 03.12. „premium cinematisch“): echtes Studiofoto statt Icon-Karte.
        Button(action: action) {
            ZStack(alignment: .bottomLeading) {
                Image("SkydownChapterStudio").resizable().scaledToFill()
                    .frame(maxWidth: .infinity).frame(height: 150).clipped().accessibilityHidden(true)
                LinearGradient(colors: [.black.opacity(0.85), .black.opacity(0.25)], startPoint: .leading, endPoint: .trailing)
                HStack(alignment: .bottom, spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(AppLocalized.text("music.hub.status.studio_title", fallback: "Studio"))
                            .font(AppTypography.cinemaEntryTitle(size: 30)).skydownLineHeight(.display)
                        Text(AppLocalized.text("home.services.studio.title", fallback: "Recording, mixing & mastering"))
                            .font(AppTypography.bodyCaption).opacity(0.8)
                    }
                    .fixedSize(horizontal: false, vertical: true).frame(maxWidth: .infinity, alignment: .leading)
                    Image(systemName: "arrow.up.right").font(.subheadline.weight(.semibold)).accessibilityHidden(true)
                }
                .padding(18)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: 150, alignment: .leading)
            .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius, style: .continuous)
                .stroke(.white.opacity(0.10), lineWidth: 1))
            .contentShape(RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius, style: .continuous))
        }
        .buttonStyle(SkydownTactileButtonStyle())
        .accessibilityIdentifier("music.studio.open")
    }

    private var filteredArtists: [String] {
        artists.filter { !MusicArtistSearch.filter(catalogPage(for: $0).catalogNames, query: artistSearch).isEmpty }
    }

    private var artistPageCount: Int { max(1, (filteredArtists.count + 5) / 6) }
    private var currentArtistPage: Int { min(max(0, artistPage), artistPageCount - 1) }
    private var visibleArtists: [String] {
        Array(filteredArtists.dropFirst(currentArtistPage * 6).prefix(6))
    }

    private var discoveryShelf: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingRelaxed) {
            SkydownScreenHeading(
                title: AppLocalized.text("music.scene.choose_artist", fallback: "Choose an artist"),
                colorScheme: colorScheme,
                subtitle: artistSearch.isEmpty
                    ? AppLocalized.text("music.scene.choose_artist.detail", fallback: "Choose a name for songs and related videos.") : nil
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
                    let page = catalogPage(for: artist)
                    let spotifyURL = spotifyURLForArtist(artist).flatMap(URL.init(string:))
                    if brand.showsArtistPages {
                        MusicArtistDiscoveryCard(
                            artist: artist, tagline: page.tagline,
                            imageURL: page.profileImageURL ?? page.heroImageURL,
                            colorScheme: colorScheme, isSelected: selectedArtist == artist,
                            onOpenArtist: {
                                openArtistPage(page, source: SkydownHeroSourceID.artistPortrait("card.\(artist)"))
                            },
                            onOpenSpotify: spotifyURL.map { url in { openURL(url) } }
                        )
                        .skydownHeroSource(SkydownHeroSourceID.artistPortrait("card.\(artist)"), in: artistHeroNamespace)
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
                            let page = catalogPage(for: artist)
                            MusicArtistSelector(
                                artist: artist, imageURL: page.profileImageURL ?? page.heroImageURL,
                                isSelected: selectedArtist == artist, colorScheme: colorScheme,
                                onSelect: {
                                    selectedArtist = artist
                                    listeningFocusRequest &+= 1
                                }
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
        .onChange(of: artists, initial: true) { _, _ in
            if case .found(let page) = ArtistPageCatalogResolver.resolve(name: selectedArtist, pages: artistPagesStore.pages),
               page.artistName != selectedArtist { selectedArtist = page.artistName }
        }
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

    private func presentVideo(_ item: SkydownYouTubeVideoItem, for track: Track) {
        guard sheetPresentation.activeItem == nil else { return }
        guard !viewModel.isLoadingTracks, videoCatalogViewModel.artistPageID == selectedCatalogPage.id,
              !videoCatalogViewModel.isLoading, !videoCatalogViewModel.failed,
              let current = SongVideoHandoff.resolve(video: item, track: track,
                currentTracks: viewModel.tracks, songs: videoCatalogViewModel.songs) else {
            viewModel.toastMessage = AppLocalized.text("video.selection.source_changed", fallback: "Die Videoquelle hat sich geändert. Bitte erneut auswählen.")
            viewModel.toastStyle = .info; viewModel.showToast = true
            return
        }
        relatedVideoTrack = track
        audioManager.pause()
        sheetPresentation.request(.youTube(current))
    }

    private func validateRelatedVideo() {
        guard let track = relatedVideoTrack, case .youTube(let item) = sheetPresentation.activeItem,
              !viewModel.isLoadingTracks, !trackLoadFailed, !videoCatalogViewModel.isLoading,
              !videoCatalogViewModel.failed, videoCatalogViewModel.artistPageID == selectedCatalogPage.id else { return }
        if SongVideoHandoff.resolve(video: item, track: track, currentTracks: viewModel.tracks,
            songs: videoCatalogViewModel.songs) == nil { closeRelatedVideo() }
    }

    private func closeRelatedVideo() {
        guard relatedVideoTrack != nil else { return }
        relatedVideoTrack = nil
        sheetPresentation = .init()
    }


    private func spotifyURLForArtist(_ artist: String) -> String? {
        if case .ambiguous = ArtistPageCatalogResolver.resolve(name: artist, pages: artistPagesStore.pages) { return nil }
        let page = catalogPage(for: artist)
        if let savedSpotify = page.spotifyURL?.trimmingCharacters(in: .whitespacesAndNewlines), !savedSpotify.isEmpty {
            return savedSpotify
        }
        if let knownArtistID = SpotifyMusicConstants.artistIDs[page.catalogLookupName] {
            return "https://open.spotify.com/artist/\(knownArtistID)"
        }
        let query = page.catalogLookupName.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? page.catalogLookupName
        return "https://open.spotify.com/search/\(query)"
    }

}

private struct MusicEntryRequestID: Equatable {
    let artist: String?
    let revision: Int
}

private struct MusicTrackRequestID: Hashable {
    let artist: String
    let revision: Int
}

private enum MusicPresentedSheet: Identifiable, Equatable {
    case artistPage(name: String, brand: ArtistPageBrand, pageID: String?)
    case youTube(SkydownYouTubeVideoItem)

    var id: String {
        switch self {
        case .artistPage(let name, let brand, let pageID): return "artist-page:\(pageID ?? "\(brand.rawValue):\(name)")"
        case .youTube(let item): return "youtube-\(item.id)"
        }
    }
}

#Preview {
    MusicView()
}
