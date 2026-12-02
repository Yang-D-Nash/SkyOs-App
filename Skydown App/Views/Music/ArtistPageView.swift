import AVFoundation
import SwiftUI
import UIKit

struct ArtistPageView: View {
    @ObservedObject private var authManager: AuthManager
    @ObservedObject private var store: ArtistPagesStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.openURL) private var openURL
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @StateObject private var tracksViewModel = ArtistPageTracksViewModel()
    @StateObject private var videoCatalogViewModel: ArtistVideoCatalogViewModel
    @EnvironmentObject private var audioManager: MusicPreviewSession

    let brand: ArtistPageBrand
    let artistName: String
    let onBack: (() -> Void)?
    let onNicmaProfileChange: ((String) -> Void)?
    let boundPageID: String?
    let allowsHeroAutoplay: Bool
    let sourceSnapshot: ArtistVideoCatalogSnapshot?
    let onRetrySource: (() -> Void)?

    @State private var isEditing = false
    @State private var heroUserRequested = false
    @StateObject private var heroUserPlayback = VideoPlaybackManager()
    @State private var confirmsDiscard = false
    @State private var leavesAfterDiscard = false
    @State private var showsArtistStory = false
    @State private var artistNameDraft = ""
    @State private var taglineDraft = ""
    @State private var bioDraft = ""
    @State private var profileImageURLDraft = ""
    @State private var heroImageURLDraft = ""
    @State private var heroVideoURLDraft = ""
    @State private var instagramURLDraft = ""
    @State private var spotifyURLDraft = ""
    @State private var youtubeURLDraft = ""
    @State private var studioPriceListDraft = ""
    @State private var isSaving = false
    @State private var toastMessage = ""
    @State private var showToast = false
    @State private var toastStyle: ToastStyle = .success
    @State private var selectedTrackID: Int?
    @State private var isMiniBarDismissed = false
    @State private var sheetPresentation = SkydownQueuedPresentation<ArtistPagePresentedSheet>()
    @State private var relatedVideoTrack: Track?
    @State private var videoPresentation = ArtistVideoCatalogPresentation()
    @State private var activeImageUploadTarget: ArtistPageEditableImageTarget?
    @State private var isUploadingHeroVideo = false
    @State private var editingBaseProfileImageURL = ""
    @State private var editingBaseHeroImageURL = ""
    @State private var editingBaseHeroVideoURL = ""
    @State private var temporaryUploadedAssetURLs: [String] = []
    @State private var heroVideoPlayer = AVPlayer()
    private let editableImageUploadService = EditableImageAssetUploadService()
    #if DEBUG
    private let isUITestMode = ProcessInfo.processInfo.arguments.contains("-ui_test")
    #else
    private let isUITestMode = false
    #endif

    init(
        authManager: AuthManager,
        store: ArtistPagesStore,
        brand: ArtistPageBrand,
        artistName: String,
        onBack: (() -> Void)? = nil,
        onNicmaProfileChange: ((String) -> Void)? = nil,
        boundPageID: String? = nil,
        allowsHeroAutoplay: Bool = true,
        sourceSnapshot: ArtistVideoCatalogSnapshot? = nil,
        onRetrySource: (() -> Void)? = nil
    ) {
        _authManager = ObservedObject(wrappedValue: authManager)
        _store = ObservedObject(wrappedValue: store)
        self.brand = brand
        self.artistName = artistName
        self.onBack = onBack
        self.onNicmaProfileChange = onNicmaProfileChange
        self.boundPageID = boundPageID
        self.allowsHeroAutoplay = allowsHeroAutoplay
        self.sourceSnapshot = sourceSnapshot
        self.onRetrySource = onRetrySource
        _videoCatalogViewModel = StateObject(wrappedValue: ArtistVideoCatalogViewModel(snapshotOnly: sourceSnapshot != nil))
    }

    private var page: ArtistPage {
        guard let boundPageID else { return store.page(for: brand, artistName: artistName) }
        if let page = store.pages.first(where: { $0.id == boundPageID && $0.brand == brand && !$0.isPlaceholder }) { return page }
        // The destination host renders unavailable; asynchronous work must not look up another name.
        return ArtistPage(id: boundPageID, brand: brand, artistName: artistName, tagline: nil, bio: nil,
            profileImageURL: nil, heroImageURL: nil, heroVideoURL: nil, instagramURL: nil, spotifyURL: nil,
            youtubeURL: nil, studioPriceList: [], editorUids: [], createdAt: .distantPast,
            updatedAt: .distantPast, isPlaceholder: true)
    }

    private var routeArtistName: String {
        artistName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var catalogLookupName: String {
        if let boundPageID, !store.pages.contains(where: { $0.id == boundPageID && !$0.isPlaceholder }) { return "" }
        return ArtistPageCatalogResolver.providerLookup(for: page, pages: store.pages) ?? ""
    }

    private var catalogVideoNames: [String] { ArtistPageCatalogResolver.acceptedNames(for: page, pages: store.pages) }

    private var allowsStudioPriceEditing: Bool {
        brand == .nicma && page.catalogLookupName.caseInsensitiveCompare("NICMA STUDIO") == .orderedSame
    }

    private var isNicmaStudioPage: Bool {
        allowsStudioPriceEditing
    }

    private var showsNicmaProfileSwitch: Bool {
        brand == .nicma && onNicmaProfileChange != nil
    }

    private var studioFallbackBio: String {
        "Preise, Production, Recording."
    }

    /// Kurz halten: `BrandSurface` blendet die Eyebrow aus, sobald der Titel mit derselben Zeichenkette beginnt
    /// (lange Labels wie "NICMA STUDIO" würden bei Titel "NICMA STUDIO" komplett fehlen).
    private var nicmaHeroEyebrow: String {
        if brand == .nicma {
            if catalogLookupName.caseInsensitiveCompare("NICMA STUDIO") == .orderedSame { return "STUDIO" }
            if catalogLookupName.caseInsensitiveCompare("NICMA MUSIC") == .orderedSame { return "PRODUCER" }
        }
        return brand.displayTitle
    }

    /// Plain copy line — no capsule „chips“ that read as tappable highlights.
    private var heroMetaLine: String {
        var parts: [String] = [nicmaHeroEyebrow]
        if !tracksViewModel.tracks.isEmpty { parts.append("\(tracksViewModel.tracks.count) Songs") }
        return parts.joined(separator: " · ")
    }

    private var displayPage: ArtistPage {
        guard isEditing else { return page }
        let normalizedArtistName: String = {
            let candidate = artistNameDraft.trimmingCharacters(in: .whitespacesAndNewlines)
            if candidate.isEmpty { return routeArtistName }
            return String(candidate.prefix(64))
        }()
        return ArtistPage(
            id: page.id,
            brand: page.brand,
            artistName: normalizedArtistName,
            tagline: taglineDraft.trimmedNilIfEmpty,
            bio: bioDraft.trimmedNilIfEmpty,
            profileImageURL: profileImageURLDraft.trimmedNilIfEmpty,
            heroImageURL: heroImageURLDraft.trimmedNilIfEmpty,
            heroVideoURL: heroVideoURLDraft.trimmedNilIfEmpty,
            instagramURL: instagramURLDraft.trimmedNilIfEmpty,
            spotifyURL: spotifyURLDraft.trimmedNilIfEmpty,
            youtubeURL: youtubeURLDraft.trimmedNilIfEmpty,
            studioPriceList: allowsStudioPriceEditing ? parseStudioPriceItems(from: studioPriceListDraft) : page.studioPriceList,
            editorUids: page.editorUids,
            createdAt: page.createdAt,
            updatedAt: page.updatedAt,
            isPlaceholder: false,
            mutationVersion: page.mutationVersion, catalogArtistNames: page.catalogArtistNames
        )
    }

    /// Lese: Music+STUDIO merge, oeffentliche Default-URLs wenn Firestore leer; beim Bearbeiten unveraendert.
    private var pageForConnect: ArtistPage {
        if isEditing { return displayPage }
        if brand == .nicma, catalogLookupName.caseInsensitiveCompare("NICMA MUSIC") == .orderedSame {
            return displayPage
                .mergedNicmaConnectFromStudio(
                    store.page(for: .nicma, artistName: "NICMA STUDIO")
                )
                .withNicmaMusicPublicLinkDefaults()
        }
        return displayPage
    }

    private var resolvedStudioPackages: [NicmaProducerPackage] {
        if displayPage.studioPriceList.isEmpty {
            return nicmaProducerPackages
        }
        return displayPage.studioPriceList.map {
            NicmaProducerPackage(title: $0.title, detail: $0.detail, price: $0.price)
        }
    }

    private var canEdit: Bool {
        if boundPageID != nil && page.isPlaceholder { return false }
        return store.canEdit(page, user: authManager.userSession)
    }

    private var isEditorBusy: Bool {
        isSaving || isUploadingHeroVideo || activeImageUploadTarget != nil
    }

    private func leavePage() {
        if let onBack { onBack() } else { dismiss() }
    }

    private func requestLeave() {
        guard !isEditorBusy else { return }
        if isEditing {
            leavesAfterDiscard = true
            confirmsDiscard = true
        } else {
            leavePage()
        }
    }

    private var latestReleaseText: String? {
        skydownLatestReleaseDateText(tracksViewModel.tracks.map(\.releaseDate))
    }

    private var artistCatalogContextID: String { authManager.currentSessionIdentity.uuidString + "|" + page.id }
    private var catalogSongsLoading: Bool { tracksViewModel.isLoading || !tracksViewModel.hasSettled(for: catalogLookupName) }
    private var loadedFocusTrack: Track? {
        guard !catalogSongsLoading, tracksViewModel.errorMessage == nil else { return nil }
        return tracksViewModel.tracks.first { audioManager.isSelected($0, artist: catalogLookupName) }
            ?? tracksViewModel.tracks.first { $0.trackId == selectedTrackID } ?? tracksViewModel.tracks.first
    }

    private var nowPlayingTrack: Track? {
        audioManager.selectedTrack
    }

    private var miniBarTrack: Track? {
        guard !isMiniBarDismissed else { return nil }
        return nowPlayingTrack
    }

    private var artistAccent: Color {
        switch brand {
        case .zweizwei:
            return AppColors.spotify(for: colorScheme)
        case .skydown:
            return AppColors.accent(for: colorScheme)
        case .nicma:
            return AppColors.accentHighlight(for: colorScheme)
        }
    }

    private var artistSecondaryAccent: Color {
        switch brand {
        case .zweizwei:
            return AppColors.accent(for: colorScheme)
        case .skydown:
            return AppColors.accentMystic(for: colorScheme)
        case .nicma:
            return AppColors.accent(for: colorScheme)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: SkydownLayout.sectionSpacing) {
                        if showsNicmaProfileSwitch {
                            nicmaProfileSelector
                        }

                        if isNicmaStudioPage {
                            studioHeroCard
                            studioContactActions
                            studioPriceListCard
                        } else {
                            heroCard {
                                withAnimation(SkydownMotion.preferredContentReveal(accessibilityReduceMotion: reduceMotion)) {
                                    proxy.scrollTo("artist.works", anchor: .top)
                                }
                            }
                            catalogWorkspace
                                .id("artist.works")
                            artistDetailsCard
                            linksCard
                        }

                        if canEdit && isEditing {
                            editorCard
                        }
                    }
                    .padding(.horizontal, SkydownLayout.screenHorizontalPadding)
                    .padding(.top, SkydownLayout.screenTopPadding)
                    .padding(.bottom, SkydownLayout.screenBottomPadding)
                }
            }
            .background(SkydownScreenBackground(colorScheme: colorScheme, world: .music))
            .accessibilityIdentifier("artist.page.screen")
            .safeAreaInset(edge: .bottom) {
                if let miniBarTrack {
                    nowPlayingMiniBar(
                        track: miniBarTrack,
                        isPlaying: audioManager.isPlaying
                    )
                        .padding(.horizontal, SkydownLayout.screenHorizontalPadding)
                        .padding(.bottom, 54)
                }
            }
            .navigationTitle(displayPage.artistName)
            .navigationBarTitleDisplayMode(.inline)
            .skydownNavigationChrome(colorScheme: colorScheme)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        requestLeave()
                    } label: {
                        Image(systemName: onBack == nil ? "xmark" : "chevron.backward")
                            .frame(minWidth: SkydownLayout.minimumTouchTarget,
                                   minHeight: SkydownLayout.minimumTouchTarget)
                    }
                    .accessibilityLabel(onBack == nil
                        ? AppLocalized.text("common.close", fallback: "Schließen")
                        : AppLocalized.text("common.back", fallback: "Zurück"))
                    .accessibilityIdentifier("artist.page.back")
                    .disabled(isEditorBusy)
                    .skydownInteractiveFeedback()
                }

                if canEdit {
                    ToolbarItem(placement: .topBarTrailing) {
                        if isEditing {
                            HStack(spacing: SkydownLayout.stackSpacingMicro) {
                                SkydownToolbarAction(
                                    title: AppLocalized.text("common.cancel", fallback: "Abbrechen"),
                                    systemImage: "xmark",
                                    isEnabled: !isEditorBusy,
                                    prefersIconOnly: true
                                ) {
                                    leavesAfterDiscard = false
                                    confirmsDiscard = true
                                }
                                .accessibilityIdentifier("artist.page.edit.cancel")
                                SkydownToolbarAction(
                                    title: AppLocalized.text("common.save", fallback: "Speichern"),
                                    systemImage: "checkmark",
                                    isEnabled: !isEditorBusy,
                                    isLoading: isSaving,
                                    prefersIconOnly: true
                                ) { Task { await savePage() } }
                                .accessibilityIdentifier("artist.page.edit.save")
                            }
                        } else {
                            SkydownToolbarAction(
                                title: AppLocalized.text("common.edit", fallback: "Bearbeiten"),
                                systemImage: "pencil",
                                prefersIconOnly: true,
                                action: beginEditing
                            )
                            .accessibilityIdentifier("artist.page.edit.open")
                        }
                    }
                }
            }
        }
        .interactiveDismissDisabled(isEditing || isEditorBusy)
        .confirmationDialog("Änderungen verwerfen?", isPresented: $confirmsDiscard, titleVisibility: .visible) {
            Button("Änderungen verwerfen", role: .destructive) {
                guard !isEditorBusy else { return }
                let shouldLeave = leavesAfterDiscard
                leavesAfterDiscard = false
                discardEditing()
                if shouldLeave { leavePage() }
            }
            Button("Weiter bearbeiten", role: .cancel) { leavesAfterDiscard = false }
        } message: {
            Text("Deine nicht gespeicherten Änderungen an dieser Artist-Seite gehen verloren. Bereits veröffentlichte Inhalte bleiben unverändert.")
        }
        .fancyToast(
            isPresented: $showToast,
            message: toastMessage,
            style: toastStyle
        )
        .onAppear {
            syncDrafts()
            configureHeroVideoPlayer(for: displayPage.heroVideoURL)
        }
        .task(id: catalogLookupName) {
            showsArtistStory = false
            await tracksViewModel.loadTracks(for: catalogLookupName)
        }
        .task(id: ArtistVideoCatalogReadIdentity(pageID: page.id, names: catalogVideoNames, source: sourceSnapshot?.state)) {
            if isNicmaStudioPage { videoCatalogViewModel.cancel() }
            else if let sourceSnapshot {
                videoCatalogViewModel.receiveSnapshot(sourceSnapshot, artistPageID: page.id, artistNames: catalogVideoNames)
            } else { videoCatalogViewModel.load(artistPageID: page.id, artistNames: catalogVideoNames) }
        }
        .onChange(of: page) { _, _ in
            if !isEditing {
                syncDrafts()
            }
        }
        .onChange(of: displayPage.heroVideoURL) { _, newValue in
            configureHeroVideoPlayer(for: newValue)
        }
        .onChange(of: tracksViewModel.tracks.map(\.trackId)) { _, _ in
            let tracks = tracksViewModel.tracks
            guard !tracks.isEmpty else {
                selectedTrackID = nil
                return
            }

            if selectedTrackID == nil || !tracks.contains(where: { $0.trackId == selectedTrackID }) {
                selectedTrackID = tracks.first?.trackId
            }
        }
        .onChange(of: videoCatalogViewModel.contentRevision) { _, _ in validateRelatedVideo() }
        .onChange(of: tracksViewModel.isLoading) { _, loading in if !loading { validateRelatedVideo() } }
        .onChange(of: page.id) { _, _ in
            closeRelatedVideo()
            configureHeroVideoPlayer(for: displayPage.heroVideoURL)
        }
        .onChange(of: artistCatalogContextID) { _, _ in videoPresentation = .init() }
        .sheet(item: activePresentedSheetBinding) { sheet in
            switch sheet {
            case .youTube(let item):
                YouTubeEmbedPlayerView(item: item, originArtist: displayPage.artistName)
            case .editableImage(let target):
                SingleImagePicker { provider in
                    handleEditableImageProvider(provider, for: target)
                }
            case .editableVideo:
                SingleVideoPicker { url in
                    handleEditableVideoFile(url)
                }
            }
        }
        .onDisappear {
            pauseHeroMedia()
            videoCatalogViewModel.cancel()
        }
        .onReceive(
            NotificationCenter.default.publisher(
                for: AVPlayerItem.didPlayToEndTimeNotification,
                object: heroVideoPlayer.currentItem
            )
        ) { notification in
            guard allowsHeroAutoplay, let item = notification.object as? AVPlayerItem,
                  item === heroVideoPlayer.currentItem else { return }
            heroVideoPlayer.seek(to: .zero)
            heroVideoPlayer.play()
        }
    }

    private func spotifyURL(for track: Track, artistContext: String? = nil) -> URL? {
        if let id = track.spotifyTrackID, !id.isEmpty,
           id.allSatisfy({ $0.isASCII && ($0.isLetter || $0.isNumber) }) {
            return URL(string: "https://open.spotify.com/track/\(id)")
        }
        let query = "\(track.artistName ?? artistContext ?? artistName) \(track.trackName)"
        var components = URLComponents(string: "https://open.spotify.com")
        components?.path = "/search/\(query)"
        return components?.url
    }

    private func nowPlayingMiniBar(track: Track, isPlaying: Bool) -> some View {
        let accent = AppColors.accent(for: colorScheme)
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact))
            : AnyLayout(HStackLayout(spacing: SkydownLayout.stackSpacingCompact))

        return layout {
            HStack(alignment: .center, spacing: SkydownLayout.stackSpacingCompact) {
                MusicArtworkThumbnail(imageURL: track.artworkUrl100, size: SkydownLayout.musicPlayerArtworkSize,
                                      fallbackSymbol: "music.note", colorScheme: colorScheme)
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
                    HStack(alignment: .center, spacing: SkydownLayout.stackSpacingDense) {
                        ArtistEqualizerPulse(isActive: isPlaying, tint: accent)
                            .accessibilityHidden(true)
                        Text(AppLocalized.text(audioManager.playbackFailed ? "music.player.failed" :
                                                (isPlaying ? "music.player.playing" : (audioManager.isPaused ? "music.player.paused" : "music.player.waiting")),
                                               fallback: "Preview"))
                            .font(AppTypography.editorialFootnote)
                            .foregroundStyle(audioManager.playbackFailed ? AppColors.error(for: colorScheme) :
                                             AppColors.secondaryText(for: colorScheme))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Text(track.trackName)
                        .font(AppTypography.listTitle)
                        .foregroundStyle(AppColors.text(for: colorScheme))
                        .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 2)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(track.artistName ?? audioManager.artistContext)
                        .font(AppTypography.listMeta)
                        .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                        .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 1)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .combine)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: SkydownLayout.stackSpacingMicro) {
                if let spotifyURL = spotifyURL(for: track, artistContext: audioManager.artistContext) {
                    SkydownPremiumIconAction(
                        systemImage: "arrow.up.right", tint: AppColors.spotify(for: colorScheme),
                        colorScheme: colorScheme, size: SkydownLayout.minimumTouchTarget,
                        accessibilityLabel: AppLocalized.text("music.player.open_spotify", fallback: "Spotify öffnen")
                    ) { audioManager.pause(); openURL(spotifyURL) }
                    .accessibilityIdentifier("music.player.open_spotify")
                }

                SkydownPremiumIconAction(
                    systemImage: audioManager.playbackFailed ? "arrow.clockwise" : (audioManager.isPaused ? "play.fill" : "pause.fill"),
                    tint: accent, colorScheme: colorScheme,
                    isSelected: isPlaying, size: SkydownLayout.minimumTouchTarget,
                    accessibilityLabel: AppLocalized.text(audioManager.playbackFailed ? "music.player.retry" : (audioManager.isPaused ? "music.player.resume" : "music.player.pause"),
                                                         fallback: "Preview beenden")
                ) {
                    isMiniBarDismissed = false
                    selectedTrackID = track.trackId
                    audioManager.playPreview(for: track, artist: audioManager.artistContext)
                }
                .accessibilityIdentifier("music.player.preview_action")

                if audioManager.selectedTrack != nil {
                    SkydownPremiumIconAction(
                        systemImage: "xmark", tint: AppColors.secondaryText(for: colorScheme),
                        colorScheme: colorScheme, size: SkydownLayout.minimumTouchTarget,
                        accessibilityLabel: AppLocalized.text("music.player.close", fallback: "Player schließen")
                    ) {
                        isMiniBarDismissed = true
                        audioManager.stop()
                    }
                    .accessibilityIdentifier("music.player.close")
                }
            }
        }
        .padding(SkydownLayout.inlineSurfacePadding)
        .skydownPanelSurface(colorScheme: colorScheme, accent: accent, appearance: .quiet)
    }

    private struct ArtistEqualizerPulse: View {
        let isActive: Bool
        let tint: Color
        @Environment(\.accessibilityReduceMotion) private var reduceMotion
        @Environment(\.scenePhase) private var scenePhase
        @State private var lowPowerMode = ProcessInfo.processInfo.isLowPowerModeEnabled
        @State private var animate = false

        private var permitsMotion: Bool {
            isActive && scenePhase == .active && !reduceMotion && !lowPowerMode
        }

        var body: some View {
            HStack(spacing: 2) {
                ForEach(0..<3, id: \.self) { index in
                    Capsule(style: .continuous)
                        .fill(tint.opacity(isActive ? 0.9 : 0.45))
                        .frame(width: 3, height: 12)
                        .scaleEffect(
                            y: permitsMotion
                                ? (animate ? 1.2 - CGFloat(index) * 0.15 : 0.55 + CGFloat(index) * 0.1)
                                : 0.65
                        )
                }
            }
            .frame(width: 16, height: 14, alignment: .center)
            .task(id: permitsMotion) {
                resetAnimation()
                guard permitsMotion else { return }
                // A short playback acknowledgement, not an endless decorative loop.
                for phase in 0..<6 {
                    guard !Task.isCancelled else { return }
                    withAnimation(.easeInOut(duration: 0.18)) { animate = phase.isMultiple(of: 2) }
                    do { try await Task.sleep(for: .milliseconds(180)) } catch { return }
                }
                resetAnimation()
            }
            .onReceive(NotificationCenter.default.publisher(for: .NSProcessInfoPowerStateDidChange)) { _ in
                lowPowerMode = ProcessInfo.processInfo.isLowPowerModeEnabled
            }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { lowPowerMode = ProcessInfo.processInfo.isLowPowerModeEnabled }
            }
            .onDisappear { resetAnimation() }
            .accessibilityHidden(true)
        }

        private func resetAnimation() {
            var transaction = Transaction(animation: nil)
            transaction.disablesAnimations = true
            withTransaction(transaction) { animate = false }
        }
    }

    private var nicmaProfileSelector: some View {
        NicmaProfileSwitcher(
            selectedProfile: catalogLookupName,
            isEditing: isEditing,
            colorScheme: colorScheme,
            onSelect: { onNicmaProfileChange?($0) }
        )
    }

    private var studioHeroCard: some View {
        StudioWorldStage(colorScheme: colorScheme, title: displayPage.artistName,
            tagline: displayPage.tagline ?? "Studio", biography: displayPage.bio ?? studioFallbackBio,
            imageURL: displayPage.heroImageURL?.trimmedNilIfEmpty ?? displayPage.profileImageURL?.trimmedNilIfEmpty)
    }

    private var studioPriceListCard: some View {
        StudioServiceMenu(packages: resolvedStudioPackages, colorScheme: colorScheme)
    }

    private var studioContactActions: some View {
        StudioContactActions(destinations: socialLinks.map { link in
            StudioContactDestination(id: link.title, title: link.title, systemImage: link.systemImage) {
                if link.kind == .youtube {
                    presentSheet(.youTube(SkydownYouTubeVideoItem(id: "artist-\(displayPage.slug)-links-youtube",
                        title: displayPage.artistName, subtitle: link.subtitle, urlString: link.url)))
                } else if let url = URL(string: link.url) { openURL(url) }
            }
        }, colorScheme: colorScheme)
    }

    private var activePresentedSheetBinding: Binding<ArtistPagePresentedSheet?> {
        Binding(
            get: { sheetPresentation.activeItem },
            set: { sheetPresentation.updatePresentedItem($0); if $0 == nil { relatedVideoTrack = nil } }
        )
    }

    private func presentSheet(_ sheet: ArtistPagePresentedSheet) {
        if case .youTube = sheet { audioManager.pause(); pauseHeroMedia() }
        sheetPresentation.request(sheet)
    }

    private func beginEditing() {
        guard canEdit, !isEditorBusy, !isEditing else { return }
        editingBaseProfileImageURL = page.profileImageURL ?? ""
        editingBaseHeroImageURL = page.heroImageURL ?? ""
        editingBaseHeroVideoURL = page.heroVideoURL ?? ""
        temporaryUploadedAssetURLs.removeAll()
        syncDrafts()
        isEditing = true
    }

    private func discardEditing() {
        let cleanupURLs = temporaryUploadedAssetURLs
        temporaryUploadedAssetURLs.removeAll()
        syncDrafts()
        isEditing = false
        isUploadingHeroVideo = false

        guard !cleanupURLs.isEmpty else {
            showToast("Aenderungen verworfen.", style: .info)
            return
        }

        Task {
            for url in cleanupURLs {
                try? await editableImageUploadService.deleteAsset(at: url)
            }

            await MainActor.run {
                showToast("Aenderungen verworfen.", style: .info)
            }
        }
    }

    private func handleEditableImageProvider(
        _ temporaryFileURL: URL?,
        for target: ArtistPageEditableImageTarget
    ) {
        activePresentedSheetBinding.wrappedValue = nil

        guard let temporaryFileURL else {
            return
        }

        Task {
            await MainActor.run {
                activeImageUploadTarget = target
            }
            do {
                let previousURL = currentEditableImageURL(for: target)
                defer { try? FileManager.default.removeItem(at: temporaryFileURL) }
                let data = try await PickedImageUploadPreparation.normalizedJPEGData(fromTemporaryFileURL: temporaryFileURL)
                let url = try await editableImageUploadService.uploadImageData(data)
                await MainActor.run {
                    registerTemporaryAsset(previousURL: previousURL, newURL: url)
                    switch target {
                    case .profile:
                        profileImageURLDraft = url
                    case .hero:
                        heroImageURLDraft = url
                    }
                    showToast("Bild hochgeladen und uebernommen.", style: .success)
                }
            } catch {
                await MainActor.run {
                    showToast("Bild konnte nicht hochgeladen werden: \(error.localizedDescription)", style: .error)
                }
            }

            await MainActor.run {
                activeImageUploadTarget = nil
            }
        }
    }

    private func handleEditableVideoFile(_ temporaryFileURL: URL?) {
        activePresentedSheetBinding.wrappedValue = nil

        guard let temporaryFileURL else {
            return
        }

        Task {
            await MainActor.run {
                isUploadingHeroVideo = true
            }

            do {
                let fileName = temporaryFileURL.lastPathComponent
                let mimeType = (try? temporaryFileURL.resourceValues(forKeys: [.contentTypeKey]).contentType?.preferredMIMEType)
                    ?? "video/mp4"
                let previousURL = heroVideoURLDraft
                let url = try await editableImageUploadService.uploadVideoFile(
                    from: temporaryFileURL,
                    fileName: fileName,
                    mimeType: mimeType
                )

                await MainActor.run {
                    registerTemporaryAsset(previousURL: previousURL, newURL: url)
                    heroVideoURLDraft = url
                    showToast("Hero-Video hochgeladen und uebernommen.", style: .success)
                }
            } catch {
                await MainActor.run {
                    showToast("Hero-Video konnte nicht hochgeladen werden: \(error.localizedDescription)", style: .error)
                }
            }

            try? FileManager.default.removeItem(at: temporaryFileURL)

            await MainActor.run {
                isUploadingHeroVideo = false
            }
        }
    }

    private func currentEditableImageURL(for target: ArtistPageEditableImageTarget) -> String {
        switch target {
        case .profile:
            return profileImageURLDraft
        case .hero:
            return heroImageURLDraft
        }
    }

    private func removeEditableImage(for target: ArtistPageEditableImageTarget) {
        let previousURL = currentEditableImageURL(for: target)
        switch target {
        case .profile:
            profileImageURLDraft = ""
        case .hero:
            heroImageURLDraft = ""
        }

        if temporaryUploadedAssetURLs.contains(previousURL) {
            temporaryUploadedAssetURLs.removeAll { $0 == previousURL }
            Task {
                try? await editableImageUploadService.deleteAsset(at: previousURL)
            }
        }

        showToast("Bild entfernt.", style: .success)
    }

    private func removeHeroVideo() {
        let previousURL = heroVideoURLDraft
        heroVideoURLDraft = ""

        if temporaryUploadedAssetURLs.contains(previousURL) {
            temporaryUploadedAssetURLs.removeAll { $0 == previousURL }
            Task {
                try? await editableImageUploadService.deleteAsset(at: previousURL)
            }
        }

        showToast("Hero-Video entfernt.", style: .success)
    }

    private func registerTemporaryAsset(previousURL: String, newURL: String) {
        guard !newURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }

        if previousURL != newURL {
            temporaryUploadedAssetURLs.removeAll { url in
                if url == previousURL {
                    Task {
                        try? await editableImageUploadService.deleteAsset(at: previousURL)
                    }
                    return true
                }
                return false
            }
        }

        if !temporaryUploadedAssetURLs.contains(newURL) {
            temporaryUploadedAssetURLs.append(newURL)
        }
    }

    private func pauseHeroMedia() {
        heroVideoPlayer.pause()
        heroUserPlayback.pauseForNavigation()
    }

    private func configureHeroVideoPlayer(for urlString: String?, userInitiated: Bool = false) {
        let trimmedURL = urlString?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard let url = URL(string: trimmedURL), !trimmedURL.isEmpty else {
            pauseHeroMedia()
            heroVideoPlayer.replaceCurrentItem(with: nil)
            heroUserPlayback.stop()
            heroUserRequested = false
            return
        }

        if !allowsHeroAutoplay {
            let source = NativeVideoPlaybackPolicy.Identity(id: "artist-hero:\(page.id)", sourceURL: trimmedURL)
            guard userInitiated else {
                heroUserPlayback.pauseForNavigation()
                if !heroUserPlayback.isCurrent(source: source) { heroUserPlayback.stop(); heroUserRequested = false }
                return
            }
            guard SkydownMediaPlaybackCoordinator.shared.isForeground else { return }
            heroUserRequested = heroUserPlayback.play(source: source) != nil
            return
        }

        let currentURL = (heroVideoPlayer.currentItem?.asset as? AVURLAsset)?.url
        if currentURL != url {
            heroVideoPlayer.replaceCurrentItem(with: AVPlayerItem(url: url))
        }
        heroVideoPlayer.isMuted = true
        heroVideoPlayer.play()
    }

    private func heroCard(onOpenWorks: @escaping () -> Void) -> some View {
        ArtistPageWorldHero(
            colorScheme: colorScheme,
            imageURL: displayPage.heroImageURL?.trimmedNilIfEmpty ?? displayPage.profileImageURL?.trimmedNilIfEmpty,
            profileImageURL: displayPage.profileImageURL,
            artistName: displayPage.artistName,
            tagline: displayPage.tagline ?? String(format: AppLocalized.text("artist.profile.fallback", fallback: "%@ Profil"), brand.displayTitle),
            metaLine: heroMetaLine,
            latestReleaseText: latestReleaseText,
            onOpenWorks: onOpenWorks
        )
    }

    private var artistDetailsCard: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingRelaxed) {
            // Moving media has no decorative photograph mask or enclosing clipped panel.
            if displayPage.heroVideoURL?.trimmedNilIfEmpty != nil {
                artistHeroMotionStage
            }
            if displayPage.bio?.trimmedNilIfEmpty != nil || (canEdit && !displayPage.editorUids.isEmpty) {
                artistStoryCard
            }
        }
    }

    private var artistStoryCard: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingRelaxed) {
                if let bio = displayPage.bio?.trimmedNilIfEmpty {
                    SkydownDisclosureSection(
                        title: AppLocalized.text("artist.story.title", fallback: "Behind the sound"),
                        systemImage: "text.alignleft", colorScheme: colorScheme,
                        isExpanded: $showsArtistStory
                    ) {
                        Text(bio)
                            .font(AppTypography.body)
                            .foregroundColor(AppColors.secondaryText(for: colorScheme))
                            .fixedSize(horizontal: false, vertical: true)
                            .textSelection(.enabled)
                    }
                }

                if canEdit && !displayPage.editorUids.isEmpty {
                    Text(
                        "\(displayPage.editorUids.count) Editor\(displayPage.editorUids.count == 1 ? "" : "en")"
                    )
                    .font(.footnote)
                    .foregroundColor(AppColors.secondaryText(for: colorScheme).opacity(0.9))
                }
            }
            .padding(SkydownLayout.panelPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppColors.cardBackground(for: colorScheme))
            .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius, style: .continuous)
                    .stroke(AppColors.accent(for: colorScheme).opacity(0.10), lineWidth: 1)
            )
    }

    private var artistHeroMotionStage: some View {
        // Distinct playable media, not the decorative photograph behind the artist identity.
        Group {
            if allowsHeroAutoplay { ArtistHeroVideoSurface(player: heroVideoPlayer) }
            else {
                ArtistHeroUserPlayback(player: heroUserPlayback.player, hasStarted: heroUserRequested,
                    imageURL: displayPage.heroImageURL ?? displayPage.profileImageURL, colorScheme: colorScheme) {
                        audioManager.pause()
                        configureHeroVideoPlayer(for: displayPage.heroVideoURL, userInitiated: true)
                    }
            }
        }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .frame(height: 200)
            .frame(maxWidth: .infinity)
    }


    private var catalogWorkspace: some View {
        let context = artistCatalogContextID
        return ArtistCatalogWorkspace(contextID: context, colorScheme: colorScheme, videoPresentation: $videoPresentation) { workspace in
            ArtistCatalogSongs(isLoading: catalogSongsLoading, failed: tracksViewModel.errorMessage != nil,
                isEmpty: tracksViewModel.tracks.isEmpty, colorScheme: colorScheme,
                onRetry: {
                    Task {
                        guard artistCatalogContextID == context, !tracksViewModel.isLoading else { return }
                        await tracksViewModel.loadTracks(for: catalogLookupName)
                    }
                }) {
                if let track = loadedFocusTrack { catalogFocusWork(track, context: context) }
            } rows: {
                catalogTrackRows(workspace: workspace, context: context)
            }
        } videos: { presentation in
            ArtistVideoCatalogSection(artistPageID: page.id, model: videoCatalogViewModel,
                artistName: page.artistName, onOpenVideo: {
                    guard artistCatalogContextID == context else { return }
                    audioManager.pause()
                    pauseHeroMedia()
                }, onRetry: onRetrySource, isContextCurrent: { artistCatalogContextID == context }, presentation: presentation)
        }
        .id(context)
    }

    private func catalogTrackRows(workspace: Binding<ArtistCatalogWorkspaceState>, context: String) -> some View {
        let count = workspace.wrappedValue.visibleTrackCount(total: tracksViewModel.tracks.count)
        let visible = Array(tracksViewModel.tracks.prefix(count))
        return VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
            ForEach(Array(visible.enumerated()), id: \.1.trackId) { index, track in
                minimalTrackRow(track: track)
                if index < visible.count - 1 { Divider() }
            }
            SkydownActionGroup {
                if tracksViewModel.tracks.count > count {
                    SkydownBrandActionButton(title: AppLocalized.text("artist.workspace.more", fallback: "More songs"),
                        systemImage: "chevron.down", accent: artistAccent, colorScheme: colorScheme, role: .muted) {
                        guard artistCatalogContextID == context else { return }
                        workspace.wrappedValue.showMore(total: tracksViewModel.tracks.count)
                    }
                    .accessibilityIdentifier("artist.tracks.expand")
                }
                if workspace.wrappedValue.trackLimit > 4 {
                    SkydownBrandActionButton(title: AppLocalized.text("artist.workspace.fewer", fallback: "Fewer songs"),
                        systemImage: "chevron.up", accent: artistAccent, colorScheme: colorScheme, role: .muted) {
                        guard artistCatalogContextID == context else { return }
                        workspace.wrappedValue.showFewer()
                    }
                    .accessibilityIdentifier("artist.tracks.collapse")
                }
            }
        }
    }

    private func catalogFocusWork(_ track: Track, context: String) -> some View {
        let selected = audioManager.isSelected(track, artist: catalogLookupName)
        let original = ArtistCatalogFocusSource.originalURL(track)
        return MusicFocusWork(track: ArtistCatalogFocusSource.presentation(track), artist: page.artistName,
            isRequested: selected && !audioManager.playbackFailed,
            isPlaying: selected && audioManager.isPlaying, needsRetry: selected && audioManager.playbackFailed,
            colorScheme: colorScheme, onActivate: { activateCatalogTrack(track, context: context) },
            onOpenOriginal: original.map { url in
                { openCatalogOriginal(track, url: url, context: context, destination: ArtistCatalogFocusSource.originalURL) }
            }, isPaused: selected && audioManager.isPaused)
            .accessibilityIdentifier("artist.catalog.focus")
    }

    private func currentCatalogTrack(_ proposed: Track, context: String) -> Track? {
        guard artistCatalogContextID == context else { return nil }
        guard !catalogSongsLoading, tracksViewModel.errorMessage == nil,
              let current = SongVideoHandoff.currentTrack(proposed, in: tracksViewModel.tracks) else {
            showCatalogSourceChanged()
            return nil
        }
        return current
    }

    private func activateCatalogTrack(_ proposed: Track, context: String) {
        guard let current = currentCatalogTrack(proposed, context: context), current.audioPreviewURL != nil else { return }
        isMiniBarDismissed = false
        selectedTrackID = current.trackId
        pauseHeroMedia()
        audioManager.playPreview(for: current, artist: catalogLookupName)
    }

    private func openCatalogOriginal(_ proposed: Track, url: URL, context: String, destination: (Track) -> URL?) {
        guard let current = currentCatalogTrack(proposed, context: context) else { return }
        guard destination(current) == url else { showCatalogSourceChanged(); return }
        audioManager.pause()
        pauseHeroMedia()
        openURL(url)
    }

    private func showCatalogSourceChanged() {
        toastMessage = AppLocalized.text("artist.workspace.source_changed",
            fallback: "The song source changed. Please choose it again.")
        toastStyle = .info
        showToast = true
    }

    private func minimalTrackRow(track: Track) -> some View {
        let isSelected = audioManager.isSelected(track, artist: catalogLookupName)
        let hasActiveRequest = isSelected && !audioManager.playbackFailed
        let needsRetry = isSelected && audioManager.playbackFailed
        let hasPreview = track.audioPreviewURL != nil
        let context = artistCatalogContextID
        let relatedVideos = videoCatalogViewModel.artistPageID == page.id && !videoCatalogViewModel.isLoading && !videoCatalogViewModel.failed
            ? videoCatalogViewModel.videos(matchingTrackTitle: track.trackName) : []
        return MusicPreviewTrackRow(
            title: track.trackName, collection: track.collectionName ?? displayPage.artistName,
            imageURL: track.artworkUrl100, hasPreview: hasPreview,
            isRequested: hasActiveRequest, isPlaying: hasActiveRequest && audioManager.isPlaying,
            needsRetry: needsRetry, colorScheme: colorScheme,
            onActivate: { activateCatalogTrack(track, context: context) },
            onOpenOriginal: spotifyURL(for: track).map { url in
                { openCatalogOriginal(track, url: url, context: context, destination: { spotifyURL(for: $0) }) }
            },
            relatedVideoCount: relatedVideos.count,
            onOpenRelatedVideo: relatedVideos.first?.youTubeItem.map { item in
                { presentRelatedVideo(item, for: track, context: context) }
            },
            relatedVideoItems: relatedVideos.compactMap(\.youTubeItem),
            relatedVideoSelection: videoPresentation.selection,
            relatedVideoWindow: $videoPresentation.relatedWindow(for: "track:\(track.trackId)"),
            onSelectRelatedVideo: { presentRelatedVideo($0, for: track, context: context) }, isPaused: isSelected && audioManager.isPaused
        )
        .accessibilityIdentifier("artist.track.preview.\(track.trackId)")
    }

    private func presentRelatedVideo(_ item: SkydownYouTubeVideoItem, for track: Track, context: String) {
        guard artistCatalogContextID == context else { return }
        guard sheetPresentation.activeItem == nil else { return }
        guard !tracksViewModel.isLoading, videoCatalogViewModel.artistPageID == page.id,
              !videoCatalogViewModel.isLoading, !videoCatalogViewModel.failed,
              let current = SongVideoHandoff.resolve(video: item, track: track,
                currentTracks: tracksViewModel.tracks, songs: videoCatalogViewModel.songs) else {
            toastMessage = AppLocalized.text("video.selection.source_changed", fallback: "Die Videoquelle hat sich geändert. Bitte erneut auswählen.")
            toastStyle = .info; showToast = true
            return
        }
        relatedVideoTrack = track
        videoPresentation.enter(artistPageID: page.id)
        videoPresentation.selection.select(id: current.id, url: current.urlString)
        presentSheet(.youTube(current))
    }

    private func validateRelatedVideo() {
        videoPresentation.selection.reconcile(sources: videoCatalogViewModel.songs.flatMap(\.videos).compactMap(\.youTubeItem).map { ($0.id, $0.urlString) },
            settled: videoCatalogViewModel.artistPageID == page.id && !videoCatalogViewModel.isLoading && !videoCatalogViewModel.failed)
        guard let track = relatedVideoTrack, case .youTube(let item) = sheetPresentation.activeItem,
              !tracksViewModel.isLoading, tracksViewModel.errorMessage == nil, !videoCatalogViewModel.isLoading,
              !videoCatalogViewModel.failed, videoCatalogViewModel.artistPageID == page.id else { return }
        if SongVideoHandoff.resolve(video: item, track: track, currentTracks: tracksViewModel.tracks,
            songs: videoCatalogViewModel.songs) == nil { closeRelatedVideo() }
    }

    private func closeRelatedVideo() {
        guard relatedVideoTrack != nil else { return }
        relatedVideoTrack = nil
        sheetPresentation = .init()
    }

    private var linksCard: some View {
        let primaryConnectLinks = socialLinks.filter { $0.kind == .instagram || $0.kind == .spotify }
        let secondaryConnectLinks = socialLinks.filter { $0.kind != .instagram && $0.kind != .spotify }

        return VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingRelaxed) {
            ArtistSectionBanner(
                title: "Connect",
                subtitle: "Instagram, Spotify, YouTube",
                icon: "arrow.up.forward.square",
                colorScheme: colorScheme,
                accent: artistSecondaryAccent,
                tag: socialLinks.isEmpty ? "—" : "\(socialLinks.count) LINKS"
            )

            if socialLinks.isEmpty {
                ArtistSupportMessage(
                    message: "Noch keine Links im Profil.",
                    colorScheme: colorScheme,
                    accent: artistSecondaryAccent
                )
            } else {
                if !primaryConnectLinks.isEmpty {
                    SkydownActionGroup {
                        ForEach(primaryConnectLinks) { link in
                            SkydownPremiumLinkSurface(
                                title: link.title,
                                systemImage: link.systemImage,
                                tint: link.tint,
                                colorScheme: colorScheme
                            ) {
                                if let url = URL(string: link.url) {
                                    openURL(url)
                                }
                            }
                        }
                    }
                }

                ForEach(secondaryConnectLinks) { link in
                    SkydownPremiumInlineSurface(
                        colorScheme: colorScheme,
                        accent: link.tint,
                        action: {
                            if link.kind == .youtube {
                                presentSheet(.youTube(SkydownYouTubeVideoItem(
                                    id: "artist-\(displayPage.slug)-links-youtube",
                                    title: displayPage.artistName,
                                    subtitle: link.subtitle,
                                    urlString: link.url
                                )))
                            } else if let url = URL(string: link.url) {
                                openURL(url)
                            }
                        }
                    ) {
                        HStack(spacing: SkydownLayout.stackSpacingCompact) {
                            Image(systemName: link.systemImage)
                                .font(.headline.weight(.bold))
                                .foregroundColor(link.tint)
                                .frame(width: 28)

                            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingTick) {
                                Text(link.title)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundColor(AppColors.text(for: colorScheme))
                                Text(link.subtitle)
                                    .font(.footnote)
                                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
                                    .lineLimit(1)
                            }

                            Spacer()

                            Image(systemName: "arrow.up.forward.square")
                                .font(.footnote.weight(.bold))
                                .foregroundColor(AppColors.secondaryText(for: colorScheme))
                        }
                    }
                }
            }
        }
        .padding(SkydownLayout.cardPadding)
        .skydownPanelSurface(
            colorScheme: colorScheme,
            accent: AppColors.accent(for: colorScheme),
            cornerRadius: SkydownLayout.cardCornerRadius
        )
    }

    private var editorCard: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
            ArtistSectionBanner(
                title: "Artist Page bearbeiten",
                subtitle: "Vorschau bis Speichern",
                icon: "slider.horizontal.3",
                colorScheme: colorScheme,
                accent: artistSecondaryAccent,
                tag: authManager.userSession?.isPlatformOwner == true ? "VERWALTUNG" : "DEINE ARTIST-SEITE"
            )

            ArtistPageInputField(
                title: "Kurzzeile",
                text: $taglineDraft,
                placeholder: "z. B. Rap, Melodic, 22",
                colorScheme: colorScheme
            )

            if brand == .zweizwei && authManager.userSession?.isPlatformOwner == true {
                ArtistPageInputField(
                    title: "Artist-Name (22)",
                    text: $artistNameDraft,
                    placeholder: "z. B. JANNO",
                    colorScheme: colorScheme
                )
                Text("Aendert Anzeigenamen und Artist-Page-Adresse.")
                    .font(.caption)
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
            }

            ArtistPageMultilineInput(
                title: "Bio",
                text: $bioDraft,
                placeholder: "Kurze repraesentative Beschreibung fuer den Artist.",
                colorScheme: colorScheme
            )

            EditableImageField(
                title: "Profilbild",
                imageURL: $profileImageURLDraft,
                colorScheme: colorScheme,
                isUploading: activeImageUploadTarget == .profile,
                uploadStatusText: "Profilbild wird fuer die Artist-Seite uebernommen.",
                onPickImage: { presentSheet(.editableImage(.profile)) },
                onRemoveImage: { removeEditableImage(for: .profile) }
            )

            EditableImageField(
                title: "Hero-Bild",
                imageURL: $heroImageURLDraft,
                colorScheme: colorScheme,
                isUploading: activeImageUploadTarget == .hero,
                uploadStatusText: "Hero-Bild wird fuer die Artist-Seite uebernommen.",
                onPickImage: { presentSheet(.editableImage(.hero)) },
                onRemoveImage: { removeEditableImage(for: .hero) }
            )

            EditableVideoField(
                title: "Hero-Video",
                videoURL: $heroVideoURLDraft,
                colorScheme: colorScheme,
                isUploading: isUploadingHeroVideo,
                uploadStatusText: "Hero-Video wird als Motion-Stage vorbereitet.",
                accessibilityIDPrefix: "artist.page.hero_video",
                onPickVideo: { presentSheet(.editableVideo) },
                onRemoveVideo: removeHeroVideo
            )

            if isUITestMode {
                SkydownBrandActionButton(
                    title: "Hero-Video Fixture",
                    systemImage: "video.fill",
                    accent: artistSecondaryAccent,
                    colorScheme: colorScheme,
                    isEnabled: !isUploadingHeroVideo && !isSaving,
                    font: .subheadline.weight(.semibold),
                    cornerRadius: SkydownLayout.denseRadius,
                    verticalPadding: 11,
                    action: { Task { await uploadHeroVideoFixture() } }
                )
                .accessibilityIdentifier("ui_test.artist.hero_video.upload_fixture")
            }

            ArtistPageInputField(
                title: "Instagram",
                text: $instagramURLDraft,
                placeholder: "https://instagram.com/...",
                colorScheme: colorScheme
            )

            ArtistPageInputField(
                title: "Spotify",
                text: $spotifyURLDraft,
                placeholder: "https://open.spotify.com/artist/...",
                colorScheme: colorScheme
            )

            ArtistPageInputField(
                title: "YouTube",
                text: $youtubeURLDraft,
                placeholder: "https://youtube.com/...",
                colorScheme: colorScheme
            )

            if allowsStudioPriceEditing {
                ArtistPageMultilineInput(
                    title: "Studio-Preisliste",
                    text: $studioPriceListDraft,
                    placeholder: "Je Zeile: Titel | Detail | Preis",
                    colorScheme: colorScheme
                )
            }
        }
        .padding(SkydownLayout.cardPadding)
        .skydownPanelSurface(
            colorScheme: colorScheme,
            accent: AppColors.spotify(for: colorScheme),
            cornerRadius: SkydownLayout.cardCornerRadius
        )
    }

    private func uploadHeroVideoFixture() async {
        guard canEdit else { return }
        isUploadingHeroVideo = true
        defer { isUploadingHeroVideo = false }

        if UITestRuntime.usesIsolatedAuthService {
            let previousURL = heroVideoURLDraft
            let url = "https://ui-tests.skydown.local/assets/artist-hero-video-fixture.mp4"
            registerTemporaryAsset(previousURL: previousURL, newURL: url)
            heroVideoURLDraft = url
            showToast("Hero-Video vorbereitet.", style: .success)
            return
        }

        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("ui-test-hero-video")
            .appendingPathExtension("mp4")

        do {
            try ArtistPageUITestFixtures.sampleMP4.write(to: tempURL, options: [.atomic])
            let previousURL = heroVideoURLDraft
            let url = try await editableImageUploadService.uploadVideoFile(
                from: tempURL,
                fileName: "fixture.mp4",
                mimeType: "video/mp4"
            )
            registerTemporaryAsset(previousURL: previousURL, newURL: url)
            heroVideoURLDraft = url
            showToast("Hero-Video vorbereitet.", style: .success)
        } catch {
            showToast("Fixture Upload fehlgeschlagen: \(error.localizedDescription)", style: .error)
        }

        try? FileManager.default.removeItem(at: tempURL)
    }

    private var socialLinks: [ArtistPageSocialLink] {
        var links: [ArtistPageSocialLink] = []

        let resolvedInstagramURL = pageForConnect.instagramURL?.trimmingCharacters(in: .whitespacesAndNewlines)
        let instagramURL = (resolvedInstagramURL?.isEmpty == false)
            ? resolvedInstagramURL
            : (isNicmaStudioPage ? nicmaInstagramDestination.urlString : nil)

        if let instagramURL, !instagramURL.isEmpty {
            links.append(
                ArtistPageSocialLink(
                    kind: .instagram,
                    title: "Instagram",
                    subtitle: pageForConnect.artistName,
                    url: instagramURL,
                    systemImage: "camera.circle.fill",
                    tint: AppColors.instagramStart(for: colorScheme),
                    backgroundColor: AppColors.instagramStart(for: colorScheme),
                    foregroundColor: .white
                )
            )
        }

        if let spotifyURL = pageForConnect.spotifyURL?.trimmingCharacters(in: .whitespacesAndNewlines), !spotifyURL.isEmpty {
            links.append(
                ArtistPageSocialLink(
                    kind: .spotify,
                    title: "Spotify",
                    subtitle: "Artist Profil",
                    url: spotifyURL,
                    systemImage: "music.note",
                    tint: AppColors.spotify(for: colorScheme),
                    backgroundColor: AppColors.spotifySurface(for: colorScheme),
                    foregroundColor: AppColors.spotify(for: colorScheme)
                )
            )
        }

        if let youtubeURL = pageForConnect.youtubeURL?.trimmingCharacters(in: .whitespacesAndNewlines), !youtubeURL.isEmpty {
            links.append(
                ArtistPageSocialLink(
                    kind: .youtube,
                    title: "YouTube",
                    subtitle: "Videos & Releases",
                    url: youtubeURL,
                    systemImage: "play.rectangle.fill",
                    tint: AppColors.youtube(for: colorScheme),
                    backgroundColor: AppColors.youtube(for: colorScheme),
                    foregroundColor: .white
                )
            )
        }

        return links
    }

    private func syncDrafts() {
        artistNameDraft = page.artistName
        taglineDraft = page.tagline ?? ""
        bioDraft = page.bio ?? ""
        profileImageURLDraft = page.profileImageURL ?? ""
        heroImageURLDraft = page.heroImageURL ?? ""
        heroVideoURLDraft = page.heroVideoURL ?? ""
        instagramURLDraft = page.instagramURL ?? ""
        spotifyURLDraft = page.spotifyURL ?? ""
        youtubeURLDraft = page.youtubeURL ?? ""
        studioPriceListDraft = page.studioPriceList
            .map { "\($0.title) | \($0.detail) | \($0.price)" }
            .joined(separator: "\n")
    }

    private func savePage() async {
        guard canEdit, isEditing, !isEditorBusy else { return }
        guard authManager.userSession?.isPlatformOwner == true ||
                artistNameDraft.trimmingCharacters(in: .whitespacesAndNewlines) == page.artistName else {
            showToast("Nur der Owner kann den Namen und die Adresse der Artist-Seite ändern.", style: .error)
            return
        }
        isSaving = true
        defer { isSaving = false }

        do {
            let normalizedArtistName: String = {
                let candidate = artistNameDraft.trimmingCharacters(in: .whitespacesAndNewlines)
                if candidate.isEmpty { return routeArtistName }
                return String(candidate.prefix(64)).trimmingCharacters(in: .whitespacesAndNewlines)
            }()
            let updatedPage = ArtistPage(
                id: page.id,
                brand: page.brand,
                artistName: normalizedArtistName,
                tagline: taglineDraft.trimmedNilIfEmpty,
                bio: bioDraft.trimmedNilIfEmpty,
                profileImageURL: profileImageURLDraft.trimmedNilIfEmpty,
                heroImageURL: heroImageURLDraft.trimmedNilIfEmpty,
                heroVideoURL: heroVideoURLDraft.trimmedNilIfEmpty,
                instagramURL: instagramURLDraft.trimmedNilIfEmpty,
                spotifyURL: spotifyURLDraft.trimmedNilIfEmpty,
                youtubeURL: youtubeURLDraft.trimmedNilIfEmpty,
                studioPriceList: allowsStudioPriceEditing ? parseStudioPriceItems(from: studioPriceListDraft) : page.studioPriceList,
                editorUids: page.editorUids,
                createdAt: page.createdAt,
                updatedAt: .now,
                isPlaceholder: false,
                mutationVersion: page.mutationVersion, catalogArtistNames: page.catalogArtistNames
            )

            let didRenameArtist = page.artistName.trimmingCharacters(in: .whitespacesAndNewlines)
                != updatedPage.artistName.trimmingCharacters(in: .whitespacesAndNewlines)
            if didRenameArtist {
                try await store.renameAndSave(previousPage: page, updatedPage: updatedPage)
            } else {
                try await store.save(updatedPage)
            }

            let savedAssetURLs = Set([
                updatedPage.profileImageURL,
                updatedPage.heroImageURL,
                updatedPage.heroVideoURL
            ].compactMap { $0?.trimmedNilIfEmpty })

            let cleanupURLs = Set(
                [
                    editingBaseProfileImageURL.trimmedNilIfEmpty,
                    editingBaseHeroImageURL.trimmedNilIfEmpty,
                    editingBaseHeroVideoURL.trimmedNilIfEmpty
                ]
                .compactMap { $0 }
                .filter { !savedAssetURLs.contains($0) }
                + temporaryUploadedAssetURLs.filter { !savedAssetURLs.contains($0) }
            )

            for url in cleanupURLs {
                try? await editableImageUploadService.deleteAsset(at: url)
            }

            temporaryUploadedAssetURLs.removeAll()
            editingBaseProfileImageURL = updatedPage.profileImageURL ?? ""
            editingBaseHeroImageURL = updatedPage.heroImageURL ?? ""
            editingBaseHeroVideoURL = updatedPage.heroVideoURL ?? ""
            isEditing = false
            if didRenameArtist {
                showToast("Artist umbenannt: \(updatedPage.artistName)", style: .success)
            } else {
                showToast("Artist-Seite gespeichert.", style: .success)
            }
            if didRenameArtist {
                if let onBack {
                    onBack()
                } else {
                    dismiss()
                }
            }
        } catch {
            showToast(error.localizedDescription, style: .error)
        }
    }

    private func showToast(_ message: String, style: ToastStyle) {
        toastMessage = message
        toastStyle = style
        showToast = true
    }

}

private func parseStudioPriceItems(from rawValue: String) -> [StudioPriceItem] {
    rawValue
        .split(whereSeparator: \.isNewline)
        .compactMap { line -> StudioPriceItem? in
            let parts = line
                .split(separator: "|", omittingEmptySubsequences: false)
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            guard parts.count >= 3 else { return nil }
            let title = parts[0]
            let detail = parts[1]
            let price = parts.dropFirst(2).joined(separator: " | ")
            guard !title.isEmpty, !detail.isEmpty, !price.isEmpty else { return nil }
            return StudioPriceItem(title: title, detail: detail, price: price)
        }
}

private enum ArtistPageEditableImageTarget: String, Identifiable, Equatable {
    case profile
    case hero

    var id: String { rawValue }
}

private enum ArtistPagePresentedSheet: Identifiable, Equatable {
    case youTube(SkydownYouTubeVideoItem)
    case editableImage(ArtistPageEditableImageTarget)
    case editableVideo

    var id: String {
        switch self {
        case .youTube(let item):
            return "youtube-\(item.id)"
        case .editableImage(let target):
            return "editable-image-\(target.rawValue)"
        case .editableVideo:
            return "editable-video"
        }
    }
}

private struct ArtistPageSocialLink: Identifiable {
    enum Kind {
        case instagram
        case spotify
        case youtube
    }

    let id = UUID()
    let kind: Kind
    let title: String
    let subtitle: String
    let url: String
    let systemImage: String
    let tint: Color
    let backgroundColor: Color
    let foregroundColor: Color
}

private struct ArtistPageBadge: View {
    let text: String
    let colorScheme: ColorScheme

    var body: some View {
        SkydownMetaLabel(
            text: text,
            tint: AppColors.text(for: colorScheme)
        )
    }
}

private struct ArtistSectionBanner: View {
    let title: String
    var subtitle: String? = nil
    let icon: String
    let colorScheme: ColorScheme
    let accent: Color
    let tag: String

    var body: some View {
        HStack(alignment: .top, spacing: SkydownLayout.stackSpacingCompact) {
            ZStack {
                RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous)
                    .fill(accent.opacity(colorScheme == .dark ? 0.20 : 0.14))
                    .frame(width: 44, height: 44)

                Image(systemName: icon)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(accent)
            }

            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
                Text(title)
                    .font(AppTypography.cardTitle)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                    .foregroundColor(AppColors.text(for: colorScheme))

                if let subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.footnote.weight(.medium))
                        .foregroundColor(AppColors.secondaryText(for: colorScheme))
                        .lineSpacing(2)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            SkydownMetaLabel(
                text: tag,
                tint: accent
            )
        }
    }
}

private struct ArtistSupportMessage: View {
    let message: String
    let colorScheme: ColorScheme
    let accent: Color

    var body: some View {
        HStack(alignment: .top, spacing: SkydownLayout.stackSpacingCompact) {
            Circle()
                .fill(accent.opacity(colorScheme == .dark ? 0.24 : 0.16))
                .frame(width: 34, height: 34)
                .overlay(
                    Image(systemName: "sparkles")
                        .font(.caption.weight(.bold))
                        .foregroundColor(accent)
                )

            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingSubtle) {
                Text(message)
                    .font(AppTypography.body)
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                    .lineSpacing(2)
            }

            Spacer(minLength: 0)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius, style: .continuous)
                .fill(AppColors.secondaryBackground(for: colorScheme))
        )
        .overlay(
            RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius, style: .continuous)
                .stroke(accent.opacity(0.18), lineWidth: 1)
        )
    }
}

private struct ArtistHeroVideoSurface: UIViewRepresentable {
    let player: AVPlayer

    func makeUIView(context: Context) -> ArtistHeroVideoPlayerView {
        let view = ArtistHeroVideoPlayerView()
        view.playerLayer.videoGravity = .resizeAspectFill
        view.playerLayer.player = player
        return view
    }

    func updateUIView(_ uiView: ArtistHeroVideoPlayerView, context: Context) {
        uiView.playerLayer.player = player
    }
}

private final class ArtistHeroVideoPlayerView: UIView {
    override class var layerClass: AnyClass {
        AVPlayerLayer.self
    }

    var playerLayer: AVPlayerLayer {
        layer as! AVPlayerLayer
    }
}

private struct ArtistInfoMetric: View {
    let title: String
    let value: String
    let colorScheme: ColorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingTick) {
            Text(title.uppercased())
                .font(.caption2.weight(.bold))
                .foregroundColor(AppColors.secondaryText(for: colorScheme))

            Text(value)
                .font(.subheadline.weight(.bold))
                .foregroundColor(AppColors.text(for: colorScheme))
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 11)
        .background(
            RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous)
                .fill(AppColors.secondaryBackground(for: colorScheme))
        )
    }
}

private struct ArtistPageInputField: View {
    let title: String
    @Binding var text: String
    let placeholder: String
    let colorScheme: ColorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(AppColors.text(for: colorScheme))

            TextField(placeholder, text: $text)
                .textInputAutocapitalization(.never)
                .padding(.horizontal, 14)
                .padding(.vertical, 14)
                .background(AppColors.secondaryBackground(for: colorScheme))
                .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous))
        }
    }
}

private struct ArtistPageMultilineInput: View {
    let title: String
    @Binding var text: String
    let placeholder: String
    let colorScheme: ColorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(AppColors.text(for: colorScheme))

            ZStack(alignment: .topLeading) {
                if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text(placeholder)
                        .font(.body)
                        .foregroundColor(AppColors.secondaryText(for: colorScheme))
                        .padding(.horizontal, 18)
                        .padding(.vertical, SkydownLayout.cardPadding)
                }

                TextEditor(text: $text)
                    .scrollContentBackground(.hidden)
                    .frame(minHeight: 120)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(AppColors.secondaryBackground(for: colorScheme))
                    .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous))
            }
        }
    }
}

private extension String {
    var trimmedNilIfEmpty: String? {
        let trimmed = trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}

private enum ArtistPageUITestFixtures {
    // Minimal MP4 bytes. Signature validity is not required for storage upload tests.
    static let sampleMP4: Data = Data(
        base64Encoded: "AAAAHGZ0eXBpc29tAAAAAGlzb21pc28yYXZjMW1wNDEAAAAIZnJlZQAAABxtZGF0AAAAAA=="
    ) ?? Data([0x00])
}
