// swiftlint:disable file_length
//
//  VideoHubView.swift
//  Skydown App
//
//  Created by Codex on 27.03.26.
//

import AVFoundation
import AVKit
import SwiftUI
import UIKit
import WebKit

private enum VideoHubSectionAnchor: String {
    case player
    case equipment
    case collaborations
}

struct VideoHubView: View {
    @EnvironmentObject private var authManager: AuthManager
    @EnvironmentObject private var musicPreview: MusicPreviewSession
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ObservedObject private var screenHeaderSettingsStore = ScreenHeaderSettingsStore.shared
    @ObservedObject private var artistPagesStore = ArtistPagesStore.shared
    @StateObject private var viewModel = SkydownVideoHubViewModel()
    @StateObject private var playbackManager = VideoPlaybackManager()
    @State private var showingUploadComposer = false
    @State private var sheetPresentation = SkydownQueuedPresentation<VideoHubPresentedSheet>()
    @State private var showingReelViewer = false
    @State private var reelVideos: [SkydownVideoHubItem] = []
    @State private var selectedVideoID: String?
    @State private var selectedVideoUnavailable = false
    @State private var hasHandledInitialSelection = false
    @State private var showingAdminEditor = false
    @State private var editingVideoID: String?
    @State private var selectedEquipmentItem: SkydownVideoEquipmentItem?
    @State private var showsEquipment = false
    @State private var showsClipSelection = false
    @State private var clipPage = 0
    @State private var catalogQuery = VideoCatalogQuery()
    @State private var catalogSearchSnapshot = VideoCatalogSearchSnapshot()
    @State private var artistPresentation = ArtistMediaPresentationState()
    @State private var artistContextObservation: NSObjectProtocol?
    @State private var catalogAccountID: String?
    @State private var adminCatalogPage = 0
    @State private var showsCollaborations = false
    @State private var collaborationSearch = ""
    @State private var collaborationDiscipline: CollaborationDiscipline?
    @State private var originalViewerTarget: VideoOriginalViewerTarget?
    @Namespace private var heroNamespace
    /// Quelle des laufenden Hero-Moments (Karte, Bühne oder Hero); nil = normale Präsentation.
    @State private var heroSourceID: String?
    let onBack: (() -> Void)?
    private let initialSelectedVideoID: String?
    private let autoplayInitialSelection: Bool

    init(
        onBack: (() -> Void)? = nil,
        initialSelectedVideoID: String? = nil,
        autoplayInitialSelection: Bool = false
    ) {
        self.onBack = onBack
        self.initialSelectedVideoID = initialSelectedVideoID
        self.autoplayInitialSelection = autoplayInitialSelection
        let initialID = initialSelectedVideoID?.trimmingCharacters(in: .whitespacesAndNewlines)
        _selectedVideoID = State(initialValue: initialID.flatMap { $0.isEmpty ? nil : $0 })
    }

    private var selectedVideo: SkydownVideoHubItem? {
        guard !selectedVideoUnavailable else { return nil }
        return viewModel.videos.first { $0.id == selectedVideoID }
    }

    private var selectedVideoIndex: Int {
        guard let selectedVideo else { return 0 }
        return reelVideos.firstIndex { $0.id == selectedVideo.id } ?? 0
    }

    private var catalogArtistIndex: VideoCatalogArtistIndex { catalogSearchSnapshot.index }
    private var catalogResults: [SkydownVideoHubItem] { catalogQuery.results(in: viewModel.videos, artistIndex: catalogArtistIndex) }
    private var clipPageCount: Int { max(1, (catalogResults.count + 5) / 6) }
    private var currentClipPage: Int { min(clipPage, clipPageCount - 1) }

    var body: some View {
        let presentedArtistID = artistPresentation.presentationID
        return ScrollViewReader { scrollProxy in
            ScrollView {
                VStack(alignment: .leading, spacing: SkydownLayout.sectionSpacing) {
                    heroCard(
                        onOpenVideos: {
                            openVideoPlayer()
                        },
                        onOpenEquipment: {
                            showsEquipment = true
                            let scrollAnimation = SkydownMotion.preferredSmoothScroll(accessibilityReduceMotion: reduceMotion)
                            withAnimation(scrollAnimation) {
                                scrollProxy.scrollTo(VideoHubSectionAnchor.equipment.rawValue, anchor: .top)
                            }
                        },
                        onOpenCollaborations: {
                            showsCollaborations = true
                            let scrollAnimation = SkydownMotion.preferredSmoothScroll(accessibilityReduceMotion: reduceMotion)
                            withAnimation(scrollAnimation) {
                                scrollProxy.scrollTo(VideoHubSectionAnchor.collaborations.rawValue, anchor: .top)
                            }
                        }
                    )
                    if !viewModel.videos.isEmpty {
                        VideoCatalogControls(query: $catalogQuery, videos: viewModel.videos,
                            artistIndex: catalogArtistIndex,
                            resultCount: catalogResults.count, colorScheme: colorScheme,
                            onBrowseRequested: { showsClipSelection = true })
                    }
                    playerCard
                        .id(VideoHubSectionAnchor.player.rawValue)
                    if !viewModel.videos.isEmpty {
                        SkydownDisclosureSection(
                            title: AppLocalized.text("video.selection.title", fallback: "Choose a film"),
                            systemImage: "film.stack", colorScheme: colorScheme,
                            isExpanded: $showsClipSelection,
                            summary: selectedVideo?.title
                        ) {
                            LazyVStack(alignment: .leading, spacing: 0) {
                                if catalogResults.isEmpty {
                                    SkydownStatePanel(title: AppLocalized.text("video.catalog.empty", fallback: "Keine passenden Videos"),
                                        message: AppLocalized.text("video.catalog.empty_hint", fallback: "Ändere deine Suche oder setze die Filter zurück."),
                                        colorScheme: colorScheme, systemImage: "magnifyingglass",
                                        actionTitle: AppLocalized.text("video.catalog.reset", fallback: "Filter zurücksetzen"),
                                        action: { catalogQuery = .init() }, statusIndicator: AnyView(
                                            SkydownLottieAccent(kind: .guidance, tint: AppColors.accent(for: colorScheme))
                                                .frame(width: 24, height: 24)))
                                }
                                ForEach(Array(catalogResults.dropFirst(currentClipPage * 6).prefix(6))) { video in
                                    VideoClipSelectionRow(
                                        title: video.title, project: video.catalogChannel.isEmpty ? video.projectName : video.catalogChannel,
                                        isSelected: selectedVideo?.id == video.id,
                                        colorScheme: colorScheme,
                                        onSelect: {
                                            guard selectVideo(video) else { return }
                                            showsClipSelection = false
                                            withAnimation(SkydownMotion.preferredSmoothScroll(accessibilityReduceMotion: reduceMotion)) {
                                                scrollProxy.scrollTo(VideoHubSectionAnchor.player.rawValue, anchor: .top)
                                            }
                                        }
                                    )
                                    .accessibilityIdentifier("video.clip.select.\(video.id)")
                                }
                                if clipPageCount > 1 {
                                    SkydownPageControls(page: $clipPage, pageCount: clipPageCount)
                                }
                            }
                        }
                        .accessibilityIdentifier("video.clip.selection")
                    }
                    // Phase 8: eine durchgehende Zeilengruppe – keine doppelten Linien mit Leerraum dazwischen.
                    VStack(alignment: .leading, spacing: 0) {
                    NavigationLink {
                        ProductionPackageView()
                    } label: {
                        HStack(spacing: SkydownLayout.stackSpacingMicro) {
                            Image(systemName: "movieclapper").foregroundStyle(AppColors.accent(for: colorScheme))
                                .accessibilityHidden(true)
                            Text(AppLocalized.text("video.production.open", fallback: "Filmproduktion entdecken").uppercased())
                                .font(SkydownDisclosureTokens(colorScheme: colorScheme).titleFont)
                                .tracking(SkydownDisclosureTokens(colorScheme: colorScheme).titleTracking)
                                .foregroundStyle(AppColors.text(for: colorScheme))
                            Spacer(minLength: 0)
                            Image(systemName: "chevron.right").font(.footnote.weight(.semibold))
                                .foregroundStyle(AppColors.secondaryText(for: colorScheme)).accessibilityHidden(true)
                        }
                        .frame(maxWidth: .infinity, minHeight: SkydownDisclosureTokens(colorScheme: colorScheme).headerMinimumHeight)
                        .padding(.vertical, SkydownDisclosureTokens(colorScheme: colorScheme).inset * 0.75)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("video.production.open")
                    .skydownTactileAction()

                    SkydownDisclosureSection(
                        title: AppLocalized.text("video.compact.equipment", fallback: "Equipment & setup"),
                        systemImage: "camera",
                        colorScheme: colorScheme,
                        isExpanded: $showsEquipment
                    ) {
                        VideoEquipmentCard(
                            colorScheme: colorScheme,
                            items: viewModel.publicConfig.equipmentItems,
                            onSelectItem: { item in
                                selectedEquipmentItem = item
                            }
                        )
                    }
                    .id(VideoHubSectionAnchor.equipment.rawValue)
                    SkydownDisclosureSection(
                        title: AppLocalized.text("video.compact.collaborations", fallback: "Collaborations & projects"),
                        systemImage: "person.2",
                        colorScheme: colorScheme,
                        isExpanded: $showsCollaborations
                    ) {
                        collaborationsCard
                    }
                    .id(VideoHubSectionAnchor.collaborations.rawValue)
                    }

                    if viewModel.isAdmin {
                        adminToolsCard
                    }
                }
                .padding(.horizontal, SkydownLayout.screenHorizontalPadding)
                .padding(.top, SkydownLayout.screenTopPadding)
                .padding(.bottom, SkydownLayout.screenBottomPadding + SkydownLayout.reelClearance + (viewModel.isAdmin ? 56 : 0))
            }
        }
        .overlay(alignment: .bottomTrailing) {
            if viewModel.isAdmin {
                VideoHubQuickActionDock(
                    colorScheme: colorScheme,
                    isUploadOpen: showingAdminEditor && showingUploadComposer
                ) {
                    editingVideoID = nil
                    showingUploadComposer = true
                    showingAdminEditor = true
                }
                .padding(.trailing, SkydownLayout.screenHorizontalPadding)
                .padding(.bottom, 20)
            }
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .skydownDismissKeyboardOnTap()
        .background(
            AppColors.screenGradient(
                for: colorScheme,
                secondaryAccent: AppColors.accentMystic(for: colorScheme)
            )
            .overlay {
                SkydownAtmosphereBackdrop(colorScheme: colorScheme, world: .video)
            }
            .ignoresSafeArea()
        )
        .navigationTitle(AppLocalized.text("videohub.nav.title", fallback: "Video"))
        .navigationBarTitleDisplayMode(.inline)
        // Premium-Audit 04.12.: Der Hero trägt „Video“ groß – die Leiste wiederholt es nicht (Titel bleibt für VoiceOver/Zurück).
        .toolbar(removing: .title)
        .skydownNavigationChrome(colorScheme: colorScheme)
        .toolbar {
            if let onBack {
                ToolbarItem(placement: .topBarLeading) {
                    SkydownToolbarAction(
                        title: AppLocalized.text("common.back", fallback: "Zurück"),
                        systemImage: "chevron.backward", prefersIconOnly: true,
                        action: onBack
                    )
                    .skydownInteractiveFeedback()
                }
            }

            ToolbarItemGroup(placement: .topBarTrailing) {
                if viewModel.isUploading {
                    SkydownPremiumCircularProgress(
                        tint: AppColors.accent(for: colorScheme),
                        colorScheme: colorScheme,
                        scale: 0.72
                    )
                }

                if viewModel.isAdmin {
                    SkydownToolbarAction(
                        title: "Video hinzufügen",
                        systemImage: "plus", isEnabled: !viewModel.isUploading, prefersIconOnly: true,
                        action: {
                            editingVideoID = nil
                            showingUploadComposer = true
                            showingAdminEditor = true
                        }
                    )
                    .skydownInteractiveFeedback()
                }
            }
        }
        .task {
            viewModel.configure(currentUser: authManager.userSession)
            activateInitialSelectionIfNeeded(with: viewModel.videos)
        }
        .onAppear {
            if artistContextObservation == nil {
                artistContextObservation = OwnerSessionContext.observe { resetArtistHandoff() }
            }
        }
        .onReceive(authManager.$userSession) { user in
            if catalogAccountID != user?.id {
                catalogAccountID = user?.id
                resetArtistHandoff()
                closeSelectedVideoPlayback(forced: true)
                catalogQuery = .init()
                showingAdminEditor = false
                showingUploadComposer = false
                editingVideoID = nil
            }
            viewModel.configure(currentUser: user)
        }
        .onChange(of: viewModel.isAdmin) { _, isAdmin in
            if !isAdmin {
                resetArtistHandoff()
                closeSelectedVideoPlayback(forced: true)
                catalogQuery = .init()
                showingAdminEditor = false
                editingVideoID = nil
            }
        }
        .onReceive(viewModel.$videos) { videos in
            let pages = max(1, (catalogQuery.results(in: videos, artistIndex: catalogArtistIndex).count + 5) / 6)
            clipPage = min(clipPage, pages - 1)
            adminCatalogPage = min(adminCatalogPage, pages - 1)
        }
        .onChange(of: viewModel.videoCatalogRevision) { _, _ in
            activateInitialSelectionIfNeeded(with: viewModel.videos)
        }
        .onChange(of: initialSelectedVideoID) { _, requested in
            guard let requested = requested?.trimmingCharacters(in: .whitespacesAndNewlines), !requested.isEmpty else { return }
            closeSelectedVideoPlayback(forced: true)
            selectedVideoID = requested
            selectedVideoUnavailable = false
            hasHandledInitialSelection = false
            activateInitialSelectionIfNeeded(with: viewModel.videos)
        }
        .onChange(of: catalogQuery) { _, _ in
            clipPage = 0
            adminCatalogPage = 0
            showsClipSelection = true
        }
        .onReceive(artistPagesStore.$pages) { pages in
            if catalogSearchSnapshot.receive(pages: pages, isEditing: editingVideoID != nil) { clampCatalogPages() }
        }
        .onChange(of: editingVideoID) { _, editingID in
            if editingID == nil && catalogSearchSnapshot.editingEnded() { clampCatalogPages() }
        }
        .onDisappear {
            resetArtistHandoff()
            if let observer = artistContextObservation { NotificationCenter.default.removeObserver(observer); artistContextObservation = nil }
            if !showingReelViewer && originalViewerTarget == nil { playbackManager.pauseForNavigation() }
        }
        .fancyToast(
            isPresented: $viewModel.showToast,
            message: viewModel.toastMessage,
            style: viewModel.toastStyle
        )
        .sheet(item: activePresentedSheetBinding, onDismiss: endHeroMoment) { sheet in
            switch sheet {
            case .youTube(let item):
                YouTubeEmbedPlayerView(item: item)
                    .skydownHeroDestination(heroSourceID, in: heroNamespace)
            }
        }
        .sheet(item: artistHandoffBinding, onDismiss: { finishArtistDismissal(requestID: presentedArtistID) }) { handoff in
            ArtistMediaDestinationView(handoff: handoff,
                sourceSnapshot: ArtistVideoCatalogSnapshot(videos: viewModel.videos, loading: viewModel.isLoadingVideos,
                    failed: viewModel.videoLoadFailed, revision: viewModel.videoCatalogRevision),
                onRetrySource: {
                    if artistPresentation.active?.id == handoff.id { viewModel.retryLoadingVideos() }
                }, authManager: authManager, store: artistPagesStore,
                onClose: { closeArtistHandoff(requestID: handoff.id) })
                .id(handoff.id)
                .skydownSheet(.form)
        }
        .sheet(item: $selectedEquipmentItem) { item in
            VideoEquipmentDetailSheet(
                item: item,
                colorScheme: colorScheme
            )
        }
        .sheet(isPresented: $showingAdminEditor, onDismiss: {
            showingUploadComposer = false
            editingVideoID = nil
        }) {
            NavigationStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: SkydownLayout.sectionSpacing) {
                        formatCard
                        if showingUploadComposer {
                            uploadCard
                                .transition(
                                    reduceMotion
                                        ? .opacity
                                        : .move(edge: .top).combined(with: .opacity)
                                )
                        }
                        libraryCard
                        VideoPublicConfigEditorCard(
                            colorScheme: colorScheme,
                            viewModel: viewModel
                        )
                    }
                    .padding(.horizontal, SkydownLayout.screenHorizontalPadding)
                    .padding(.top, SkydownLayout.screenTopPadding)
                    .padding(.bottom, SkydownLayout.screenBottomPadding)
                }
                .background(
                    AppColors.screenGradient(
                        for: colorScheme,
                        secondaryAccent: AppColors.accentMystic(for: colorScheme)
                    )
                    .ignoresSafeArea()
                )
                .navigationTitle(AppLocalized.text("videohub.admin.title", fallback: "Video admin"))
                .navigationBarTitleDisplayMode(.inline)
                .skydownNavigationChrome(colorScheme: colorScheme)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        SkydownToolbarActionButton(
                            title: AppLocalized.text("common.done", fallback: "Done"),
                            accent: AppColors.accent(for: colorScheme),
                            colorScheme: colorScheme,
                            role: .muted,
                            font: .inter(.subheadline).weight(.semibold),
                            cornerRadius: SkydownLayout.denseRadius,
                            verticalPadding: 8,
                            expandToFullWidth: false,
                            action: { showingAdminEditor = false }
                        )
                    }
                }
            }
        }
        .fullScreenCover(isPresented: $showingReelViewer, onDismiss: endHeroMoment) {
            if !reelVideos.isEmpty {
                VideoReelViewer(
                    videos: reelVideos,
                    initialIndex: selectedVideoIndex,
                    playbackManager: playbackManager,
                    onSelectVideo: selectReelVideo
                )
                .skydownHeroDestination(heroSourceID, in: heroNamespace)
            }
        }
        .fullScreenCover(item: $originalViewerTarget, onDismiss: endHeroMoment) { target in
            SkydownOriginalVideoDestinationView(
                urlString: target.urlString,
                title: target.title,
                playbackOwner: playbackManager,
                sourceVideoID: target.catalogVideoID,
                sourceIsCurrent: {
                    guard let id = target.catalogVideoID,
                          let current = viewModel.videos.first(where: { $0.id == id }),
                          current.isPublic || authManager.userSession?.canManageVideos == true else { return false }
                    return current.inAppOriginalURLString.trimmingCharacters(in: .whitespacesAndNewlines) == target.urlString
                }
            )
            .skydownHeroDestination(heroSourceID, in: heroNamespace)
        }
        // „Fertig“-Leiste kommt einmal von der Wurzel (MainTabView/App) – eine eigene hier erschien doppelt.
    }

    private func clampCatalogPages() {
        let count = max(1, (catalogResults.count + 5) / 6)
        clipPage = min(clipPage, count - 1)
        adminCatalogPage = min(adminCatalogPage, count - 1)
    }

    private var artistHandoffBinding: Binding<ArtistMediaHandoff?> {
        let requestID = artistPresentation.presentationID
        return Binding(get: { artistPresentation.active }, set: { value in
            if value == nil, let requestID { closeArtistHandoff(requestID: requestID) }
        })
    }

    private func openArtist(_ link: ArtistMediaLink, sourceVideoID: String, context: (uid: String?, revision: UInt64)) {
        let requestID = UUID().uuidString
        guard context.uid == authManager.userSession?.id, context.revision == OwnerSessionContext.revision,
              !selectedVideoUnavailable, !showingAdminEditor,
              sheetPresentation.activeItem == nil, !showingReelViewer, originalViewerTarget == nil,
              selectedVideoID == sourceVideoID,
              let source = viewModel.videos.first(where: { $0.id == sourceVideoID }),
              source.isPublic || authManager.userSession?.canManageVideos == true,
              source.catalogArtistLabels.contains(link.credit), let pageID = link.pageID,
              artistPresentation.open(requestID: requestID, sourceVideoID: sourceVideoID,
                  credit: link.credit, pageID: pageID, pages: artistPagesStore.pages) else {
            viewModel.toastMessage = AppLocalized.text("artist.media.open_failed", fallback: "The artist page could not be opened. Check your selection and try again.")
            viewModel.toastStyle = .info; viewModel.showToast = true
            return
        }
        playbackManager.pauseForNavigation()
        SkydownMediaPlaybackCoordinator.shared.pauseActive()
        musicPreview.beginArtistPresentation(id: requestID)
    }

    private func closeArtistHandoff(requestID: String) {
        guard artistPresentation.close(requestID: requestID) else { return }
        musicPreview.endArtistPresentation(id: requestID)
    }

    private func finishArtistDismissal(requestID: String?) {
        guard let requestID, artistPresentation.finishDismissal(requestID: requestID) else { return }
        musicPreview.endArtistPresentation(id: requestID)
    }

    private func resetArtistHandoff() {
        let requestID = artistPresentation.reset()
        if let requestID { musicPreview.endArtistPresentation(id: requestID) }
    }

    private var activePresentedSheetBinding: Binding<VideoHubPresentedSheet?> {
        Binding(
            get: { sheetPresentation.activeItem },
            set: { sheetPresentation.updatePresentedItem($0) }
        )
    }

    private func presentSheet(_ sheet: VideoHubPresentedSheet) {
        sheetPresentation.request(sheet)
    }

    private func openOriginalVideo(_ proposedVideo: SkydownVideoHubItem, heroSource: String? = nil) {
        guard !(selectedVideoUnavailable && selectedVideoID == proposedVideo.id && !viewModel.isVideoCatalogAuthoritative),
              let video = viewModel.videos.first(where: { $0.id == proposedVideo.id }) else {
            selectedVideoID = proposedVideo.id
            hasHandledInitialSelection = true
            closeSelectedVideoPlayback()
            activateInitialSelectionIfNeeded(with: viewModel.videos)
            return
        }
        guard sameVideoSource(video, proposedVideo) else { videoSourceChanged(); return }
        guard selectVideo(video) else { return }
        playbackManager.pauseForNavigation()
        SkydownMediaPlaybackCoordinator.shared.pauseActive()
        if let youTubeItem = video.youTubeItem {
            originalViewerTarget = nil
            beginHeroMoment(heroSource)
            presentSheet(.youTube(youTubeItem))
            return
        }

        if video.supportsInlinePlayback {
            reelVideos = viewModel.videos
            activePresentedSheetBinding.wrappedValue = nil
            beginHeroMoment(heroSource)
            showingReelViewer = true
            return
        }

        let trimmedURL = video.inAppOriginalURLString.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedURL.isEmpty, let url = URL(string: trimmedURL) else { return }

        activePresentedSheetBinding.wrappedValue = nil
        beginHeroMoment(heroSource)
        originalViewerTarget = VideoOriginalViewerTarget(
            catalogVideoID: video.id,
            urlString: url.absoluteString,
            title: video.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                ? AppLocalized.text("videohub.original_title", fallback: "Original")
                : video.title
        )
    }

    private func openVideoPlayer() {
        guard let selectedVideo else { return }
        openOriginalVideo(selectedVideo)
    }

    /// Merkt die Quelle für den Zoom und gibt leichtes Feedback; ohne Quelle normale Präsentation.
    private func beginHeroMoment(_ source: String?) {
        heroSourceID = source
        if source != nil { SkydownHeroFeedback.open() }
    }

    /// Nach dem Schließen: weiches Andocken, danach Quelle freigeben.
    private func endHeroMoment() {
        guard heroSourceID != nil else { return }
        SkydownHeroFeedback.dock()
        heroSourceID = nil
    }

    @ViewBuilder
    private var collaborationsCard: some View {
        let collaborationItems = viewModel.publicConfig.collaborationItems.filter { !$0.belongsToMainRoster }
        let searchTokens = collaborationSearch.split(whereSeparator: \.isWhitespace).map { VideoCatalogQuery.fold(String($0)) }
        let matchingItems = collaborationItems.filter { artist in
            let text = VideoCatalogQuery.fold([artist.name, artist.role, artist.highlight, artist.vibe].joined(separator: " "))
            return (collaborationDiscipline.map { CollaborationDiscipline.groups(for: artist.role).contains($0) } ?? true)
                && searchTokens.allSatisfy { text.contains($0) }
        }
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingRelaxed) {
            SkydownScreenHeading(
                title: AppLocalized.text("videohub.collabs.title", fallback: "Empfohlene Kollaborationen"),
                colorScheme: colorScheme,
                subtitle: AppLocalized.text("videohub.collabs.subtitle", fallback: "Kreative hinter den Visuals.")
            )

            if collaborationItems.isEmpty {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
                    Text(AppLocalized.text("videohub.collabs.empty", fallback: "Empfohlene Kollaborationen sind in Vorbereitung. Dieser Bereich füllt sich nach und nach."))
                        .font(.inter(.subheadline))
                        .foregroundColor(AppColors.secondaryText(for: colorScheme))
                        .padding(.top, 4)
                    if viewModel.isAdmin {
                        SkydownBrandActionButton(
                            title: AppLocalized.text("videohub.admin.open_editor", fallback: "Editor öffnen"),
                            systemImage: "slider.horizontal.3",
                            accent: AppColors.accentMystic(for: colorScheme),
                            colorScheme: colorScheme,
                            role: .muted,
                            font: .inter(.subheadline).weight(.semibold),
                            cornerRadius: SkydownLayout.denseRadius,
                            verticalPadding: 9,
                            expandToFullWidth: false,
                            action: { showingAdminEditor = true }
                        )
                        Text(AppLocalized.text("videohub.admin.hint", fallback: "Nur für VideoHub-Admins sichtbar."))
                            .font(.inter(.caption))
                            .foregroundColor(AppColors.secondaryText(for: colorScheme))
                    }
                }
            } else {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingTick) {
                    SkydownTextInput(title: AppLocalized.text("collaboration.people.search", fallback: "Find people and collaborations"),
                        text: $collaborationSearch, colorScheme: colorScheme,
                        placeholder: AppLocalized.text("collaboration.people.search", fallback: "Find people and collaborations"),
                        capitalization: .never)
                    Picker(AppLocalized.text("collaboration.group.label", fallback: "Discipline"), selection: $collaborationDiscipline) {
                        Text(AppLocalized.text("collaboration.group.all", fallback: "All disciplines")).tag(nil as CollaborationDiscipline?)
                        ForEach(CollaborationDiscipline.allCases) { group in
                            Text(AppLocalized.text(group.titleKey, fallback: group.fallbackTitle)).tag(Optional(group))
                        }
                    }.pickerStyle(.menu).frame(minHeight: 48)
                    Text("\(AppLocalized.text("video.catalog.results", fallback: "Results")): \(matchingItems.count)")
                        .font(AppTypography.bodyCaption)
                        .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    if matchingItems.isEmpty {
                        Text(AppLocalized.text("collaboration.people.no_results", fallback: "No matching people or collaborations."))
                            .font(AppTypography.bodyCaption)
                    }
                    if !collaborationSearch.isEmpty || collaborationDiscipline != nil {
                        Button(AppLocalized.text("collaboration.group.reset", fallback: "Reset filters")) {
                            collaborationSearch = ""; collaborationDiscipline = nil
                        }
                            .frame(minHeight: 48)
                    }
                    ForEach(matchingItems) { artist in
                        ProducedWithArtistRow(
                            artist: artist,
                            colorScheme: colorScheme,
                            works: viewModel.videos.filter { video in
                                video.isPublic && video.catalogMetadata.artists.contains {
                                    $0.trimmingCharacters(in: .whitespacesAndNewlines)
                                        .caseInsensitiveCompare(artist.name.trimmingCharacters(in: .whitespacesAndNewlines)) == .orderedSame
                                }
                            }.compactMap(\.youTubeItem)
                        ) { urlString in
                            if let videoID = skydownYouTubeVideoID(from: urlString),
                               let catalogItem = viewModel.videos.first(where: {
                                   skydownYouTubeVideoID(from: $0.youTubeItem?.urlString ?? "") == videoID
                               })?.youTubeItem {
                                presentSheet(.youTube(catalogItem))
                                return
                            }
                            presentSheet(.youTube(SkydownYouTubeVideoItem(
                                id: "collab-\(artist.id)",
                                title: artist.name,
                                subtitle: artist.highlight.isEmpty ? artist.role : artist.highlight,
                                urlString: urlString
                            )))
                        }
                    }
                }
            }
        }
        .padding(SkydownLayout.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .skydownPanelSurface(
            colorScheme: colorScheme,
            accent: AppColors.accentMystic(for: colorScheme),
            cornerRadius: SkydownLayout.cardCornerRadius,
            shadowRadius: 9,
            shadowYOffset: 4
        )
    }

    private func activateInitialSelectionIfNeeded(with videos: [SkydownVideoHubItem]) {
        guard viewModel.videoCatalogRevision > 0, !viewModel.isLoadingVideos,
              !viewModel.videoLoadFailed else { return }
        let decision = VideoHubSelectionDecision.resolve(selectedID: selectedVideoID,
            wasUnavailable: selectedVideoUnavailable, initialID: initialSelectedVideoID,
            handledInitialSelection: hasHandledInitialSelection, autoplayInitialSelection: autoplayInitialSelection,
            availableIDs: videos.map(\.id), defaultID: videos.first?.id,
            isAuthoritative: viewModel.isVideoCatalogAuthoritative)
        let becameUnavailable = decision.isUnavailable && !selectedVideoUnavailable
        selectedVideoID = decision.selectedID
        selectedVideoUnavailable = decision.isUnavailable
        hasHandledInitialSelection = decision.handledInitialSelection
        if decision.isUnavailable {
            closeSelectedVideoPlayback()
            if becameUnavailable {
                viewModel.toastMessage = AppLocalized.text("video.selection.unavailable.message",
                    fallback: "Dein ausgewähltes Video ist im aktuellen Katalog nicht verfügbar. Wähle ein anderes Video. Es wurde nichts automatisch gestartet.")
                viewModel.toastStyle = .info
                viewModel.showToast = true
            }
        } else if let selectedVideo {
            playbackManager.load(video: selectedVideo)
            if decision.shouldAutoplayInitialSelection { openOriginalVideo(selectedVideo) }
        }
    }

    @discardableResult
    private func selectVideo(_ video: SkydownVideoHubItem) -> Bool {
        guard !(selectedVideoUnavailable && selectedVideoID == video.id && !viewModel.isVideoCatalogAuthoritative),
              let current = viewModel.videos.first(where: { $0.id == video.id }),
              current.isPublic || authManager.userSession?.canManageVideos == true,
              sameVideoSource(current, video) else { videoSourceChanged(); return false }
        selectedVideoID = current.id
        selectedVideoUnavailable = false
        hasHandledInitialSelection = true
        playbackManager.load(video: current)
        return true
    }

    private func selectReelVideo(_ video: SkydownVideoHubItem) -> Bool {
        guard let current = viewModel.videos.first(where: { $0.id == video.id }),
              current.isPublic || authManager.userSession?.canManageVideos == true else {
            selectedVideoID = video.id
            hasHandledInitialSelection = true
            showingReelViewer = false
            activateInitialSelectionIfNeeded(with: viewModel.videos)
            return false
        }
        guard sameVideoSource(current, video) else {
            showingReelViewer = false
            videoSourceChanged()
            return false
        }
        return selectVideo(current)
    }

    private func sameVideoSource(_ lhs: SkydownVideoHubItem, _ rhs: SkydownVideoHubItem) -> Bool {
        lhs.id == rhs.id && lhs.nativePlaybackURLString == rhs.nativePlaybackURLString &&
            lhs.embedURL == rhs.embedURL && lhs.inAppOriginalURLString == rhs.inAppOriginalURLString
    }

    private func videoSourceChanged() {
        viewModel.toastMessage = AppLocalized.text("video.selection.source_changed", fallback: "The video source changed. Open the current clip again; nothing started automatically.")
        viewModel.toastStyle = .info; viewModel.showToast = true
    }

    private func closeSelectedVideoPlayback(forced: Bool = false) {
        playbackManager.stop()
        showingReelViewer = false
        if forced {
            sheetPresentation = .init()
        } else if let presented = sheetPresentation.activeItem,
                  case .youTube(let item) = presented, item.id == selectedVideoID {
            sheetPresentation = .init()
        }
        if forced {
            originalViewerTarget = nil
        } else if let targetID = originalViewerTarget?.catalogVideoID, targetID == selectedVideoID {
            originalViewerTarget = nil
        }
    }

    private func heroCard(
        onOpenVideos: @escaping () -> Void,
        onOpenEquipment: @escaping () -> Void,
        onOpenCollaborations: @escaping () -> Void
    ) -> some View {
        let settings = screenHeaderSettingsStore.settings
        let heroVideoURL = settings.resolvedVideoHubHeroVideoURL?
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let heroMediaURL = settings.resolvedVideoHubImageURL?
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let heroTitle = settings.resolvedVideoHubTitle
            ?? AppLocalized.text("videohub.hero.fallback_title", fallback: "Video")
        return BrandHeroSurface(
            colorScheme: colorScheme,
            eyebrow: settings.resolvedVideoHubEyebrow
                ?? AppLocalized.text("videohub.hero.fallback_eyebrow", fallback: "Video"),
            title: settings.resolvedVideoHubTitle
                ?? AppLocalized.text("videohub.hero.fallback_title", fallback: "Video"),
            subtitle: settings.resolvedVideoHubSubtitle
                ?? AppLocalized.text(
                    "video.experience.subtitle",
                    fallback: "Stories. Frames. Perspective."
                ),
            detail: settings.resolvedVideoHubDetail,
            backgroundImageURL: settings.resolvedVideoHubImageURL,
            backgroundImageName: "SkydownLiveProduction",
            accent: AppColors.accentMystic(for: colorScheme),
            secondaryAccent: AppColors.accentHighlight(for: colorScheme),
            marks: [.skydown],
            world: .video,
            edgeToEdge: true,
            cinematic: true,
            blendsWithWorld: true,
            artDirection: .film,
            onSurfaceTap: {
                if let heroVideoURL, !heroVideoURL.isEmpty {
                    playbackManager.pauseForNavigation()
                    beginHeroMoment(SkydownHeroSourceID.videoHubHero)
                    originalViewerTarget = VideoOriginalViewerTarget(
                        urlString: heroVideoURL,
                        title: heroTitle
                    )
                } else if let heroMediaURL, !heroMediaURL.isEmpty, skydownIsLikelyDirectVideoURL(heroMediaURL) {
                    playbackManager.pauseForNavigation()
                    beginHeroMoment(SkydownHeroSourceID.videoHubHero)
                    originalViewerTarget = VideoOriginalViewerTarget(
                        urlString: heroMediaURL,
                        title: heroTitle
                    )
                } else {
                    onOpenVideos()
                }
            }
        ) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: SkydownLayout.stackSpacingMicro) {
                    MusicBadge(
                        text: AppLocalized.text("videohub.badge.videos", fallback: "Videos"),
                        isAccent: false,
                        onTap: onOpenVideos
                    )
                    MusicBadge(
                        text: AppLocalized.text("videohub.badge.equipment", fallback: "Equipment"),
                        isAccent: false,
                        onTap: onOpenEquipment
                    )
                    MusicBadge(
                        text: AppLocalized.text("videohub.badge.collabs", fallback: "Kollaborationen"),
                        isAccent: false,
                        onTap: onOpenCollaborations
                    )
                }
                .padding(.trailing, SkydownLayout.screenHorizontalPadding)
            }
            // Phase 8: Chips laufen am rechten Rand weich aus statt hart abgeschnitten.
            .mask {
                LinearGradient(stops: [.init(color: .black, location: 0), .init(color: .black, location: 0.86),
                    .init(color: .clear, location: 1)], startPoint: .leading, endPoint: .trailing)
            }
        }
        .skydownHeroSource(SkydownHeroSourceID.videoHubHero, in: heroNamespace)
    }

    private var formatCard: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
            Text(AppLocalized.text("videohub.format.title", fallback: "YouTube-Link"))
                .font(.inter(.headline))
                .foregroundColor(AppColors.text(for: colorScheme))

            Text(AppLocalized.text("videohub.format.body", fallback: "Füge eine normale YouTube-URL ein."))
                .font(.inter(.subheadline))
                .foregroundColor(AppColors.secondaryText(for: colorScheme))

            Text(AppLocalized.text("videohub.format.smaller_faster", fallback: "Die App speichert nur den Link, keine Videodatei."))
                .font(.inter(.footnote))
                .foregroundColor(AppColors.secondaryText(for: colorScheme))
        }
        .padding(SkydownLayout.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .skydownPanelSurface(
            colorScheme: colorScheme,
            accent: AppColors.accent(for: colorScheme),
            cornerRadius: SkydownLayout.cardCornerRadius,
            shadowRadius: 9,
            shadowYOffset: 4
        )
    }

    private var adminToolsCard: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
            Text(AppLocalized.text("videohub.admin.title", fallback: "Video-Admin"))
                .font(.inter(.headline))
                .foregroundColor(AppColors.text(for: colorScheme))

            Text(AppLocalized.text("videohub.admin.subtitle", fallback: "Equipment und Kollaborationen im Editor."))
                .font(.inter(.subheadline))
                .foregroundColor(AppColors.secondaryText(for: colorScheme))

            SkydownBrandActionButton(
                title: AppLocalized.text("videohub.admin.open_editor", fallback: "Editor öffnen"),
                systemImage: "slider.horizontal.3",
                accent: AppColors.accentMystic(for: colorScheme),
                colorScheme: colorScheme,
                font: .inter(.headline),
                cornerRadius: SkydownLayout.denseRadius,
                verticalPadding: 14,
                action: { showingAdminEditor = true }
            )
        }
        .padding(SkydownLayout.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .skydownPanelSurface(
            colorScheme: colorScheme,
            accent: AppColors.accentMystic(for: colorScheme),
            cornerRadius: SkydownLayout.cardCornerRadius,
            shadowRadius: 9,
            shadowYOffset: 4
        )
    }

    private var uploadCard: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingRelaxed) {
            HStack(alignment: .center, spacing: SkydownLayout.stackSpacingCompact) {
                Text(AppLocalized.text("videohub.upload.title", fallback: "YouTube-Link hinzufügen"))
                    .font(.inter(.headline))
                    .foregroundColor(AppColors.text(for: colorScheme))

                Spacer()

                SkydownBrandActionButton(
                    title: "",
                    systemImage: "xmark",
                    accent: AppColors.accentMystic(for: colorScheme),
                    colorScheme: colorScheme,
                    role: .muted,
                    font: .inter(.caption).weight(.bold),
                    cornerRadius: SkydownLayout.denseRadius,
                    verticalPadding: 6,
                    expandToFullWidth: false,
                    action: {
                        withAnimation(
                            SkydownMotion.preferredScreenTransition(
                                accessibilityReduceMotion: reduceMotion
                            )
                        ) {
                            showingUploadComposer = false
                        }
                    }
                )
                .accessibilityLabel(AppLocalized.text("common.close", fallback: "Schließen"))
            }

            Text(AppLocalized.text("videohub.upload.admin_only", fallback: "Nur für Admins. Es wird keine Videodatei in Firebase gespeichert."))
                .font(.inter(.subheadline))
                .foregroundColor(AppColors.secondaryText(for: colorScheme))

            NicmaUploadField(
                title: AppLocalized.text("videohub.field.external_link", fallback: "https://youtube.com/watch?v=…"),
                text: $viewModel.externalVideoURL,
                colorScheme: colorScheme,
                keyboard: .URL,
                autocapitalization: .never
            )

            YouTubeLinkPreviewCard(
                rawURL: viewModel.externalVideoURL,
                colorScheme: colorScheme
            )

            NicmaUploadField(
                title: AppLocalized.text("videohub.field.title", fallback: "Titel (optional)"),
                text: $viewModel.videoTitle,
                colorScheme: colorScheme
            )

            NicmaUploadField(
                title: AppLocalized.text("videohub.field.project_artist", fallback: "Projekt / Artist"),
                text: $viewModel.projectName,
                colorScheme: colorScheme
            )

            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
                Text(AppLocalized.text("videohub.field.note_optional", fallback: "Hinweis (optional)"))
                    .font(.inter(.subheadline).weight(.semibold))
                    .foregroundColor(AppColors.text(for: colorScheme))

                TextEditor(text: $viewModel.notes)
                    .frame(minHeight: 92)
                    .padding(12)
                    .scrollContentBackground(.hidden)
                    .background(AppColors.secondaryBackground(for: colorScheme))
                    .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.messageBubbleRadius, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: SkydownLayout.messageBubbleRadius, style: .continuous)
                            .stroke(AppColors.hairline(for: colorScheme), lineWidth: 1)
                    )
            }

            VideoCatalogEditor(metadata: $viewModel.newVideoCatalogMetadata, colorScheme: colorScheme,
                               catalogVideos: viewModel.videos)

            Toggle(isOn: $viewModel.isNewVideoPublic) {
                Label(
                    viewModel.isNewVideoPublic
                        ? AppLocalized.text("videohub.visibility.public_visible", fallback: "Öffentlich sichtbar")
                        : AppLocalized.text("videohub.visibility.private_hidden", fallback: "Privat verborgen"),
                    systemImage: viewModel.isNewVideoPublic ? "checkmark.circle.fill" : "eye.slash.fill"
                )
                .font(.inter(.subheadline).weight(.semibold))
                .foregroundColor(AppColors.text(for: colorScheme))
            }
            .toggleStyle(SkydownPremiumToggleStyle(colorScheme: colorScheme))

            if let validationMessage = viewModel.validationMessage {
                Text(validationMessage)
                    .font(.inter(.footnote))
                    .foregroundColor(AppColors.error(for: colorScheme))
            }

            SkydownBrandActionButton(
                title: AppLocalized.text("videohub.upload.share_external", fallback: "YouTube-Link speichern"),
                systemImage: "play.rectangle.fill",
                accent: AppColors.youtube(for: colorScheme),
                colorScheme: colorScheme,
                isEnabled: viewModel.canAddExternalVideo,
                isLoading: viewModel.isUploading,
                font: .inter(.headline),
                cornerRadius: SkydownLayout.messageBubbleRadius,
                verticalPadding: 14,
                action: {
                    Task {
                        await viewModel.addExternalVideo()
                        if viewModel.externalVideoURL.isEmpty && viewModel.validationMessage == nil {
                            withAnimation(
                                SkydownMotion.preferredScreenTransition(
                                    accessibilityReduceMotion: reduceMotion
                                )
                            ) {
                                showingUploadComposer = false
                            }
                        }
                    }
                }
            )
        }
        .padding(SkydownLayout.panelPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: SkydownLayout.elevatedPanelRadius, style: .continuous)
                .fill(AppColors.cardBackground(for: colorScheme))
        )
        .overlay(
            RoundedRectangle(cornerRadius: SkydownLayout.elevatedPanelRadius, style: .continuous)
                .stroke(AppColors.hairline(for: colorScheme), lineWidth: 1)
        )
    }

    private var playerCard: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingRelaxed) {
            if viewModel.videoLoadFailed {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
                    SkydownStatePanel(
                        title: AppLocalized.text("video.player.unavailable", fallback: "Video unavailable"),
                        message: AppLocalized.text("videohub.library.load_error", fallback: "Videos konnten nicht geladen werden. Versuche es erneut."),
                        colorScheme: colorScheme,
                        systemImage: "play.slash", tone: .error
                    )
                    Button(AppLocalized.text("videohub.library.retry", fallback: "Erneut versuchen")) {
                        viewModel.retryLoadingVideos()
                    }
                    .frame(minHeight: SkydownLayout.minimumTouchTarget)
                    .accessibilityIdentifier("video.player.retry")
                }
            }
            if let selectedVideo {
                ZStack(alignment: .bottomLeading) {
                    Group {
                        if selectedVideo.youTubeItem != nil {
                            ZStack {
                                if let posterURL = youTubeLibraryPosterURL(for: selectedVideo) {
                                    AsyncImage(url: posterURL) { phase in
                                        if let image = phase.image {
                                            image
                                                .resizable()
                                                .scaledToFill()
                                        } else {
                                            AppColors.youtube(for: colorScheme).opacity(0.3)
                                        }
                                    }
                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                                    .clipped()
                                } else {
                                    LinearGradient(
                                        colors: [
                                            Color(red: 0.18, green: 0.02, blue: 0.03),
                                            Color(red: 0.45, green: 0.05, blue: 0.06),
                                            Color.black
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                }

                                Circle()
                                    .fill(AppColors.youtube(for: colorScheme).opacity(0.94))
                                    .frame(width: 68, height: 68)
                                    .shadow(color: .black.opacity(0.3), radius: 12, y: 5)

                                VStack(spacing: 0) {
                                    Image(systemName: "play.rectangle.fill")
                                        .font(.system(size: 32, weight: .bold))
                                        .foregroundColor(.white.opacity(0.95))
                                }
                            }
                        } else if selectedVideo.usesEmbeddedPreview {
                            ExternalVideoEmbedSurface(urlString: selectedVideo.embedURL,
                                mediaIsVisible: artistPresentation.presentationID == nil)
                        } else if selectedVideo.isPlayable {
                            VideoPlayer(player: playbackManager.player)
                        } else {
                            ZStack {
                                RoundedRectangle(cornerRadius: SkydownLayout.elevatedPanelRadius, style: .continuous)
                                    .fill(AppColors.secondaryBackground(for: colorScheme))

                                VStack(spacing: SkydownLayout.stackSpacingCompact) {
                                    Image(systemName: "link")
                                        .font(.system(size: 34, weight: .bold))
                                        .foregroundColor(AppColors.text(for: colorScheme))

                                    Text(selectedVideo.originalDestinationDescription)
                                        .font(.inter(.subheadline).weight(.semibold))
                                        .multilineTextAlignment(.center)
                                        .foregroundColor(AppColors.text(for: colorScheme))
                                        .padding(.horizontal, 28)
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .aspectRatio(selectedVideo.youTubeItem == nil ? nil : 16 / 9, contentMode: .fit)
                    .frame(height: selectedVideo.youTubeItem == nil ? 560 : nil)
                    .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.elevatedPanelRadius, style: .continuous))
                    .skydownHeroSource(SkydownHeroSourceID.videoStage(selectedVideo.id), in: heroNamespace)

                }
                VideoFocusDetails(
                    title: selectedVideo.title, project: selectedVideo.projectName,
                    notes: selectedVideo.notes, colorScheme: colorScheme
                )
                .id(selectedVideo.id)

                if selectedVideo.isPublic || authManager.userSession?.canManageVideos == true {
                    let context = (uid: authManager.userSession?.id, revision: OwnerSessionContext.revision)
                    VideoArtistLinks(links: ArtistMediaHandoff.links(credits: selectedVideo.catalogArtistLabels,
                        pages: artistPagesStore.pages), colorScheme: colorScheme) { link in
                            openArtist(link, sourceVideoID: selectedVideo.id, context: context)
                        }
                        .id("video-artists-\(selectedVideo.id)")
                }

                if selectedVideo.supportsInlinePlayback && selectedVideo.youTubeItem == nil {
                    SkydownBrandActionButton(
                        title: AppLocalized.text("videohub.player.open_fullscreen", fallback: "Vollbild öffnen"),
                        systemImage: "arrow.up.left.and.arrow.down.right",
                        accent: AppColors.text(for: colorScheme),
                        colorScheme: colorScheme,
                        font: .inter(.headline),
                        cornerRadius: SkydownLayout.denseRadius,
                        verticalPadding: 14,
                        action: { openOriginalVideo(selectedVideo, heroSource: SkydownHeroSourceID.videoStage(selectedVideo.id)) }
                    )
                } else if let youTubeItem = selectedVideo.youTubeItem {
                    SkydownBrandActionButton(
                        title: AppLocalized.text("videohub.youtube.play_in_app", fallback: "In App abspielen"),
                        systemImage: "play.fill",
                        // Kino statt Plattform-Rot: helle Hauptaktion wie „Eintreten“.
                        accent: AppColors.text(for: colorScheme),
                        colorScheme: colorScheme,
                        font: .inter(.headline),
                        cornerRadius: SkydownLayout.denseRadius,
                        verticalPadding: 14,
                        action: {
                            beginHeroMoment(SkydownHeroSourceID.videoStage(selectedVideo.id))
                            presentSheet(.youTube(youTubeItem))
                        }
                    )
                } else if selectedVideo.opensOriginalInApp {
                    SkydownBrandActionButton(
                        title: selectedVideo.directOpenActionTitle,
                        systemImage: selectedVideo.supportsInlinePlayback
                            ? "rectangle.portrait.and.arrow.right"
                            : "arrow.up.forward.square",
                        accent: selectedVideo.supportsInlinePlayback
                            ? AppColors.accentMystic(for: colorScheme)
                            : AppColors.accent(for: colorScheme),
                        colorScheme: colorScheme,
                        font: .inter(.headline),
                        cornerRadius: SkydownLayout.denseRadius,
                        verticalPadding: 14,
                        action: { openOriginalVideo(selectedVideo, heroSource: SkydownHeroSourceID.videoStage(selectedVideo.id)) }
                    )
                }

            } else if selectedVideoUnavailable {
                SkydownStatePanel(
                    title: AppLocalized.text("video.selection.unavailable.title", fallback: "Video nicht mehr im Katalog"),
                    message: AppLocalized.text("video.selection.unavailable.message", fallback: "Dein ausgewähltes Video ist im aktuellen Katalog nicht verfügbar. Wähle ein anderes Video. Es wurde nichts automatisch gestartet."),
                    colorScheme: colorScheme, systemImage: "film")
            } else if selectedVideoID != nil && !viewModel.videoLoadFailed {
                SkydownStatePanel(
                    title: AppLocalized.text("video.selection.checking.title", fallback: "Auswahl wird geprüft"),
                    message: AppLocalized.text("video.selection.checking.message", fallback: "Deine Videoauswahl bleibt erhalten. Sobald der Katalog bestätigt ist, kannst du hier fortfahren."),
                    colorScheme: colorScheme, systemImage: "film")
            } else if viewModel.isLoadingVideos {
                SkydownStatePanel(
                    title: AppLocalized.text("videohub.library.loading", fallback: "Preparing videos…"),
                    message: AppLocalized.text("state.video.loading.detail", fallback: "Loading the video library. Playback will not start automatically."),
                    colorScheme: colorScheme, isLoading: true
                )
            } else if !viewModel.videoLoadFailed {
                SkydownStatePanel(
                    title: AppLocalized.text("state.video.empty.title", fallback: "No videos yet"),
                    message: AppLocalized.text("videohub.player.no_focus", fallback: "Noch kein Fokus-Video. Sobald ein Clip veröffentlicht ist, erscheint er hier."),
                    colorScheme: colorScheme, systemImage: "film"
                )
            }
        }
        .padding(SkydownLayout.panelPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: SkydownLayout.elevatedPanelRadius, style: .continuous)
                .fill(AppColors.cardBackground(for: colorScheme))
        )
        .overlay(
            RoundedRectangle(cornerRadius: SkydownLayout.elevatedPanelRadius, style: .continuous)
                .stroke(AppColors.hairline(for: colorScheme), lineWidth: 1)
        )
    }

    private var libraryCard: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingComfortable) {
            HStack(alignment: .top, spacing: SkydownLayout.stackSpacingCompact) {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
                    Text(
                        viewModel.isAdmin
                        ? String(
                            format: AppLocalized.text("videohub.library.count_admin", fallback: "%d titles in hub"),
                            viewModel.videos.count
                        )
                        : String(
                            format: AppLocalized.text("videohub.library.count_viewer", fallback: "%d ready to watch"),
                            viewModel.videos.count
                        )
                    )
                    .font(.inter(.caption))
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))

                    if viewModel.isAdmin {
                        Text(AppLocalized.text("videohub.library.owner_title", fallback: "Video-Steuerung"))
                            .font(.inter(.headline).weight(.semibold))
                            .foregroundColor(AppColors.text(for: colorScheme))
                        Text(AppLocalized.text("videohub.library.owner_subtitle", fallback: "Liste durchsuchen, Home-Video setzen, Clips bearbeiten oder löschen."))
                            .font(.inter(.caption))
                            .foregroundColor(AppColors.secondaryText(for: colorScheme))
                    }
                }

                Spacer()

                if viewModel.isAdmin {
                    SkydownBrandActionButton(
                        title: AppLocalized.text("videohub.library.new", fallback: "Neu"),
                        systemImage: "plus",
                        accent: AppColors.accent(for: colorScheme),
                        colorScheme: colorScheme,
                        font: .inter(.caption).weight(.semibold),
                        cornerRadius: SkydownLayout.denseRadius,
                        verticalPadding: 8,
                        expandToFullWidth: false,
                        action: {
                            editingVideoID = nil
                            withAnimation(SkydownMotion.preferredScreenTransition(accessibilityReduceMotion: reduceMotion)) {
                                showingUploadComposer = true
                            }
                        }
                    )
                    .accessibilityLabel(AppLocalized.text("videohub.library.new_a11y", fallback: "Neues Video erstellen"))
                }
            }
            .accessibilityIdentifier("video.hub.library.header")

            if viewModel.isLoadingVideos {
                SkydownStatePanel(
                    title: AppLocalized.text("videohub.library.loading", fallback: "Videos werden vorbereitet…"),
                    message: AppLocalized.text("state.video.loading.detail", fallback: "Loading the video library. Playback will not start automatically."),
                    colorScheme: colorScheme,
                    isLoading: true
                )
            } else if viewModel.videoLoadFailed {
                SkydownStatePanel(
                    title: AppLocalized.text("state.video.error.title", fallback: "Videos unavailable"),
                    message: AppLocalized.text("videohub.library.load_error", fallback: "Videos konnten nicht geladen werden. Versuche es erneut."),
                    colorScheme: colorScheme,
                    systemImage: "exclamationmark.triangle",
                    actionTitle: AppLocalized.text("videohub.library.retry", fallback: "Erneut versuchen"),
                    action: { viewModel.retryLoadingVideos() }, tone: .error
                )
                .accessibilityIdentifier("video.library.retry")
            } else if viewModel.videos.isEmpty {
                SkydownStatePanel(
                    title: AppLocalized.text("state.video.empty.title", fallback: "No videos yet"),
                    message: viewModel.isAdmin
                    ? AppLocalized.text("videohub.library.empty_admin", fallback: "Noch keine Videos im Hub. Neue Uploads erscheinen hier automatisch.")
                    : AppLocalized.text("videohub.library.empty_guest", fallback: "Noch keine Videos veröffentlicht. Schau später nochmal vorbei."),
                    colorScheme: colorScheme, systemImage: "play.rectangle"
                )
            } else {
                VideoCatalogControls(query: $catalogQuery, videos: viewModel.videos,
                    artistIndex: catalogArtistIndex,
                    resultCount: catalogResults.count, colorScheme: colorScheme)
                    .disabled(editingVideoID != nil)
                if catalogResults.isEmpty {
                    SkydownStatePanel(title: AppLocalized.text("video.catalog.empty", fallback: "Keine passenden Videos"),
                        message: "Die Bibliothek enthält Videos, aber keine passen zu deiner Auswahl.", colorScheme: colorScheme, systemImage: "magnifyingglass",
                        actionTitle: AppLocalized.text("video.catalog.reset", fallback: "Filter zurücksetzen"), action: { catalogQuery = .init() })
                }
                ForEach(Array(catalogResults.dropFirst(min(adminCatalogPage, clipPageCount - 1) * 6).prefix(6).enumerated()), id: \.element.id) { index, video in
                    VideoHubLibraryRow(
                        video: video,
                        isAdmin: viewModel.isAdmin,
                        isSelected: selectedVideoID == video.id && !selectedVideoUnavailable,
                        isPlaying: playbackManager.playingVideoID == video.id,
                        colorScheme: colorScheme,
                        rowIndex: index,
                        presentation: .secondary,
                        onSelect: { selectVideo(video) },
                        onPlayToggle: {
                            guard selectVideo(video), let current = viewModel.videos.first(where: { $0.id == video.id }) else { return }
                            playbackManager.togglePlayback(for: current)
                        },
                        onOpenReel: {
                            showingAdminEditor = false
                            openOriginalVideo(video)
                        },
                        onOpenOriginal: {
                            showingAdminEditor = false
                            Task { @MainActor in
                                try? await Task.sleep(nanoseconds: 350_000_000)
                                openOriginalVideo(video)
                            }
                        },
                        onToggleHomeFeatured: {
                            Task {
                                await viewModel.toggleHomeFeatured(video)
                            }
                        },
                        onEdit: {
                            withAnimation(SkydownMotion.preferredScreenTransition(accessibilityReduceMotion: reduceMotion)) {
                                editingVideoID = editingVideoID == video.id ? nil : video.id
                            }
                        },
                        onDelete: {
                            Task {
                                if editingVideoID == video.id {
                                    editingVideoID = nil
                                }
                                await viewModel.deleteVideo(video)
                            }
                        }
                    )

                    if editingVideoID == video.id {
                        VideoOwnerEditPanel(
                            video: video,
                            colorScheme: colorScheme,
                            catalogVideos: viewModel.videos,
                            onCancel: {
                                withAnimation(SkydownMotion.preferredScreenTransition(accessibilityReduceMotion: reduceMotion)) {
                                    editingVideoID = nil
                                }
                            },
                            onSave: { title, projectName, notes, externalURL, isPublic, metadata in
                                Task {
                                    let didSave = await viewModel.updateVideo(
                                        video,
                                        title: title,
                                        projectName: projectName,
                                        notes: notes,
                                        externalURL: externalURL,
                                        isPublic: isPublic,
                                        catalogMetadata: metadata
                                    )
                                    if didSave {
                                        withAnimation(SkydownMotion.preferredScreenTransition(accessibilityReduceMotion: reduceMotion)) {
                                            editingVideoID = nil
                                        }
                                    }
                                }
                            }
                        )
                        .transition(
                            reduceMotion
                                ? .opacity
                                : .move(edge: .top).combined(with: .opacity)
                        )
                    }
                }
                if clipPageCount > 1 {
                    SkydownPageControls(page: $adminCatalogPage, pageCount: clipPageCount)
                        .disabled(editingVideoID != nil)
                }
            }
        }
        .padding(SkydownLayout.panelPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: SkydownLayout.elevatedPanelRadius, style: .continuous)
                .fill(AppColors.cardBackground(for: colorScheme))
        )
        .overlay(
            RoundedRectangle(cornerRadius: SkydownLayout.elevatedPanelRadius, style: .continuous)
                .stroke(AppColors.hairline(for: colorScheme), lineWidth: 1)
        )
    }

}

private struct YouTubeLinkPreviewCard: View {
    let rawURL: String
    let colorScheme: ColorScheme

    private var trimmedURL: String {
        rawURL.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var thumbnailURL: URL? {
        skydownYouTubeThumbnailURL(from: trimmedURL)
    }

    var body: some View {
        if !trimmedURL.isEmpty {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
                if let thumbnailURL {
                    ZStack {
                        AsyncImage(url: thumbnailURL) { phase in
                            if let image = phase.image {
                                image
                                    .resizable()
                                    .scaledToFill()
                            } else {
                                AppColors.youtube(for: colorScheme).opacity(0.24)
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .clipped()

                        LinearGradient(
                            colors: [.clear, .black.opacity(0.5)],
                            startPoint: .top,
                            endPoint: .bottom
                        )

                        Image(systemName: "play.rectangle.fill")
                            .font(.system(size: 38, weight: .bold))
                            .foregroundColor(.white)
                            .shadow(color: .black.opacity(0.35), radius: 8, y: 3)
                    }
                    .frame(maxWidth: .infinity)
                    .aspectRatio(16 / 9, contentMode: .fit)
                    .clipShape(
                        RoundedRectangle(
                            cornerRadius: SkydownLayout.messageBubbleRadius,
                            style: .continuous
                        )
                    )
                }

                Label(
                    thumbnailURL == nil
                        ? AppLocalized.text("videohub.youtube.invalid", fallback: "Kein gültiger YouTube-Video-Link")
                        : AppLocalized.text("videohub.youtube.valid", fallback: "YouTube-Video erkannt"),
                    systemImage: thumbnailURL == nil ? "exclamationmark.triangle.fill" : "checkmark.circle.fill"
                )
                .font(.inter(.footnote).weight(.semibold))
                .foregroundColor(
                    thumbnailURL == nil
                        ? AppColors.error(for: colorScheme)
                        : AppColors.youtube(for: colorScheme)
                )
            }
            .accessibilityElement(children: .combine)
        }
    }
}

private enum VideoHubLibraryRowPresentation {
    case featured
    case secondary
    case catalog
}

fileprivate func youTubeLibraryPosterURL(for video: SkydownVideoHubItem) -> URL? {
    guard let item = video.youTubeItem else { return nil }
    return skydownYouTubeThumbnailURL(from: item.urlString)
}

private struct VideoHubLibraryRow: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let video: SkydownVideoHubItem
    let isAdmin: Bool
    let isSelected: Bool
    let isPlaying: Bool
    let colorScheme: ColorScheme
    let rowIndex: Int
    let presentation: VideoHubLibraryRowPresentation
    let onSelect: () -> Void
    let onPlayToggle: () -> Void
    let onOpenReel: () -> Void
    let onOpenOriginal: () -> Void
    let onToggleHomeFeatured: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void

    private var routeTitle: String {
        if video.supportsInlinePlayback {
            return AppLocalized.text("videohub.route.reel", fallback: "Inline-Reel")
        }
        if video.opensOriginalInApp {
            return AppLocalized.text("videohub.route.original_in_app", fallback: "Original in App")
        }
        return AppLocalized.text("videohub.route.external", fallback: "Externer Clip")
    }

    private var routeDetail: String {
        if isAdmin {
            if video.isPlayable {
                return isSelected
                    ? AppLocalized.text(
                        "videohub.route.detail.admin_playable_selected",
                        fallback: "Dieser Clip ist im Player und kann sofort gestartet oder gestoppt werden."
                    )
                    : AppLocalized.text(
                        "videohub.route.detail.admin_playable_unselected",
                        fallback: "Ein Tap lädt den Clip in den Player. Er bleibt als Fokus-Video sichtbar."
                    )
            }
            if video.supportsInlinePlayback {
                return AppLocalized.text("videohub.route.detail.admin_reel_flow", fallback: "Der Clip läuft als In-App-Reel mit schnellem Preview-Flow.")
            }
            if video.opensOriginalInApp {
                return AppLocalized.text(
                    "videohub.route.detail.admin_original_flow",
                    fallback: "Das Original bleibt in der App erreichbar, inklusive Schließen und sicherem Rückweg."
                )
            }
            return AppLocalized.text("videohub.route.detail.admin_external_only", fallback: "Hier ist nur das externe Öffnen verfügbar.")
        }

        if video.supportsInlinePlayback {
            return AppLocalized.text("videohub.route.detail.user_reel", fallback: "Ein Tap startet die direkte Videoansicht ohne Zwischenschritt.")
        }
        if video.opensOriginalInApp {
            return AppLocalized.text(
                "videohub.route.detail.user_original",
                fallback: "Ein Tap öffnet die In-App-Originalansicht mit sicherem Rückweg zur App."
            )
        }
        return AppLocalized.text("videohub.route.detail.user_external", fallback: "Dieses Video öffnet aktuell über einen externen Link.")
    }

    private var routeAccent: Color {
        switch video.provider {
        case .youTube:
            return AppColors.youtube(for: colorScheme)
        case .mega:
            return AppColors.accentMystic(for: colorScheme)
        case .googleDrive:
            return AppColors.accent(for: colorScheme)
        case .firebaseStorage, .externalLink:
            return AppColors.accentMystic(for: colorScheme)
        }
    }

    private var primaryPlaybackEnabled: Bool {
        video.isPlayable || video.supportsInlinePlayback || video.opensOriginalInApp
    }

    private var primaryPlaybackAccent: Color {
        video.provider == .youTube ? AppColors.youtube(for: colorScheme) : AppColors.accent(for: colorScheme)
    }

    private var primaryPlaybackTitle: String {
        if video.isPlayable {
            return isPlaying
                ? AppLocalized.text("videohub.action.stop", fallback: "Stop")
                : AppLocalized.text("videohub.action.play", fallback: "Abspielen")
        }
        if video.supportsInlinePlayback {
            return AppLocalized.text("videohub.action.watch", fallback: "Ansehen")
        }
        return AppLocalized.text("videohub.action.open", fallback: "Öffnen")
    }

    private var primaryPlaybackSystemImage: String {
        if video.isPlayable {
            return isPlaying ? "stop.fill" : "play.fill"
        }
        if video.supportsInlinePlayback {
            return "play.rectangle.fill"
        }
        return "arrow.up.forward.square"
    }

    private func invokePrimaryPlayback() {
        if video.isPlayable {
            onPlayToggle()
        } else if video.supportsInlinePlayback {
            onOpenReel()
        } else {
            onOpenOriginal()
        }
    }

    private var libraryRowMetaLine: String {
        let date = skydownVideoDateFormatter.string(from: video.createdAt)
        switch presentation {
        case .catalog:
            return "\(video.projectName) · \(date)"
        case .secondary:
            var line = "\(video.projectName) · \(date)"
            if isAdmin {
                let visibilityLabel = video.isPublic
                    ? AppLocalized.text("videohub.visibility.public", fallback: "Öffentlich")
                    : AppLocalized.text("videohub.visibility.private", fallback: "Privat")
                line += " · \(visibilityLabel)"
                if video.isHomeFeatured { line += " · \(AppLocalized.text("videohub.meta.home", fallback: "Home"))" }
            }
            return line
        case .featured:
            var line = "\(video.projectName) · \(date)"
            if isAdmin {
                let visibilityLabel = video.isPublic
                    ? AppLocalized.text("videohub.visibility.public", fallback: "Öffentlich")
                    : AppLocalized.text("videohub.visibility.private", fallback: "Privat")
                line += " · \(visibilityLabel)"
                if video.isHomeFeatured { line += " · \(AppLocalized.text("videohub.meta.home", fallback: "Home"))" }
            }
            return line
        }
    }

    private var isCatalogOddStripe: Bool {
        presentation == .catalog && rowIndex % 2 == 1
    }

    private var thumbSize: (w: CGFloat, h: CGFloat) {
        switch presentation {
        case .secondary: (96, 54)
        case .catalog: (70, 40)
        case .featured: (0, 0)
        }
    }

    private var posterUrl: URL? { youTubeLibraryPosterURL(for: video) }

    var body: some View {
        Group {
            if presentation == .featured {
                featuredImmersive
            } else {
                listRow
            }
        }
        .padding(
            presentation == .featured
                ? EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0)
                : EdgeInsets(
                    top: presentation == .secondary ? 12 : 9,
                    leading: presentation == .secondary ? 15 : 12,
                    bottom: presentation == .secondary ? 12 : 9,
                    trailing: presentation == .secondary ? 15 : 12
                )
        )
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(
                cornerRadius: presentation == .featured ? 26
                    : (presentation == .secondary ? 20 : 17),
                style: .continuous
            )
            .fill(
                AppColors.cardBackground(for: colorScheme)
                    .opacity(
                        isCatalogOddStripe
                            ? 0.88
                            : (presentation == .catalog ? 0.91 : 0.98)
                    )
            )
        )
        .overlay(
            RoundedRectangle(
                cornerRadius: presentation == .featured ? 26
                    : (presentation == .secondary ? 20 : 17),
                style: .continuous
            )
            .stroke(
                AppColors.accent(for: colorScheme).opacity(
                    presentation == .featured ? 0.12
                        : (isCatalogOddStripe ? 0.11 : (presentation == .secondary ? 0.1 : 0.08))
                ),
                lineWidth: presentation == .featured ? 1.0 : 0.75
            )
        )
    }

    @ViewBuilder
    private var featuredImmersive: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNone) {
            ZStack(alignment: .bottomLeading) {
                Group {
                    if let url = posterUrl {
                        AsyncImage(url: url) { phase in
                            if case .success(let image) = phase {
                                image
                                    .resizable()
                                    .scaledToFill()
                            } else {
                                LinearGradient(
                                    colors: [
                                        routeAccent.opacity(0.9),
                                        AppColors.cinematicShadow(for: colorScheme).opacity(0.82)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            }
                        }
                    } else {
                        LinearGradient(
                            colors: [
                                routeAccent.opacity(0.9),
                                AppColors.cinematicShadow(for: colorScheme).opacity(0.82)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    }
                }
                .frame(maxWidth: .infinity)
                .aspectRatio(16.0 / 9.0, contentMode: .fit)
                .clipped()
                VStack {
                    Spacer(minLength: 0)
                    LinearGradient(
                        colors: [Color.clear, Color.black.opacity(0.72)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(height: 104)
                }
                HStack(alignment: .lastTextBaseline, spacing: SkydownLayout.stackSpacingCompact) {
                    Text(video.title)
                        .font(AppTypography.cardTitle)
                        .foregroundColor(.white)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                        .shadow(color: .black.opacity(0.4), radius: 3, y: 1)
                    Spacer()
                    Image(systemName: isSelected ? "play.rectangle.fill" : "video.fill")
                        .contentTransition(.symbolEffect(.replace))
                        .animation(SkydownMotion.microInteraction, value: isSelected)
                        .font(.body)
                        .foregroundColor(.white.opacity(0.45))
                }
                .padding(SkydownLayout.cardPadding)
            }
            .clipped()
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
                Text(libraryRowMetaLine)
                    .font(.inter(.caption))
                    .foregroundColor(AppColors.secondaryText(for: colorScheme).opacity(0.95))
                if isAdmin, !video.fileName.isEmpty {
                    Text(video.fileName)
                        .font(.inter(.caption2))
                        .foregroundColor(AppColors.secondaryText(for: colorScheme).opacity(0.9))
                        .lineLimit(1)
                }
                if isAdmin, !video.notes.isEmpty {
                    Text(video.notes)
                        .font(.inter(.caption))
                        .foregroundColor(AppColors.secondaryText(for: colorScheme).opacity(0.9))
                        .lineLimit(1)
                }
                if isAdmin {
                    HStack(spacing: SkydownLayout.stackSpacingPill) {
                        SkydownBrandActionButton(
                            title: isSelected
                                ? AppLocalized.text("videohub.action.in_player", fallback: "Im Player")
                                : AppLocalized.text("videohub.action.select", fallback: "Auswählen"),
                            systemImage: "rectangle.on.rectangle",
                            accent: AppColors.accent(for: colorScheme),
                            colorScheme: colorScheme,
                            role: .muted,
                            font: .inter(.caption).weight(.semibold),
                            cornerRadius: SkydownLayout.denseRadius,
                            verticalPadding: 8,
                            expandToFullWidth: true,
                            action: onSelect
                        )
                        .frame(maxWidth: .infinity, alignment: .leading)
                        SkydownBrandActionButton(
                            title: primaryPlaybackTitle,
                            systemImage: primaryPlaybackSystemImage,
                            accent: primaryPlaybackAccent,
                            colorScheme: colorScheme,
                            isEnabled: primaryPlaybackEnabled,
                            font: .inter(.caption).weight(.semibold),
                            cornerRadius: SkydownLayout.denseRadius,
                            verticalPadding: 8,
                            expandToFullWidth: true,
                            action: invokePrimaryPlayback
                        )
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                } else {
                    if video.supportsInlinePlayback {
                        SkydownBrandActionButton(
                            title: AppLocalized.text("videohub.action.direct_video", fallback: "Inline abspielen"),
                            systemImage: "play.rectangle.fill",
                            accent: AppColors.accentMystic(for: colorScheme),
                            colorScheme: colorScheme,
                            font: .inter(.caption).weight(.semibold),
                            cornerRadius: SkydownLayout.denseRadius,
                            verticalPadding: 9,
                            action: onOpenReel
                        )
                    } else if video.opensOriginalInApp {
                        SkydownBrandActionButton(
                            title: video.directOpenActionTitle,
                            systemImage: "arrow.up.forward.square",
                            accent: AppColors.accent(for: colorScheme),
                            colorScheme: colorScheme,
                            font: .inter(.caption).weight(.semibold),
                            cornerRadius: SkydownLayout.denseRadius,
                            verticalPadding: 9,
                            action: onOpenOriginal
                        )
                    }
                }

                if isAdmin {
                    VStack(spacing: SkydownLayout.stackSpacingPill) {
                        HStack(spacing: SkydownLayout.stackSpacingPill) {
                            SkydownBrandActionButton(
                                title: video.isHomeFeatured
                                    ? AppLocalized.text("videohub.action.home_on", fallback: "Auf Home")
                                    : AppLocalized.text("videohub.action.show_home", fallback: "Auf Home zeigen"),
                                systemImage: "house.fill",
                                accent: AppColors.accentHighlight(for: colorScheme),
                                colorScheme: colorScheme,
                                role: .muted,
                                font: .inter(.caption).weight(.semibold),
                                cornerRadius: SkydownLayout.denseRadius,
                                verticalPadding: 8,
                                expandToFullWidth: true,
                                action: onToggleHomeFeatured
                            )
                            .frame(maxWidth: .infinity, alignment: .leading)
                            SkydownBrandActionButton(
                                title: AppLocalized.text("videohub.action.edit", fallback: "Bearbeiten"),
                                systemImage: "slider.horizontal.3",
                                accent: AppColors.accentMystic(for: colorScheme),
                                colorScheme: colorScheme,
                                role: .muted,
                                font: .inter(.caption).weight(.semibold),
                                cornerRadius: SkydownLayout.denseRadius,
                                verticalPadding: 8,
                                expandToFullWidth: true,
                                action: onEdit
                            )
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }

                        SkydownBrandActionButton(
                            title: AppLocalized.text("videohub.action.delete", fallback: "Löschen"),
                            systemImage: "trash",
                            accent: AppColors.error(for: colorScheme),
                            colorScheme: colorScheme,
                            role: .muted,
                            font: .inter(.caption).weight(.semibold),
                            cornerRadius: SkydownLayout.denseRadius,
                            verticalPadding: 8,
                            expandToFullWidth: true,
                            action: onDelete
                        )
                    }
                }
            }
            .padding(SkydownLayout.cardPadding)
        }
    }

    @ViewBuilder
    private var listRow: some View {
        let metadataLayout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact))
            : AnyLayout(HStackLayout(alignment: .top, spacing: SkydownLayout.stackSpacingCompact))
        let actionLayout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: SkydownLayout.stackSpacingPill))
            : AnyLayout(HStackLayout(spacing: SkydownLayout.stackSpacingPill))
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
            metadataLayout {
                listThumb
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
                    Text(video.title)
                        .font(AppTypography.listTitle)
                        .foregroundColor(AppColors.text(for: colorScheme))
                        .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 2)
                        .fixedSize(horizontal: false, vertical: true)

                    Text(libraryRowMetaLine)
                        .font(AppTypography.listMeta)
                        .foregroundColor(AppColors.secondaryText(for: colorScheme))
                        .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 2)
                        .fixedSize(horizontal: false, vertical: true)

                    if !video.catalogMetadata.songTitle.isEmpty {
                        Label(video.catalogMetadata.songTitle, systemImage: "music.note")
                            .font(.inter(.caption).weight(.semibold))
                            .foregroundStyle(AppColors.spotify(for: colorScheme))
                            .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 1)
                            .accessibilityLabel("Zugehöriger Song: \(video.catalogMetadata.songTitle)")
                    }

                    if isAdmin, !video.fileName.isEmpty, presentation == .secondary {
                        Text(video.fileName)
                            .font(AppTypography.listMeta)
                            .foregroundColor(AppColors.secondaryText(for: colorScheme))
                            .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 1)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if !video.notes.isEmpty, presentation == .secondary {
                        Text(video.notes)
                            .font(AppTypography.listMeta)
                            .foregroundColor(AppColors.secondaryText(for: colorScheme))
                            .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 2)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                if !dynamicTypeSize.isAccessibilitySize { Spacer(minLength: 0) }
            }

            if presentation != .catalog {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingTick) {
                Text(routeTitle)
                    .font(.inter(.caption).weight(.semibold))
                    .foregroundColor(routeAccent.opacity(0.95))
                Text(
                    presentation == .secondary
                        ? (isAdmin
                            ? AppLocalized.text("videohub.route.secondary_admin", fallback: "Deine Auswahl geht direkt in den Player.")
                            : AppLocalized.text("videohub.route.secondary_user", fallback: "Ein Tap setzt den Fokus; der Player folgt oben.")
                        ) : routeDetail
                )
                .font(.inter(.caption2))
                .foregroundColor(AppColors.secondaryText(for: colorScheme).opacity(0.92))
                .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 2)
                .fixedSize(horizontal: false, vertical: true)
            }
            }

            if isAdmin {
                actionLayout {
                    SkydownBrandActionButton(
                        title: isSelected
                            ? AppLocalized.text("videohub.action.in_player", fallback: "Im Player")
                            : AppLocalized.text("videohub.action.select", fallback: "Auswählen"),
                        systemImage: "rectangle.on.rectangle",
                        accent: AppColors.accent(for: colorScheme),
                        colorScheme: colorScheme,
                        role: .muted,
                        font: .inter(.caption).weight(.semibold),
                        cornerRadius: SkydownLayout.denseRadius,
                        verticalPadding: 8,
                        expandToFullWidth: true,
                        action: onSelect
                    )
                    .frame(maxWidth: .infinity, alignment: .leading)
                    SkydownBrandActionButton(
                        title: primaryPlaybackTitle,
                        systemImage: primaryPlaybackSystemImage,
                        accent: primaryPlaybackAccent,
                        colorScheme: colorScheme,
                        isEnabled: primaryPlaybackEnabled,
                        font: .inter(.caption).weight(.semibold),
                        cornerRadius: SkydownLayout.denseRadius,
                        verticalPadding: 8,
                        expandToFullWidth: true,
                        action: invokePrimaryPlayback
                    )
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            } else {
                if video.supportsInlinePlayback {
                    SkydownBrandActionButton(
                        title: AppLocalized.text("videohub.action.direct_video", fallback: "Inline abspielen"),
                        systemImage: "play.rectangle.fill",
                        accent: AppColors.accentMystic(for: colorScheme),
                        colorScheme: colorScheme,
                        font: .inter(.caption).weight(.semibold),
                        cornerRadius: SkydownLayout.denseRadius,
                        verticalPadding: 9,
                        action: onOpenReel
                    )
                } else if video.opensOriginalInApp {
                    SkydownBrandActionButton(
                        title: video.directOpenActionTitle,
                        systemImage: "arrow.up.forward.square",
                        accent: AppColors.accent(for: colorScheme),
                        colorScheme: colorScheme,
                        font: .inter(.caption).weight(.semibold),
                        cornerRadius: SkydownLayout.denseRadius,
                        verticalPadding: 9,
                        action: onOpenOriginal
                    )
                }
            }

            if isAdmin {
                VStack(spacing: SkydownLayout.stackSpacingPill) {
                    HStack(spacing: SkydownLayout.stackSpacingPill) {
                        SkydownBrandActionButton(
                            title: video.isHomeFeatured
                                ? AppLocalized.text("videohub.action.home_on", fallback: "Auf Home")
                                : AppLocalized.text("videohub.action.show_home", fallback: "Auf Home zeigen"),
                            systemImage: "house.fill",
                            accent: AppColors.accentHighlight(for: colorScheme),
                            colorScheme: colorScheme,
                            role: .muted,
                            font: .inter(.caption).weight(.semibold),
                            cornerRadius: SkydownLayout.denseRadius,
                            verticalPadding: 8,
                            expandToFullWidth: true,
                            action: onToggleHomeFeatured
                        )
                        .frame(maxWidth: .infinity, alignment: .leading)
                        SkydownBrandActionButton(
                            title: AppLocalized.text("videohub.action.edit", fallback: "Bearbeiten"),
                            systemImage: "slider.horizontal.3",
                            accent: AppColors.accentMystic(for: colorScheme),
                            colorScheme: colorScheme,
                            role: .muted,
                            font: .inter(.caption).weight(.semibold),
                            cornerRadius: SkydownLayout.denseRadius,
                            verticalPadding: 8,
                            expandToFullWidth: true,
                            action: onEdit
                        )
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    SkydownBrandActionButton(
                        title: AppLocalized.text("videohub.action.delete", fallback: "Löschen"),
                        systemImage: "trash",
                        accent: AppColors.error(for: colorScheme),
                        colorScheme: colorScheme,
                        role: .muted,
                        font: .inter(.caption).weight(.semibold),
                        cornerRadius: SkydownLayout.denseRadius,
                        verticalPadding: 8,
                        expandToFullWidth: true,
                        action: onDelete
                    )
                }
            }
        }
    }

    @ViewBuilder
    private var listThumb: some View {
        ZStack(alignment: .bottomTrailing) {
            RoundedRectangle(cornerRadius: SkydownLayout.tightRadius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            routeAccent.opacity(0.88),
                            AppColors.cinematicShadow(for: colorScheme).opacity(0.72)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            if let url = posterUrl {
                AsyncImage(url: url) { phase in
                    if case .success(let image) = phase {
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } else {
                        Color.clear
                    }
                }
            }
            LinearGradient(
                colors: [Color.clear, Color.black.opacity(0.35)],
                startPoint: .top,
                endPoint: .bottom
            )
            Image(systemName: isSelected ? "play.rectangle.fill" : "video.fill")
                .contentTransition(.symbolEffect(.replace))
                .animation(SkydownMotion.microInteraction, value: isSelected)
                .font(.system(size: presentation == .secondary ? 18 : 14, weight: .semibold))
                .foregroundColor(.white.opacity(0.85))
                .padding(5)
        }
        .frame(width: thumbSize.w, height: thumbSize.h)
        .clipped()
        .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.tightRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: SkydownLayout.tightRadius, style: .continuous)
                .stroke(Color.white.opacity(0.1), lineWidth: 0.5)
        )
    }
}

private struct VideoOwnerEditPanel: View {
    let video: SkydownVideoHubItem
    let colorScheme: ColorScheme
    let catalogVideos: [SkydownVideoHubItem]
    let onCancel: () -> Void
    let onSave: (String, String, String, String, Bool, VideoCatalogMetadata) -> Void

    @State private var title: String
    @State private var projectName: String
    @State private var notes: String
    @State private var externalURL: String
    @State private var isPublic: Bool
    @State private var catalogMetadata: VideoCatalogMetadata

    private var sourceLabel: String {
        let fileName = video.fileName.trimmingCharacters(in: .whitespacesAndNewlines)
        return fileName.isEmpty ? video.provider.rawValue : fileName
    }

    private var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !projectName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        skydownYouTubeVideoID(from: externalURL) != nil
    }

    init(
        video: SkydownVideoHubItem,
        colorScheme: ColorScheme,
        catalogVideos: [SkydownVideoHubItem],
        onCancel: @escaping () -> Void,
        onSave: @escaping (String, String, String, String, Bool, VideoCatalogMetadata) -> Void
    ) {
        self.video = video
        self.colorScheme = colorScheme
        self.catalogVideos = catalogVideos
        self.onCancel = onCancel
        self.onSave = onSave
        _title = State(initialValue: video.title)
        _projectName = State(initialValue: video.projectName)
        _notes = State(initialValue: video.notes)
        _externalURL = State(initialValue: video.openURLString)
        _isPublic = State(initialValue: video.isPublic)
        _catalogMetadata = State(initialValue: video.catalogMetadata)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingRelaxed) {
            HStack(alignment: .top, spacing: SkydownLayout.stackSpacingCompact) {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
                    Text(AppLocalized.text("videohub.edit.title", fallback: "Video bearbeiten"))
                        .font(.inter(.headline).weight(.semibold))
                        .foregroundColor(AppColors.text(for: colorScheme))
                    Text("\(sourceLabel) · \(skydownVideoDateFormatter.string(from: video.createdAt))")
                        .font(.inter(.caption))
                        .foregroundColor(AppColors.secondaryText(for: colorScheme))
                        .lineLimit(1)
                }
                Spacer()
                SkydownBrandActionButton(
                    title: "",
                    systemImage: "xmark",
                    accent: AppColors.accentMystic(for: colorScheme),
                    colorScheme: colorScheme,
                    role: .muted,
                    font: .inter(.caption).weight(.bold),
                    cornerRadius: SkydownLayout.denseRadius,
                    verticalPadding: 6,
                    expandToFullWidth: false,
                    action: onCancel
                )
                .accessibilityLabel(AppLocalized.text("videohub.edit.close_a11y", fallback: "Editor schließen"))
            }

            NicmaUploadField(
                title: AppLocalized.text("videohub.field.external_link", fallback: "https://youtube.com/watch?v=…"),
                text: $externalURL,
                colorScheme: colorScheme,
                keyboard: .URL,
                autocapitalization: .never
            )

            YouTubeLinkPreviewCard(rawURL: externalURL, colorScheme: colorScheme)

            NicmaUploadField(
                title: AppLocalized.text("videohub.field.title", fallback: "Titel"),
                text: $title,
                colorScheme: colorScheme
            )

            NicmaUploadField(
                title: AppLocalized.text("videohub.field.project_artist", fallback: "Projekt / Artist"),
                text: $projectName,
                colorScheme: colorScheme
            )

            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
                Text(AppLocalized.text("videohub.field.notes", fallback: "Notizen"))
                    .font(.inter(.subheadline).weight(.semibold))
                    .foregroundColor(AppColors.text(for: colorScheme))

                TextEditor(text: $notes)
                    .frame(minHeight: 92)
                    .padding(12)
                    .scrollContentBackground(.hidden)
                    .background(AppColors.secondaryBackground(for: colorScheme))
                    .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.messageBubbleRadius, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: SkydownLayout.messageBubbleRadius, style: .continuous)
                            .stroke(AppColors.hairline(for: colorScheme), lineWidth: 1)
                    )
            }

            VideoCatalogEditor(metadata: $catalogMetadata, colorScheme: colorScheme, catalogVideos: catalogVideos)

            Toggle(isOn: $isPublic) {
                Label(
                    isPublic
                        ? AppLocalized.text("videohub.visibility.public_visible", fallback: "Öffentlich (sichtbar)")
                        : AppLocalized.text("videohub.visibility.private_hidden", fallback: "Privat (ausgeblendet)"),
                    systemImage: isPublic ? "checkmark.circle.fill" : "eye.slash.fill"
                )
                .font(.inter(.subheadline).weight(.semibold))
                .foregroundColor(AppColors.text(for: colorScheme))
            }
            .toggleStyle(SkydownPremiumToggleStyle(colorScheme: colorScheme))

            HStack(spacing: SkydownLayout.stackSpacingPill) {
                SkydownBrandActionButton(
                    title: AppLocalized.text("common.cancel", fallback: "Abbrechen"),
                    systemImage: "xmark",
                    accent: AppColors.accentMystic(for: colorScheme),
                    colorScheme: colorScheme,
                    role: .muted,
                    font: .inter(.subheadline).weight(.semibold),
                    cornerRadius: SkydownLayout.denseRadius,
                    verticalPadding: 11,
                    expandToFullWidth: true,
                    action: onCancel
                )
                .frame(maxWidth: .infinity, alignment: .leading)

                SkydownBrandActionButton(
                    title: AppLocalized.text("common.save", fallback: "Speichern"),
                    systemImage: "checkmark.circle.fill",
                    accent: AppColors.accent(for: colorScheme),
                    colorScheme: colorScheme,
                    isEnabled: canSave,
                    font: .inter(.subheadline).weight(.semibold),
                    cornerRadius: SkydownLayout.denseRadius,
                    verticalPadding: 11,
                    expandToFullWidth: true,
                    action: { onSave(title, projectName, notes, externalURL, isPublic, catalogMetadata.normalized) }
                )
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(SkydownLayout.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.secondaryBackground(for: colorScheme).opacity(0.74))
        .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius, style: .continuous)
                .stroke(AppColors.hairline(for: colorScheme), lineWidth: 1)
        )
        .accessibilityIdentifier("video.hub.owner.edit")
    }
}

private struct VideoReelViewer: View {
    let videos: [SkydownVideoHubItem]
    let initialIndex: Int
    let onSelectVideo: (SkydownVideoHubItem) -> Bool
    @ObservedObject private var playbackManager: VideoPlaybackManager
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var currentIndex: Int
    @State private var playbackTicket: NativeVideoPlaybackPolicy.Ticket?
    @State private var didRequestInitialPlayback = false
    @State private var isTransitioning = false
    private var player: AVPlayer { playbackManager.player }
    private var isPlaying: Bool {
        videos.indices.contains(currentIndex) && playbackManager.isCurrent(videos[currentIndex]) && playbackManager.playingVideoID == videos[currentIndex].id
    }

    private var reelPreparingOverlayShowAnimation: Animation {
        SkydownMotion.preferredEmphasizedTransition(accessibilityReduceMotion: reduceMotion)
    }

    private var reelPreparingOverlayHideAnimation: Animation {
        SkydownMotion.preferredStatusTransition(accessibilityReduceMotion: reduceMotion)
    }

    init(
        videos: [SkydownVideoHubItem],
        initialIndex: Int,
        playbackManager: VideoPlaybackManager,
        onSelectVideo: @escaping (SkydownVideoHubItem) -> Bool
    ) {
        self.videos = videos
        self.initialIndex = initialIndex
        _playbackManager = ObservedObject(wrappedValue: playbackManager)
        self.onSelectVideo = onSelectVideo
        _currentIndex = State(initialValue: initialIndex)
    }

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .top) {
                Color.black
                    .ignoresSafeArea()

                TabView(selection: $currentIndex) {
                    ForEach(Array(videos.enumerated()), id: \.element.id) { index, video in
                        ZStack(alignment: .bottomLeading) {
                            if index == currentIndex && video.usesEmbeddedPreview {
                                ExternalVideoEmbedSurface(urlString: video.embedURL)
                                    .ignoresSafeArea()
                            } else if index == currentIndex && video.isPlayable {
                                VideoPlayer(player: player)
                                    .ignoresSafeArea()
                            } else {
                                Rectangle()
                                    .fill(Color.black)
                                    .overlay {
                                        VStack(spacing: SkydownLayout.stackSpacingCompact) {
                                            Image(systemName: "play.rectangle.fill")
                                                .font(.system(size: 48, weight: .bold))
                                                .foregroundColor(.white.opacity(0.72))

                                            Text(video.title)
                                                .font(.inter(.headline).weight(.bold))
                                                .foregroundColor(.white)

                                            Text(video.projectName)
                                                .font(.inter(.subheadline))
                                                .foregroundColor(.white.opacity(0.68))
                                        }
                                    }
                            }

                            LinearGradient(
                                colors: [
                                    .clear,
                                    Color.black.opacity(0.20),
                                    Color.black.opacity(0.84)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )

                            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingDense) {
                                Text(video.projectName.uppercased())
                                    .font(.inter(.caption2).weight(.semibold))
                                    .foregroundColor(.white.opacity(0.68))

                                Text(video.title)
                                    .font(AppTypography.cardTitle)
                                    .foregroundColor(.white)
                                    .lineLimit(2)

                                if !video.notes.isEmpty {
                                    Text(video.notes)
                                        .font(.inter(.caption))
                                        .foregroundColor(.white.opacity(0.72))
                                        .lineLimit(3)
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.bottom, 30)
                            .padding(.trailing, 54)

                            if index == currentIndex && video.isPlayable && !video.usesEmbeddedPreview {
                                VStack {
                                    Spacer()

                                    HStack {
                                        Spacer()

                                        SkydownVideoFullscreenControlBar(
                                            isPlaying: isPlaying,
                                            showsClipNavigation: videos.count > 1,
                                            canGoToPreviousClip: currentIndex > 0,
                                            canGoToNextClip: currentIndex < videos.count - 1,
                                            onPreviousClip: goToPreviousVideo,
                                            onRewind: { seekCurrentVideo(by: -10) },
                                            onPlayPause: togglePlayback,
                                            onForward: { seekCurrentVideo(by: 10) },
                                            onNextClip: goToNextVideo,
                                            onClose: { dismiss() }
                                        )
                                    }
                                    .padding(.trailing, 20)
                                    .padding(.bottom, 82)
                                    .frame(maxWidth: .infinity)
                                }
                                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                                .zIndex(6)
                            }
                        }
                        .rotationEffect(.degrees(90))
                        .frame(width: proxy.size.width, height: proxy.size.height)
                        .tag(index)
                    }
                }
                .frame(width: proxy.size.height, height: proxy.size.width)
                .rotationEffect(.degrees(-90))
                .offset(
                    x: (proxy.size.width - proxy.size.height) / 2,
                    y: (proxy.size.height - proxy.size.width) / 2
                )
                .tabViewStyle(.page(indexDisplayMode: .never))

                if videos.count > 1 {
                    HStack {
                        Spacer()
                        ReelProgressRail(currentIndex: currentIndex, count: videos.count)
                    }
                    .padding(.trailing, 14)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .zIndex(8)
                }

                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingTick) {
                        Text(AppLocalized.text("videohub.reel.brand_title", fallback: "Skydown Entertainment"))
                            .font(.inter(.subheadline).weight(.semibold))
                            .foregroundColor(.white.opacity(0.92))

                        Text(
                            String(
                                format: AppLocalized.text("videohub.reel.position_format", fallback: "%1$d von %2$d"),
                                currentIndex + 1,
                                videos.count
                            )
                        )
                            .font(.inter(.caption).weight(.semibold))
                            .foregroundColor(.white.opacity(0.70))

                        if videos.count > 1 {
                            Text(AppLocalized.text("videohub.reel.swipe_hint", fallback: "Vertikal durch alle Clips wischen."))
                                .font(.inter(.caption).weight(.medium))
                                .foregroundColor(.white.opacity(0.58))
                        }
                    }

                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, max(proxy.safeAreaInsets.top + 12, 22))
                .frame(maxWidth: .infinity, alignment: .top)
                .zIndex(1_100)

                SkydownVideoFullscreenCloseButton {
                    dismiss()
                }
                .position(
                    x: max(proxy.size.width - 46, 46),
                    y: max(proxy.safeAreaInsets.top + 48, 56)
                )
                .zIndex(2_000)

                if isTransitioning {
                    VStack(spacing: SkydownLayout.stackSpacingPill) {
                        SkydownPremiumCircularProgress(
                            tint: .white,
                            colorScheme: .dark,
                            scale: 0.78
                        )
                        Text(AppLocalized.text("videohub.reel.preparing", fallback: "Clip wird vorbereitet…"))
                            .font(.inter(.caption).weight(.semibold))
                            .foregroundColor(.white.opacity(0.86))
                    }
                    .padding(.horizontal, SkydownLayout.cardPadding)
                    .padding(.vertical, 12)
                    .background(
                        LinearGradient(
                            colors: [
                                Color.black.opacity(0.58),
                                Color.white.opacity(0.10)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        in: RoundedRectangle(cornerRadius: SkydownLayout.compactRadius, style: .continuous)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: SkydownLayout.compactRadius, style: .continuous)
                            .stroke(Color.white.opacity(0.18), lineWidth: 1)
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                    .transition(.opacity)
                    .zIndex(12)
                }
            }
        }
        .onAppear {
            guard !didRequestInitialPlayback else { return }
            didRequestInitialPlayback = true
            withAnimation(reelPreparingOverlayShowAnimation) {
                isTransitioning = true
            }
            playCurrent()
            let outDelay = reduceMotion ? 0.0 : 0.28
            DispatchQueue.main.asyncAfter(deadline: .now() + outDelay) {
                withAnimation(reelPreparingOverlayHideAnimation) {
                    isTransitioning = false
                }
            }
        }
        .onChange(of: currentIndex) { _, _ in
            withAnimation(reelPreparingOverlayShowAnimation) {
                isTransitioning = true
            }
            playCurrent()
            let outDelay = reduceMotion ? 0.0 : 0.24
            DispatchQueue.main.asyncAfter(deadline: .now() + outDelay) {
                withAnimation(reelPreparingOverlayHideAnimation) {
                    isTransitioning = false
                }
            }
        }
        .onDisappear {
            playbackManager.pauseIfCurrent(playbackTicket)
        }
    }

    private var currentVideoSupportsAppControls: Bool {
        guard videos.indices.contains(currentIndex) else { return false }
        let video = videos[currentIndex]
        return video.isPlayable && !video.usesEmbeddedPreview && playbackManager.isCurrent(video)
    }

    private func togglePlayback() {
        guard videos.indices.contains(currentIndex), videos[currentIndex].isPlayable,
              !videos[currentIndex].usesEmbeddedPreview else { return }
        if isPlaying {
            playbackManager.pauseForNavigation()
        } else {
            guard videos.indices.contains(currentIndex), onSelectVideo(videos[currentIndex]) else { return }
            playbackTicket = playbackManager.play(video: videos[currentIndex])
        }
    }

    private func goToPreviousVideo() {
        guard currentIndex > 0 else { return }
        currentIndex -= 1
    }

    private func goToNextVideo() {
        guard currentIndex < videos.count - 1 else { return }
        currentIndex += 1
    }

    private func seekCurrentVideo(by seconds: Double) {
        guard currentVideoSupportsAppControls else { return }
        playbackTicket = playbackManager.seek(by: seconds, video: videos[currentIndex]) ?? playbackTicket
    }

    private func playCurrent() {
        guard videos.indices.contains(currentIndex),
              onSelectVideo(videos[currentIndex]) else {
            playbackManager.pauseIfCurrent(playbackTicket)
            return
        }
        playbackTicket = playbackManager.play(video: videos[currentIndex])
    }
}

private struct ReelProgressRail: View {
    let currentIndex: Int
    let count: Int

    var body: some View {
        VStack(spacing: SkydownLayout.stackSpacingDense) {
            ForEach(0..<count, id: \.self) { index in
                Capsule()
                    .fill(Color.white.opacity(index == currentIndex ? 0.96 : 0.34))
                    .frame(width: 4, height: index == currentIndex ? 28 : 9)
            }
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 10)
        .background(Color.black.opacity(0.30), in: Capsule())
    }
}

struct VideoEquipmentCard: View {
    let colorScheme: ColorScheme
    let items: [SkydownVideoEquipmentItem]
    let onSelectItem: (SkydownVideoEquipmentItem) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingRelaxed) {
            Text(AppLocalized.text("videohub.equipment.section_title", fallback: "Equipment & Software"))
                .font(.inter(.headline))
                .foregroundColor(AppColors.text(for: colorScheme))

            Text(AppLocalized.text("videohub.equipment.section_subtitle", fallback: "Visueller Stack für Aufnahme, Edit und Finish."))
                .font(.inter(.subheadline))
                .foregroundColor(AppColors.secondaryText(for: colorScheme))

            if items.isEmpty {
                SkydownStatePanel(
                    title: AppLocalized.text("videohub.equipment.section_title", fallback: "Equipment & Software"),
                    message: AppLocalized.text("videohub.equipment.empty", fallback: "Equipment wird vorbereitet und erscheint hier in Kürze."),
                    colorScheme: colorScheme, systemImage: "camera"
                )
            } else {
                VStack(spacing: SkydownLayout.stackSpacingPill) {
                    ForEach(items) { item in
                        VideoEquipmentRow(
                            item: item,
                            colorScheme: colorScheme,
                            onTap: {
                                onSelectItem(item)
                            }
                        )
                    }
                }
            }
        }
        .padding(SkydownLayout.panelPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: SkydownLayout.elevatedPanelRadius, style: .continuous)
                .fill(AppColors.cardBackground(for: colorScheme))
        )
        .overlay(
            RoundedRectangle(cornerRadius: SkydownLayout.elevatedPanelRadius, style: .continuous)
                .stroke(AppColors.hairline(for: colorScheme), lineWidth: 1)
        )
    }
}

private struct VideoHubQuickActionDock: View {
    let colorScheme: ColorScheme
    let isUploadOpen: Bool
    let onOpenUpload: () -> Void

    var body: some View {
        VStack(alignment: .trailing, spacing: SkydownLayout.stackSpacingPill) {
            SkydownPremiumIconAction(
                systemImage: isUploadOpen ? "xmark.circle.fill" : "play.rectangle.fill",
                tint: AppColors.accent(for: colorScheme),
                colorScheme: colorScheme,
                isSelected: isUploadOpen,
                size: 54,
                iconSize: 22,
                accessibilityLabel: isUploadOpen
                    ? AppLocalized.text("common.close", fallback: "Schließen")
                    : AppLocalized.text("videohub.dock.upload", fallback: "YouTube-Link"),
                action: onOpenUpload
            )
        }
    }
}

struct VideoEquipmentRow: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let item: SkydownVideoEquipmentItem
    let colorScheme: ColorScheme
    var onTap: () -> Void = {}

    private var imageURL: URL? {
        guard let value = item.imageURLString, !value.isEmpty else { return nil }
        return URL(string: value)
    }

    var body: some View {
        Button(action: onTap) {
            rowContent
        }
        .buttonStyle(.plain)
        .skydownTactileAction()
    }

    private var rowContent: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact))
            : AnyLayout(HStackLayout(alignment: .top, spacing: SkydownLayout.stackSpacingCompact))
        return layout {
            equipmentArtwork

            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
                Text(item.title)
                    .font(AppTypography.cardTitle)
                    .foregroundColor(AppColors.text(for: colorScheme))

                Text(item.detail)
                    .font(.inter(.subheadline))
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
                    .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 3)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.secondaryBackground(for: colorScheme))
        .overlay(
            RoundedRectangle(cornerRadius: SkydownLayout.messageBubbleRadius, style: .continuous)
                .stroke(AppColors.hairline(for: colorScheme), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.messageBubbleRadius, style: .continuous))
    }

    private var equipmentArtwork: some View {
        ZStack {
            RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            AppColors.accentMystic(for: colorScheme).opacity(0.88),
                            AppColors.accent(for: colorScheme).opacity(0.68)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            if let imageURL {
                AsyncImage(url: imageURL) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    default:
                        fallbackEquipmentArtwork
                    }
                }
            } else {
                fallbackEquipmentArtwork
            }
        }
        .frame(width: 72, height: 72)
        .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous))
    }

    private var fallbackEquipmentArtwork: some View {
        Image(systemName: "camera.metering.spot")
            .font(.title3.weight(.bold))
            .foregroundColor(.white.opacity(0.9))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}




struct VideoYouTubeRow: View {
    let item: SkydownYouTubeVideoItem
    let colorScheme: ColorScheme
    let onPlay: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: SkydownLayout.stackSpacingCompact) {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
                Text(item.title)
                    .font(.inter(.subheadline).weight(.bold))
                    .foregroundColor(AppColors.text(for: colorScheme))

                if !item.subtitle.isEmpty {
                    Text(item.subtitle)
                        .font(.inter(.subheadline))
                        .foregroundColor(AppColors.secondaryText(for: colorScheme))
                }
            }

            Spacer()

            SkydownPremiumLinkSurface(
                title: AppLocalized.text("videohub.youtube_row.play", fallback: "YouTube"),
                systemImage: "play.rectangle.fill",
                tint: AppColors.youtube(for: colorScheme),
                colorScheme: colorScheme,
                isExpanded: false,
                action: onPlay
            )
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.secondaryBackground(for: colorScheme))
        .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.messageBubbleRadius, style: .continuous))
    }
}

struct VideoPublicConfigEditorCard: View {
    let colorScheme: ColorScheme
    @ObservedObject var viewModel: SkydownVideoHubViewModel
    @State private var pendingUploadTarget: VideoPublicConfigImageTarget?
    @State private var activeUploadTarget: VideoPublicConfigImageTarget?
    private let editableImageUploadService = EditableImageAssetUploadService()

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingComfortable) {
            Text(AppLocalized.text("videohub.editor.title", fallback: "Videography-Editor"))
                .font(.inter(.headline))
                .foregroundColor(AppColors.text(for: colorScheme))

            Text(AppLocalized.text("videohub.editor.intro", fallback: "Owner und Video-Admins verwalten hier Equipment und empfohlene Kollaborationen. Bilder sind picker-first und werden mit Live-Vorschau angewendet."))
                .font(.inter(.subheadline))
                .foregroundColor(AppColors.secondaryText(for: colorScheme))

            Text(AppLocalized.text("videohub.editor.save_hint", fallback: "Du kannst Einträge hinzufügen, ersetzen oder entfernen. Öffentliche Daten gehen erst nach dem Speichern live."))
                .font(.inter(.footnote).weight(.medium))
                .foregroundColor(AppColors.secondaryText(for: colorScheme))

            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
                Text(AppLocalized.text("videohub.editor.equipment_heading", fallback: "Equipment"))
                    .font(.inter(.subheadline).weight(.semibold))
                    .foregroundColor(AppColors.text(for: colorScheme))

                ForEach(Array(viewModel.publicConfig.equipmentItems.enumerated()), id: \.element.id) { _, item in
                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
                        NicmaUploadField(
                            title: AppLocalized.text("videohub.field.title", fallback: "Titel"),
                            text: Binding(
                                get: { item.title },
                                set: { viewModel.updateEquipmentItem(item.id, title: $0) }
                            ),
                            colorScheme: colorScheme
                        )
                        NicmaUploadField(
                            title: AppLocalized.text("videohub.field.detail", fallback: "Details"),
                            text: Binding(
                                get: { item.detail },
                                set: { viewModel.updateEquipmentItem(item.id, detail: $0) }
                            ),
                            colorScheme: colorScheme
                        )
                        EditableImageField(
                            title: AppLocalized.text("videohub.editor.equipment_image_title", fallback: "Equipment-Bild"),
                            imageURL: Binding(
                                get: { item.imageURLString ?? "" },
                                set: { viewModel.updateEquipmentItem(item.id, imageURLString: $0) }
                            ),
                            colorScheme: colorScheme,
                            isUploading: activeUploadTarget == .equipment(item.id),
                            uploadStatusText: AppLocalized.text("videohub.editor.equipment_upload_status", fallback: "Applying equipment image…"),
                            onPickImage: { pendingUploadTarget = .equipment(item.id) },
                            onRemoveImage: { removeEditableImage(for: .equipment(item.id)) }
                        )
                        SkydownBrandActionButton(
                            title: AppLocalized.text("videohub.editor.remove_entry", fallback: "Remove entry"),
                            systemImage: "trash",
                            accent: AppColors.error(for: colorScheme),
                            colorScheme: colorScheme,
                            role: .muted,
                            font: .inter(.caption).weight(.semibold),
                            cornerRadius: SkydownLayout.denseRadius,
                            verticalPadding: 8,
                            expandToFullWidth: true,
                            action: { viewModel.removeEquipmentItem(item.id) }
                        )
                    }
                    .padding(14)
                    .background(AppColors.secondaryBackground(for: colorScheme))
                    .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.messageBubbleRadius, style: .continuous))
                }

                SkydownBrandActionButton(
                    title: AppLocalized.text("videohub.editor.add_equipment", fallback: "Add equipment"),
                    systemImage: "plus.circle.fill",
                    accent: AppColors.accent(for: colorScheme),
                    colorScheme: colorScheme,
                    role: .muted,
                    font: .inter(.subheadline).weight(.semibold),
                    cornerRadius: SkydownLayout.denseRadius,
                    verticalPadding: 10,
                    action: { viewModel.addEquipmentItem() }
                )
            }

            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
                Text(AppLocalized.text("videohub.editor.collabs_heading", fallback: "Empfohlene Kollaborationen"))
                    .font(.inter(.subheadline).weight(.semibold))
                    .foregroundColor(AppColors.text(for: colorScheme))

                ForEach(Array(viewModel.publicConfig.collaborationItems.enumerated()), id: \.element.id) { _, item in
                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
                        NicmaUploadField(
                            title: AppLocalized.text("videohub.field.name", fallback: "Name"),
                            text: Binding(
                                get: { item.name },
                                set: { viewModel.updateCollaborationItem(item.id, name: $0) }
                            ),
                            colorScheme: colorScheme
                        )
                        NicmaUploadField(
                            title: AppLocalized.text("videohub.field.role", fallback: "Role"),
                            text: Binding(
                                get: { item.role },
                                set: { viewModel.updateCollaborationItem(item.id, role: $0) }
                            ),
                            colorScheme: colorScheme
                        )
                        NicmaUploadField(
                            title: AppLocalized.text("videohub.field.highlight", fallback: "Highlight"),
                            text: Binding(
                                get: { item.highlight },
                                set: { viewModel.updateCollaborationItem(item.id, highlight: $0) }
                            ),
                            colorScheme: colorScheme
                        )
                        NicmaUploadField(
                            title: AppLocalized.text("videohub.field.vibe", fallback: "Vibe"),
                            text: Binding(
                                get: { item.vibe },
                                set: { viewModel.updateCollaborationItem(item.id, vibe: $0) }
                            ),
                            colorScheme: colorScheme
                        )
                        EditableImageField(
                            title: AppLocalized.text("videohub.editor.collab_image_title", fallback: "Kollaborationsbild"),
                            imageURL: Binding(
                                get: { item.imageURLString ?? "" },
                                set: { viewModel.updateCollaborationItem(item.id, imageURLString: $0) }
                            ),
                            colorScheme: colorScheme,
                            isUploading: activeUploadTarget == .collaboration(item.id),
                            uploadStatusText: AppLocalized.text("videohub.editor.collab_upload_status", fallback: "Kollaborationsbild wird angewendet…"),
                            onPickImage: { pendingUploadTarget = .collaboration(item.id) },
                            onRemoveImage: { removeEditableImage(for: .collaboration(item.id)) }
                        )
                        NicmaUploadField(
                            title: AppLocalized.text("videohub.field.spotify_artist_id", fallback: "Spotify artist ID"),
                            text: Binding(
                                get: { item.spotifyArtistID ?? "" },
                                set: { viewModel.updateCollaborationItem(item.id, spotifyArtistID: $0) }
                            ),
                            colorScheme: colorScheme,
                            autocapitalization: .never
                        )
                        NicmaUploadField(
                            title: AppLocalized.text("videohub.field.instagram_url", fallback: "Instagram URL"),
                            text: Binding(
                                get: { item.instagramURLString ?? "" },
                                set: { viewModel.updateCollaborationItem(item.id, instagramURLString: $0) }
                            ),
                            colorScheme: colorScheme,
                            keyboard: .URL,
                            autocapitalization: .never
                        )
                        NicmaUploadField(
                            title: AppLocalized.text("videohub.field.youtube_url", fallback: "YouTube URL"),
                            text: Binding(
                                get: { item.youtubeURLString ?? "" },
                                set: { viewModel.updateCollaborationItem(item.id, youtubeURLString: $0) }
                            ),
                            colorScheme: colorScheme,
                            keyboard: .URL,
                            autocapitalization: .never
                        )
                        SkydownBrandActionButton(
                            title: AppLocalized.text("videohub.editor.remove_collab", fallback: "Kollaboration entfernen"),
                            systemImage: "trash",
                            accent: AppColors.error(for: colorScheme),
                            colorScheme: colorScheme,
                            role: .muted,
                            font: .inter(.caption).weight(.semibold),
                            cornerRadius: SkydownLayout.denseRadius,
                            verticalPadding: 8,
                            expandToFullWidth: true,
                            action: { viewModel.removeCollaborationItem(item.id) }
                        )
                    }
                    .padding(14)
                    .background(AppColors.secondaryBackground(for: colorScheme))
                    .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.messageBubbleRadius, style: .continuous))
                }

                SkydownBrandActionButton(
                    title: AppLocalized.text("videohub.editor.add_collab", fallback: "Kollaboration hinzufügen"),
                    systemImage: "plus.circle.fill",
                    accent: AppColors.accentMystic(for: colorScheme),
                    colorScheme: colorScheme,
                    role: .muted,
                    font: .inter(.subheadline).weight(.semibold),
                    cornerRadius: SkydownLayout.denseRadius,
                    verticalPadding: 10,
                    action: { viewModel.addCollaborationItem() }
                )
            }

            SkydownBrandActionButton(
                title: AppLocalized.text("videohub.editor.save_public", fallback: "Öffentliche Daten speichern"),
                systemImage: "square.and.arrow.down.fill",
                accent: AppColors.accentMystic(for: colorScheme),
                colorScheme: colorScheme,
                isEnabled: !viewModel.isSavingPublicConfig,
                isLoading: viewModel.isSavingPublicConfig,
                font: .inter(.headline),
                cornerRadius: SkydownLayout.denseRadius,
                verticalPadding: 14,
                action: {
                    Task {
                        await viewModel.savePublicConfig()
                    }
                }
            )
        }
        .padding(SkydownLayout.panelPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: SkydownLayout.elevatedPanelRadius, style: .continuous)
                .fill(AppColors.cardBackground(for: colorScheme))
        )
        .overlay(
            RoundedRectangle(cornerRadius: SkydownLayout.elevatedPanelRadius, style: .continuous)
                .stroke(AppColors.hairline(for: colorScheme), lineWidth: 1)
        )
        .sheet(item: $pendingUploadTarget) { target in
            SingleImagePicker { provider in
                handleEditableImageProvider(provider, for: target)
            }
        }
    }

    private func handleEditableImageProvider(
        _ temporaryFileURL: URL?,
        for target: VideoPublicConfigImageTarget
    ) {
        pendingUploadTarget = nil

        guard let temporaryFileURL else {
            return
        }

        Task {
            await MainActor.run {
                activeUploadTarget = target
            }
            do {
                let previousURL = currentEditableImageURL(for: target)
                defer { try? FileManager.default.removeItem(at: temporaryFileURL) }
                let data = try await PickedImageUploadPreparation.normalizedJPEGData(fromTemporaryFileURL: temporaryFileURL)
                let url = try await editableImageUploadService.uploadImageData(data)
                if previousURL != url {
                    try? await editableImageUploadService.deleteImage(at: previousURL)
                }
                await MainActor.run {
                    switch target {
                    case .equipment(let itemId):
                        viewModel.updateEquipmentItem(itemId, imageURLString: url)
                    case .collaboration(let itemId):
                        viewModel.updateCollaborationItem(itemId, imageURLString: url)
                    }
                    viewModel.toastMessage = AppLocalized.text("videohub.toast.image_saved", fallback: "Image uploaded and applied.")
                    viewModel.toastStyle = .success
                    viewModel.showToast = true
                }
            } catch {
                await MainActor.run {
                    viewModel.toastMessage = String(
                        format: AppLocalized.text(
                            "videohub.toast.image_upload_failed_format",
                            fallback: "Could not upload image: %@"
                        ),
                        error.localizedDescription
                    )
                    viewModel.toastStyle = .error
                    viewModel.showToast = true
                }
            }

            await MainActor.run {
                activeUploadTarget = nil
            }
        }
    }

    private func currentEditableImageURL(for target: VideoPublicConfigImageTarget) -> String {
        switch target {
        case .equipment(let itemId):
            return viewModel.publicConfig.equipmentItems.first { $0.id == itemId }?.imageURLString ?? ""
        case .collaboration(let itemId):
            return viewModel.publicConfig.collaborationItems.first { $0.id == itemId }?.imageURLString ?? ""
        }
    }

    private func removeEditableImage(for target: VideoPublicConfigImageTarget) {
        let previousURL = currentEditableImageURL(for: target)
        switch target {
        case .equipment(let itemId):
            viewModel.updateEquipmentItem(itemId, imageURLString: "")
        case .collaboration(let itemId):
            viewModel.updateCollaborationItem(itemId, imageURLString: "")
        }

        Task {
            do {
                try await editableImageUploadService.deleteImage(at: previousURL)
                await MainActor.run {
                    viewModel.toastMessage = AppLocalized.text("videohub.toast.image_removed", fallback: "Image removed.")
                    viewModel.toastStyle = .success
                    viewModel.showToast = true
                }
            } catch {
                await MainActor.run {
                    viewModel.toastMessage = String(
                        format: AppLocalized.text(
                            "videohub.toast.image_removed_delete_failed_format",
                            fallback: "Image removed. Old upload could not be deleted: %@"
                        ),
                        error.localizedDescription
                    )
                    viewModel.toastStyle = .error
                    viewModel.showToast = true
                }
            }
        }
    }
}

private enum VideoPublicConfigImageTarget: Equatable, Identifiable {
    case equipment(String)
    case collaboration(String)

    var id: String {
        switch self {
        case .equipment(let itemId):
            return "equipment-\(itemId)"
        case .collaboration(let itemId):
            return "collaboration-\(itemId)"
        }
    }
}

struct SkydownSelectedVideoRow: View {
    let file: SkydownSelectedVideoFile
    let colorScheme: ColorScheme
    let onRemove: () -> Void

    var body: some View {
        HStack(spacing: SkydownLayout.stackSpacingCompact) {
            SkydownPremiumIconSurface(
                systemImage: "video.fill",
                tint: AppColors.accentMystic(for: colorScheme),
                colorScheme: colorScheme,
                size: SkydownLayout.iconActionSurfaceSize,
                iconSize: 15
            )

            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
                Text(file.fileName)
                    .font(.inter(.subheadline).weight(.semibold))
                    .foregroundColor(AppColors.text(for: colorScheme))
                    .lineLimit(1)

                Text(ByteCountFormatter.string(fromByteCount: file.fileSizeInBytes, countStyle: .file))
                    .font(.inter(.caption))
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
            }

            Spacer()

            SkydownPremiumIconAction(
                systemImage: "xmark",
                tint: AppColors.error(for: colorScheme),
                colorScheme: colorScheme,
                size: SkydownLayout.iconActionCompactSurfaceSize,
                iconSize: 12,
                accessibilityLabel: AppLocalized.text("common.remove", fallback: "Remove"),
                action: onRemove
            )
        }
        .padding(12)
        .background(
            LinearGradient(
                colors: [
                    AppColors.secondaryBackground(for: colorScheme).opacity(colorScheme == .dark ? 0.78 : 0.62),
                    AppColors.accentMystic(for: colorScheme).opacity(colorScheme == .dark ? 0.12 : 0.08)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .overlay(
            RoundedRectangle(cornerRadius: SkydownLayout.messageBubbleRadius, style: .continuous)
                .stroke(AppColors.hairline(for: colorScheme), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.messageBubbleRadius, style: .continuous))
    }
}

private enum VideoHubPresentedSheet: Identifiable, Equatable {
    case youTube(SkydownYouTubeVideoItem)

    var id: String {
        switch self {
        case .youTube(let item):
            return "youtube-\(item.id)"
        }
    }
}

private struct VideoOriginalViewerTarget: Identifiable {
    let id = UUID()
    let catalogVideoID: String?
    let urlString: String
    let title: String

    init(catalogVideoID: String? = nil, urlString: String, title: String) {
        self.catalogVideoID = catalogVideoID
        self.urlString = urlString
        self.title = title
    }
}

struct SkydownOriginalVideoDestinationView: View {
    let urlString: String
    let title: String

    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.colorScheme) private var colorScheme
    @StateObject private var playbackOwner: VideoPlaybackManager
    @State private var playbackTicket: NativeVideoPlaybackPolicy.Ticket?
    @State private var didRequestInitialPlayback = false
    private let sourceVideoID: String
    private let sourceIsCurrent: (() -> Bool)?
    private var player: AVPlayer { playbackOwner.player }
    private var source: NativeVideoPlaybackPolicy.Identity { .init(id: sourceVideoID, sourceURL: urlString) }
    private var isPlaying: Bool { playbackOwner.isCurrent(source: source) && playbackOwner.playingVideoID == sourceVideoID }

    init(urlString: String, title: String, playbackOwner: VideoPlaybackManager? = nil,
         sourceVideoID: String? = nil, sourceIsCurrent: (() -> Bool)? = nil) {
        self.urlString = urlString; self.title = title
        self.sourceVideoID = sourceVideoID ?? "original:" + urlString
        self.sourceIsCurrent = sourceIsCurrent
        _playbackOwner = StateObject(wrappedValue: playbackOwner ?? VideoPlaybackManager())
    }

    private var directVideoURL: URL? {
        guard skydownIsLikelyDirectVideoURL(urlString) else { return nil }
        return URL(string: urlString)
    }

    private var resolvedURL: URL? {
        URL(string: urlString)
    }

    var body: some View {
        Group {
            if directVideoURL != nil && (sourceIsCurrent?() ?? true) {
                GeometryReader { proxy in
                    ZStack(alignment: .top) {
                        Color.black
                            .ignoresSafeArea()

                        SkydownInlineVideoSurface(player: player)
                            .ignoresSafeArea()
                            .onAppear {
                                guard !didRequestInitialPlayback, sourceIsCurrent?() ?? true else { return }
                                didRequestInitialPlayback = true
                                playbackTicket = playbackOwner.play(source: source)
                            }

                        LinearGradient(
                            colors: [
                                Color.black.opacity(0.82),
                                Color.black.opacity(0.52),
                                .clear
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .frame(height: 220)
                        .ignoresSafeArea(edges: .top)

                        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
                            Text(title)
                                .font(.inter(.headline).weight(.bold))
                                .foregroundColor(.white)
                                .lineLimit(2)

                            Text(AppLocalized.text("videohub.original.inline_hint", fallback: "In-app playback. Close returns you right away."))
                                .font(.inter(.subheadline))
                                .foregroundColor(.white.opacity(0.76))

                            HStack(spacing: SkydownLayout.stackSpacingPill) {
                                SkydownViewerToolbarButton(
                                    title: AppLocalized.text("videohub.viewer.external", fallback: "Extern öffnen"),
                                    systemImage: "arrow.up.forward.square",
                                    isPrimary: false
                                ) {
                                    if let resolvedURL {
                                        openURL(resolvedURL)
                                    }
                                }

                                SkydownViewerToolbarButton(
                                    title: AppLocalized.text("common.close", fallback: "Close"),
                                    systemImage: "xmark",
                                    isPrimary: true
                                ) {
                                    dismiss()
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, max(proxy.safeAreaInsets.top, 12))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .zIndex(2)

                        VStack {
                            Spacer()

                            VStack(spacing: SkydownLayout.stackSpacingPill) {
                                HStack(spacing: SkydownLayout.stackSpacingPill) {
                                    SkydownViewerToolbarButton(
                                        title: isPlaying
                                            ? AppLocalized.text("videohub.viewer.pause", fallback: "Pause")
                                            : AppLocalized.text("videohub.viewer.play", fallback: "Play"),
                                        systemImage: isPlaying ? "pause.fill" : "play.fill",
                                        isPrimary: false
                                    ) {
                                        if isPlaying {
                                            playbackOwner.pauseForNavigation()
                                        } else {
                                            guard sourceIsCurrent?() ?? true else { return }
                                            playbackTicket = playbackOwner.play(source: source)
                                        }
                                    }

                                    SkydownViewerToolbarButton(
                                        title: AppLocalized.text("videohub.viewer.external", fallback: "Extern öffnen"),
                                        systemImage: "arrow.up.forward.square",
                                        isPrimary: false
                                    ) {
                                        if let resolvedURL {
                                            openURL(resolvedURL)
                                        }
                                    }
                                }

                                SkydownViewerToolbarButton(
                                    title: AppLocalized.text("videohub.viewer.back_to_app", fallback: "Back to app"),
                                    systemImage: "xmark",
                                    isPrimary: true
                                ) {
                                    dismiss()
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.bottom, max(proxy.safeAreaInsets.bottom, SkydownLayout.cardPadding))
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .zIndex(3)
                    }
                    .overlay(alignment: .topTrailing) {
                        SkydownVideoFullscreenCloseButton {
                            dismiss()
                        }
                        .padding(.top, max(proxy.safeAreaInsets.top + 12, 22))
                        .padding(.trailing, 18)
                        .zIndex(1_100)
                    }
                }
            } else if let resolvedURL, sourceIsCurrent?() ?? true {
                SkydownManagedBrowserView(
                    url: resolvedURL,
                    title: title
                )
            } else {
                NavigationStack {
                    ContentUnavailableView {
                        Label(
                            AppLocalized.text("videohub.original.unavailable_title", fallback: "Original unavailable"),
                            systemImage: "play.rectangle"
                        )
                    } description: {
                        Text(AppLocalized.text("videohub.original.unavailable_message", fallback: "The original could not be loaded. Please try again in a moment."))
                    }
                    .navigationTitle(title.isEmpty ? AppLocalized.text("videohub.original_title", fallback: "Original") : title)
                    .navigationBarTitleDisplayMode(.inline)
                    .skydownNavigationChrome(colorScheme: colorScheme)
                    .toolbar {
                        ToolbarItem(placement: .topBarLeading) {
                            SkydownToolbarActionButton(
                                title: AppLocalized.text("common.close", fallback: "Close"),
                                systemImage: "xmark",
                                accent: AppColors.accent(for: colorScheme),
                                colorScheme: colorScheme,
                                role: .muted,
                                font: .inter(.subheadline).weight(.semibold),
                                cornerRadius: SkydownLayout.denseRadius,
                                verticalPadding: 8,
                                expandToFullWidth: false,
                                action: { dismiss() }
                            )
                        }
                    }
                }
            }
        }
        .onDisappear {
            playbackOwner.pauseIfCurrent(playbackTicket)
        }
    }
}

struct SkydownVideoFullscreenCloseButton: View {
    let action: () -> Void

    var body: some View {
        SkydownPremiumIconAction(
            systemImage: "xmark",
            tint: .white,
            colorScheme: .dark,
            size: 52,
            iconSize: 18,
            accessibilityLabel: AppLocalized.text("videohub.a11y.close_video", fallback: "Close video"),
            action: action
        )
        .accessibilityIdentifier("video.fullscreen.close")
    }
}

struct SkydownVideoFullscreenControlBar: View {
    let isPlaying: Bool
    let showsClipNavigation: Bool
    let canGoToPreviousClip: Bool
    let canGoToNextClip: Bool
    let onPreviousClip: () -> Void
    let onRewind: () -> Void
    let onPlayPause: () -> Void
    let onForward: () -> Void
    let onNextClip: () -> Void
    let onClose: () -> Void

    var body: some View {
        HStack(spacing: SkydownLayout.stackSpacingDense) {
            if showsClipNavigation {
                SkydownVideoFullscreenIconButton(
                    systemImage: "backward.end.fill",
                    accessibilityLabel: AppLocalized.text("videohub.a11y.previous_clip", fallback: "Previous clip"),
                    isEnabled: canGoToPreviousClip,
                    action: onPreviousClip
                )
            }

            SkydownVideoFullscreenIconButton(
                systemImage: "gobackward.10",
                accessibilityLabel: AppLocalized.text("videohub.a11y.rewind_10", fallback: "Rewind 10 seconds"),
                action: onRewind
            )

            SkydownVideoFullscreenIconButton(
                systemImage: isPlaying ? "pause.fill" : "play.fill",
                accessibilityLabel: isPlaying
                    ? AppLocalized.text("videohub.a11y.pause_video", fallback: "Pause video")
                    : AppLocalized.text("videohub.a11y.play_video", fallback: "Video abspielen"),
                isProminent: true,
                action: onPlayPause
            )

            SkydownVideoFullscreenIconButton(
                systemImage: "goforward.10",
                accessibilityLabel: AppLocalized.text("videohub.a11y.forward_10", fallback: "Forward 10 seconds"),
                action: onForward
            )

            if showsClipNavigation {
                SkydownVideoFullscreenIconButton(
                    systemImage: "forward.end.fill",
                    accessibilityLabel: AppLocalized.text("videohub.a11y.next_clip", fallback: "Next clip"),
                    isEnabled: canGoToNextClip,
                    action: onNextClip
                )
            }

            Rectangle()
                .fill(Color.white.opacity(0.18))
                .frame(width: 1, height: 24)
                .padding(.horizontal, 2)

            SkydownVideoFullscreenIconButton(
                systemImage: "xmark",
                accessibilityLabel: AppLocalized.text("videohub.a11y.close_video", fallback: "Close video"),
                isProminent: true,
                action: onClose
            )
        }
        .padding(6)
        // Liquid Glass über bewegtem Bild (iOS 26+); darunter die bisherige dunkle Kapsel mit Kontur.
        .skydownGlass(in: Capsule(), tint: Color.black.opacity(0.32)) {
            ZStack {
                Capsule().fill(.ultraThinMaterial)
                Capsule().fill(Color.black.opacity(0.58))
                Capsule().stroke(Color.white.opacity(0.22), lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.36), radius: 16, x: 0, y: 7)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("video.fullscreen.controls")
    }
}

private struct SkydownVideoFullscreenIconButton: View {
    let systemImage: String
    let accessibilityLabel: String
    var isProminent = false
    var isEnabled = true
    let action: () -> Void

    var body: some View {
        SkydownPremiumIconAction(
            systemImage: systemImage,
            tint: .white,
            colorScheme: .dark,
            isSelected: isProminent,
            isEnabled: isEnabled,
            size: isProminent ? 40 : 36,
            iconSize: isProminent ? 15 : 14,
            accessibilityLabel: accessibilityLabel,
            action: action
        )
    }
}

private struct SkydownViewerToolbarButton: View {
    @Environment(\.colorScheme) private var colorScheme
    let title: String
    let systemImage: String
    let isPrimary: Bool
    var isEnabled = true
    let action: () -> Void

    var body: some View {
        SkydownBrandActionButton(
            title: title,
            systemImage: systemImage,
            accent: isPrimary ? AppColors.accentHighlight(for: colorScheme) : .white,
            colorScheme: .dark,
            role: isPrimary ? .primary : .muted,
            isEnabled: isEnabled,
            font: .inter(.footnote).weight(.semibold),
            cornerRadius: SkydownLayout.denseRadius,
            verticalPadding: 12,
            expandToFullWidth: true,
            action: action
        )
    }
}

struct SkydownManagedBrowserView: View {
    let url: URL
    let title: String

    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @StateObject private var browserState = SkydownManagedBrowserState()

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .top) {
                SkydownManagedBrowserWebView(
                    url: url,
                    browserState: browserState
                )
                .ignoresSafeArea()

                LinearGradient(
                    colors: [
                        Color.black.opacity(0.86),
                        Color.black.opacity(0.54),
                        .clear
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 240)
                .ignoresSafeArea(edges: .top)

                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
                    Text(title.isEmpty ? AppLocalized.text("videohub.original_title", fallback: "Original") : title)
                        .font(.inter(.headline).weight(.bold))
                        .foregroundColor(.white)
                        .lineLimit(2)

                    Text(AppLocalized.text("videohub.viewer.web_hint", fallback: "Web view with visible actions for back, forward, external, and close."))
                        .font(.inter(.subheadline))
                        .foregroundColor(.white.opacity(0.76))

                    HStack(spacing: SkydownLayout.stackSpacingPill) {
                        SkydownViewerToolbarButton(
                            title: AppLocalized.text("videohub.viewer.back", fallback: "Back"),
                            systemImage: "chevron.left",
                            isPrimary: false,
                            isEnabled: browserState.canGoBack
                        ) {
                            browserState.goBack()
                        }

                        SkydownViewerToolbarButton(
                            title: AppLocalized.text("videohub.viewer.forward", fallback: "Forward"),
                            systemImage: "chevron.right",
                            isPrimary: false,
                            isEnabled: browserState.canGoForward
                        ) {
                            browserState.goForward()
                        }
                    }

                    HStack(spacing: SkydownLayout.stackSpacingPill) {
                        SkydownViewerToolbarButton(
                            title: AppLocalized.text("videohub.viewer.external", fallback: "Extern öffnen"),
                            systemImage: "arrow.up.forward.square",
                            isPrimary: false
                        ) {
                            openURL(browserState.currentURL ?? url)
                        }

                        SkydownViewerToolbarButton(
                            title: AppLocalized.text("common.close", fallback: "Close"),
                            systemImage: "xmark",
                            isPrimary: true
                        ) {
                            dismiss()
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, max(proxy.safeAreaInsets.top, 12))
                .padding(.bottom, SkydownLayout.cardPadding)
                .background(Color.black.opacity(0.42), in: RoundedRectangle(cornerRadius: SkydownLayout.spotlightRadius, style: .continuous))
                .padding(.horizontal, SkydownLayout.cardPadding)

                VStack {
                    Spacer()

                    HStack(spacing: SkydownLayout.stackSpacingPill) {
                        SkydownViewerToolbarButton(
                            title: AppLocalized.text("videohub.viewer.external", fallback: "Extern öffnen"),
                            systemImage: "arrow.up.forward.square",
                            isPrimary: false
                        ) {
                            openURL(browserState.currentURL ?? url)
                        }

                        SkydownViewerToolbarButton(
                            title: AppLocalized.text("videohub.viewer.back_to_app", fallback: "Back to app"),
                            systemImage: "xmark",
                            isPrimary: true
                        ) {
                            dismiss()
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, max(proxy.safeAreaInsets.bottom, SkydownLayout.cardPadding))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
                .overlay(alignment: .topTrailing) {
                    SkydownVideoFullscreenCloseButton {
                        dismiss()
                    }
                    .padding(.top, max(proxy.safeAreaInsets.top + 12, 22))
                    .padding(.trailing, 18)
                    .zIndex(1_100)
                }
        }
        .onDisappear {
            browserState.stopLoading()
        }
    }
}

private struct SkydownInlineVideoSurface: UIViewRepresentable {
    let player: AVPlayer

    func makeUIView(context: Context) -> SkydownInlinePlayerView {
        let view = SkydownInlinePlayerView()
        view.playerLayer?.player = player
        return view
    }

    func updateUIView(_ uiView: SkydownInlinePlayerView, context: Context) {
        uiView.playerLayer?.player = player
    }
}

private final class SkydownInlinePlayerView: UIView {
    override class var layerClass: AnyClass {
        AVPlayerLayer.self
    }

    var playerLayer: AVPlayerLayer? {
        layer as? AVPlayerLayer
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .black
        playerLayer?.videoGravity = .resizeAspect
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        backgroundColor = .black
        playerLayer?.videoGravity = .resizeAspect
    }
}

private final class SkydownManagedBrowserState: NSObject, ObservableObject {
    @Published var canGoBack = false
    @Published var canGoForward = false
    @Published var currentURL: URL?

    private weak var webView: WKWebView?
    private var loadedInitialURL: URL?

    func attach(_ webView: WKWebView, initialURL: URL) {
        self.webView = webView
        guard skydownAllowsEmbeddedWebNavigation(initialURL) else {
            refresh(from: webView)
            return
        }
        if loadedInitialURL != initialURL {
            loadedInitialURL = initialURL
            webView.load(URLRequest(url: initialURL))
        }
        refresh(from: webView)
    }

    func goBack() {
        webView?.goBack()
        refresh(from: webView)
    }

    func goForward() {
        webView?.goForward()
        refresh(from: webView)
    }

    func stopLoading() {
        webView?.stopLoading()
    }

    func refresh(from webView: WKWebView?) {
        canGoBack = webView?.canGoBack ?? false
        canGoForward = webView?.canGoForward ?? false
        currentURL = webView?.url ?? loadedInitialURL
    }
}

private struct SkydownManagedBrowserWebView: UIViewRepresentable {
    let url: URL
    @ObservedObject var browserState: SkydownManagedBrowserState

    func makeCoordinator() -> Coordinator {
        Coordinator(browserState: browserState)
    }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true
        configuration.preferences.javaScriptCanOpenWindowsAutomatically = false

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = true
        webView.isOpaque = false
        webView.backgroundColor = .black
        webView.scrollView.backgroundColor = .black
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        browserState.attach(webView, initialURL: url)
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        browserState.attach(webView, initialURL: url)
    }

    final class Coordinator: NSObject, WKNavigationDelegate {
        let browserState: SkydownManagedBrowserState

        init(browserState: SkydownManagedBrowserState) {
            self.browserState = browserState
        }

        func webView(
            _ webView: WKWebView,
            decidePolicyFor navigationAction: WKNavigationAction,
            decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
        ) {
            decisionHandler(skydownAllowsEmbeddedWebNavigation(navigationAction.request.url) ? .allow : .cancel)
        }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            browserState.refresh(from: webView)
        }

        func webView(_ webView: WKWebView, didCommit navigation: WKNavigation!) {
            browserState.refresh(from: webView)
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            browserState.refresh(from: webView)
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            browserState.refresh(from: webView)
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            browserState.refresh(from: webView)
        }

        func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
            browserState.refresh(from: webView)
        }
    }
}

private func skydownIsLikelyDirectVideoURL(_ rawValue: String) -> Bool {
    let normalized = rawValue
        .lowercased()
        .split(separator: "?")
        .first?
        .split(separator: "#")
        .first
        .map(String.init) ?? rawValue.lowercased()
    return normalized.hasSuffix(".mp4")
        || normalized.hasSuffix(".mov")
        || normalized.hasSuffix(".m4v")
        || normalized.hasSuffix(".webm")
        || normalized.hasSuffix(".m3u8")
}

private func skydownAllowsEmbeddedWebNavigation(_ url: URL?) -> Bool {
    guard let scheme = url?.scheme?.lowercased() else { return false }
    return scheme == "https" || scheme == "http" || scheme == "about"
}
