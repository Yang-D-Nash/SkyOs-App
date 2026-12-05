import SwiftUI
import UIKit

extension Notification.Name {
    static let skydownOpenHomeProductivitySheet = Notification.Name("skydown.openHomeProductivitySheet")
}

/// Dedicated Home entry surface for clearer ownership and faster iteration.
struct HomeView: View {
    var onOpenChats: (() -> Void)?
    let briefingService: any FounderBriefingServing
    var onOpenMedia: ((Bool) -> Void)?
    let onOpenCart: () -> Void
    let onOpenShop: (() -> Void)?
    let onOpenProfile: () -> Void
    let onOpenSettings: () -> Void
    let onGuestSignIn: (() -> Void)?
    let onOpenWorkflow: (() -> Void)?
    let onOpenWorkflowWithPrompt: ((String) -> Void)?
    let onOpenArtistPage: ((String) -> Void)?
    let onOpenMusicForArtist: ((String) -> Void)?
    let coWriter: HomeCoWriterAccess?

    init(
        onOpenChats: (() -> Void)? = nil,
        onOpenCart: @escaping () -> Void = {},
        onOpenShop: (() -> Void)? = nil,
        onOpenProfile: @escaping () -> Void = {},
        onOpenSettings: @escaping () -> Void = {},
        onGuestSignIn: (() -> Void)? = nil,
        onOpenWorkflow: (() -> Void)? = nil,
        onOpenWorkflowWithPrompt: ((String) -> Void)? = nil,
        onOpenArtistPage: ((String) -> Void)? = nil,
        onOpenMusicForArtist: ((String) -> Void)? = nil,
        onOpenMedia: ((Bool) -> Void)? = nil,
        coWriter: HomeCoWriterAccess? = nil,
        briefingService: any FounderBriefingServing = FirebaseFounderBriefingService()
    ) {
        self.onOpenCart = onOpenCart
        self.onOpenChats = onOpenChats
        self.onOpenShop = onOpenShop
        self.onOpenProfile = onOpenProfile
        self.onOpenSettings = onOpenSettings
        self.onGuestSignIn = onGuestSignIn
        self.onOpenWorkflow = onOpenWorkflow
        self.onOpenWorkflowWithPrompt = onOpenWorkflowWithPrompt
        self.onOpenArtistPage = onOpenArtistPage
        self.onOpenMusicForArtist = onOpenMusicForArtist
        self.onOpenMedia = onOpenMedia
        self.coWriter = coWriter
        self.briefingService = briefingService
    }

    var body: some View {
        HomeViewContent(
            onOpenChats: onOpenChats,
            onOpenCart: onOpenCart,
            onOpenShop: onOpenShop,
            onOpenProfile: onOpenProfile,
            onOpenSettings: onOpenSettings,
            onGuestSignIn: onGuestSignIn,
            onOpenWorkflow: onOpenWorkflow,
            onOpenWorkflowWithPrompt: onOpenWorkflowWithPrompt,
            onOpenArtistPage: onOpenArtistPage,
            onOpenMusicForArtist: onOpenMusicForArtist,
            onOpenMedia: onOpenMedia,
            coWriter: coWriter,
            briefingService: briefingService
        )
    }
}

struct HomeViewContent: View {
    var onOpenChats: (() -> Void)?
    @StateObject private var briefingStore: HomeFounderBriefingStore
    var onOpenMedia: ((Bool) -> Void)?
    @StateObject private var viewModel = HomeViewModel()
    @EnvironmentObject private var audioPlayerManager: MusicPreviewSession
    @StateObject private var videoPlaybackManager = HomeInlineVideoPlaybackManager()
    @State private var sheetPresentation = SkydownQueuedPresentation<HomePresentedSheet>()
    @State private var fullscreenVideoTarget: HomeFullscreenVideoTarget?
    @State private var originalVideoViewerTarget: HomeOriginalVideoViewerTarget?
    @Namespace private var heroNamespace
    @State private var heroSourceID: String?
    @State private var hasLoadedInitialHomeContent = false
    @State private var homeComposition = HomeCompositionState()
    @State private var isQuickActionCoolingDown = false
    @EnvironmentObject private var authManager: AuthManager
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let onOpenCart: () -> Void
    let onOpenShop: (() -> Void)?
    let onOpenProfile: () -> Void
    let onOpenSettings: () -> Void
    let onGuestSignIn: (() -> Void)?
    let onOpenWorkflow: (() -> Void)?
    let onOpenWorkflowWithPrompt: ((String) -> Void)?
    let onOpenArtistPage: ((String) -> Void)?
    let onOpenMusicForArtist: ((String) -> Void)?
    let coWriter: HomeCoWriterAccess?

    init(
        onOpenChats: (() -> Void)? = nil,
        onOpenCart: @escaping () -> Void = {},
        onOpenShop: (() -> Void)? = nil,
        onOpenProfile: @escaping () -> Void = {},
        onOpenSettings: @escaping () -> Void = {},
        onGuestSignIn: (() -> Void)? = nil,
        onOpenWorkflow: (() -> Void)? = nil,
        onOpenWorkflowWithPrompt: ((String) -> Void)? = nil,
        onOpenArtistPage: ((String) -> Void)? = nil,
        onOpenMusicForArtist: ((String) -> Void)? = nil,
        onOpenMedia: ((Bool) -> Void)? = nil,
        coWriter: HomeCoWriterAccess? = nil,
        briefingService: any FounderBriefingServing = FirebaseFounderBriefingService()
    ) {
        self.onOpenCart = onOpenCart
        self.onOpenChats = onOpenChats
        self.onOpenShop = onOpenShop
        self.onOpenProfile = onOpenProfile
        self.onOpenSettings = onOpenSettings
        self.onGuestSignIn = onGuestSignIn
        self.onOpenWorkflow = onOpenWorkflow
        self.onOpenWorkflowWithPrompt = onOpenWorkflowWithPrompt
        self.onOpenArtistPage = onOpenArtistPage
        self.onOpenMusicForArtist = onOpenMusicForArtist
        self.onOpenMedia = onOpenMedia
        self.coWriter = coWriter
        _briefingStore = StateObject(wrappedValue: HomeFounderBriefingStore(service: briefingService))
    }

    private var workspaceRequiresAttention: Bool {
        viewModel.syncPaused || !(viewModel.recoverableError?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
            || briefingStore.modeInFlight != nil || (briefingStore.feedbackStyle == .error && !(briefingStore.feedbackMessage?.isEmpty ?? true))
    }

    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                let layout = SkydownResponsiveLayout(availableWidth: geometry.size.width)
                let contentWidth = min(
                    layout.contentMaxWidth,
                    max(geometry.size.width - (layout.horizontalPadding * 2), 0)
                )

                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: SkydownLayout.sectionSpacing) {
                            let scrollAnimation = SkydownMotion.preferredSmoothScroll(accessibilityReduceMotion: reduceMotion)
                            let openReleaseSection = {
                                homeComposition.showsVideo = false
                                if let onOpenMedia {
                                    videoPlaybackManager.stop()
                                    onOpenMedia(false)
                                    return
                                }
                                withAnimation(scrollAnimation) {
                                    proxy.scrollTo("home.media", anchor: .top)
                                }
                            }
                            let openVideoSection = {
                                homeComposition.showsVideo = true
                                if let onOpenMedia {
                                    audioPlayerManager.pause()
                                    videoPlaybackManager.stop()
                                    onOpenMedia(true)
                                    return
                                }
                                withAnimation(scrollAnimation) {
                                    proxy.scrollTo("home.media", anchor: .top)
                                }
                            }
                            VStack(alignment: .leading, spacing: SkydownLayout.sectionSpacing) {
                                HomeHeroIntroCard(
                                    viewModel: viewModel,
                                    colorScheme: colorScheme,
                                    onOpenTrack: {
                                        if let track = viewModel.featuredTrack {
                                            audioPlayerManager.focusForNavigation(track, artist: track.artistName ?? "")
                                        }
                                        openReleaseSection()
                                    },
                                    onOpenArtistPage: onOpenArtistPage.map { open in
                                        { artist in
                                            videoPlaybackManager.stop()
                                            open(artist)
                                        }
                                    },
                                    onOpenMusicForArtist: onOpenMusicForArtist.map { open in
                                        { artist in
                                            if let track = viewModel.featuredTrack,
                                               musicArtistKey(canonicalZweizweiArtistName(track.artistName ?? "")) == musicArtistKey(canonicalZweizweiArtistName(artist)) {
                                                audioPlayerManager.focusForNavigation(track, artist: artist)
                                            }
                                            videoPlaybackManager.stop()
                                            open(artist)
                                        }
                                    },
                                    hidesThirdPartyMediaSurfaces: AppleReviewCompliance.hidesThirdPartyMediaSurfaces
                                )
                                .padding(.horizontal, -layout.horizontalPadding)

                                HomeDestinationAccess(
                                    colorScheme: colorScheme,
                                    hidesThirdPartyMediaSurfaces: AppleReviewCompliance.hidesThirdPartyMediaSurfaces,
                                    onOpenVideo: openVideoSection,
                                    onOpenShop: onOpenShop ?? onOpenCart,
                                    onOpenStudio: onOpenArtistPage.map { open in { open("NICMA STUDIO") } }
                                )

                                // Eigene Hero-Karte: führt direkt in den Co-Writer (oder zur Anmeldung/Freischaltung).
                                if let coWriter, coWriter.entry != .hidden {
                                    HomeCoWriterCard(entry: coWriter.entry, colorScheme: colorScheme, action: coWriter.open)
                                }

                                if !AppleReviewCompliance.hidesThirdPartyMediaSurfaces {
                                    HomeDeferredSection(stage: 0) { HomeMediaClusterSection(
                                        colorScheme: colorScheme,
                                        showsVideo: $homeComposition.showsVideo,
                                        viewModel: viewModel,
                                        playbackManager: audioPlayerManager,
                                        videoPlaybackManager: videoPlaybackManager,
                                        onOpenVideoHub: openVideoHubFromMediaCluster(video:),
                                        onOpenOriginal: openOriginalFromMediaCluster(video:)
                                    )
                                    .skydownHeroScope(heroNamespace)
                                    .id("home.media")
                                    .homeReveal(3) }
                                }

                                // Phase 8: Chats, Bereich und Welt als eine Zeilengruppe – eine Linie zwischen den Zeilen, kein Doppelstrich.
                                HomeDeferredSection(stage: 1) { VStack(alignment: .leading, spacing: 0) {
                                if let onOpenChats {
                                    HomeChatEntry(colorScheme: colorScheme, action: onOpenChats)
                                }

                                HomeWorkspaceDisclosure(
                                    colorScheme: colorScheme,
                                    isExpanded: $homeComposition.workspaceExpanded,
                                    requiresAttention: workspaceRequiresAttention
                                ) {
                                HomeProductivityOverviewSection(
                                    colorScheme: colorScheme,
                                    remindersToday: viewModel.dueTodayReminders,
                                    remindersUpcoming: viewModel.upcomingReminders,
                                    openTasks: viewModel.openTasks,
                                    recentNotes: viewModel.recentNotes,
                                    syncPaused: viewModel.syncPaused,
                                    recoverableError: viewModel.recoverableError,
                                    onRequestFounderBriefing: onOpenWorkflowWithPrompt == nil ? nil : { mode in
                                        Task {
                                            await runFounderBriefing(mode: mode)
                                        }
                                    },
                                    founderBriefingModeInFlight: briefingStore.modeInFlight,
                                    founderBriefingFeedbackMessage: briefingStore.feedbackMessage,
                                    founderBriefingFeedbackStyle: briefingStore.feedbackStyle,
                                    onOpenToday: {
                                        runProductivityAction(presenting: .reminderManager)
                                    },
                                    onOpenUpcoming: {
                                        runProductivityAction(presenting: .reminderManager)
                                    },
                                    onOpenTasks: {
                                        runProductivityAction(presenting: .taskManager)
                                    },
                                    onOpenNotes: {
                                        runProductivityAction(presenting: .noteManager)
                                    },
                                    onCreateReminder: {
                                        runProductivityAction(presenting: .reminderComposer)
                                    },
                                    onCreateTask: {
                                        runProductivityAction(presenting: .taskComposer)
                                    },
                                    onCreateNote: {
                                        runProductivityAction(presenting: .noteComposer)
                                    },
                                    onRetryRecovery: {
                                        SkydownHaptics.selection()
                                        viewModel.refresh()
                                    }
                                )
                                .homeReveal(4)
                                }

                                if !AppleReviewCompliance.hidesThirdPartyMediaSurfaces {
                                    HomeWorldDisclosure(colorScheme: colorScheme,
                                        isExpanded: $homeComposition.worldExpanded,
                                        artistLinksExpanded: $homeComposition.artistLinksExpanded,
                                        onOpenMerch: onOpenShop ?? onOpenCart,
                                        onOpenStudio: onOpenArtistPage.map { open in { open("NICMA STUDIO") } },
                                        onOpenArtist: { artist in
                                            videoPlaybackManager.stop()
                                            if let onOpenArtistPage { onOpenArtistPage(artist) }
                                            else { openReleaseSection() }
                                        })
                                }
                                } }
                            }
                            // Keine eigene Hintergrundfläche: ein durchgehender Raum, keine Kante zwischen Hero und Inhalt.

                        }
                        .frame(maxWidth: contentWidth, alignment: .leading)
                        .padding(.horizontal, layout.horizontalPadding)
                        .padding(.top, 0)
                        // Letzte Zeile endet frei über der Zeitleiste statt halb darunter (Owner 03.12.).
                        .padding(.bottom, SkydownLayout.screenBottomPadding + SkydownLayout.reelClearance)
                        .frame(maxWidth: .infinity)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize, axes: .vertical)
            .refreshable {
                viewModel.refresh()
            }
            .background {
                AppColors.screenGradient(
                    for: colorScheme,
                    secondaryAccent: AppColors.accentMystic(for: colorScheme)
                )
                .overlay {
                    SkydownAtmosphereBackdrop(
                        colorScheme: colorScheme,
                        world: .home,
                        state: briefingStore.modeInFlight != nil ? .loading :
                            (briefingStore.feedbackStyle == .error ? .failure : .idle)
                    )
                }
                // Ruhiges SKYDOWN-Wasserzeichen über der Atmosphäre, unter dem Inhalt.
                .overlay { SkydownBrandWatermark(colorScheme: colorScheme) }
                .ignoresSafeArea()
            }
            .navigationTitle("Skydown")
            .navigationBarTitleDisplayMode(.inline)
            .skydownNavigationChrome(colorScheme: colorScheme)
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    if let onOpenChats {
                        Button(AppLocalized.text("ai.sessions.list_title", fallback: "Chats"), systemImage: "message") {
                            onOpenChats()
                        }
                        .labelStyle(.iconOnly)
                        .frame(minWidth: 44, minHeight: 44)
                        .accessibilityHint(AppLocalized.text("home.home.opens_your_personal_conversations", fallback: "Öffnet deine persönlichen Gespräche und Kontaktanfragen"))
                    }
                    if let onOpenWorkflow {
                        // Gleiches ruhiges Icon wie die Nachbarn; vorher eine leere weiße Kachel.
                        Button(AppLocalized.text("home.toolbar.workflow", fallback: "Open automations"),
                               systemImage: "arrow.triangle.branch", action: onOpenWorkflow)
                            .labelStyle(.iconOnly)
                            .frame(minWidth: 44, minHeight: 44)
                    }
                    AppSessionToolbarActions(
                        onOpenCart: onOpenCart,
                        onOpenProfile: onOpenProfile,
                        onOpenSettings: onOpenSettings,
                        onGuestSignIn: onGuestSignIn
                    )
                }
            }
            .task {
                guard !hasLoadedInitialHomeContent else { return }
                hasLoadedInitialHomeContent = true
                viewModel.refresh()
            }
            .onDisappear {
                videoPlaybackManager.stop()
            }
        }
        .onChange(of: authManager.userSession?.id) { _, _ in
            briefingStore.invalidate()
        }
        .onChange(of: authManager.currentSessionIdentity) { _, _ in
            homeComposition = HomeCompositionState()
            if let sheet = activePresentedSheetBinding.wrappedValue,
               [.reminderComposer, .taskComposer, .noteComposer].contains(sheet) {
                activePresentedSheetBinding.wrappedValue = nil
            }
        }
        .onChange(of: briefingStore.feedbackMessage) { _, message in
            if !(message?.isEmpty ?? true) { homeComposition.workspaceExpanded = true }
        }
        .onChange(of: authManager.userSession?.isPlatformOwner) { _, isOwner in
            if isOwner != true { briefingStore.invalidate() }
        }
        .sheet(item: activePresentedSheetBinding) { sheet in
            NavigationStack {
                switch sheet {
                case .nicmaProducer: NicmaProducerView { activePresentedSheetBinding.wrappedValue = nil }
                case .reminderComposer:
                    let expectedSession = authManager.currentSessionIdentity
                    let expectedUID = authManager.userSession?.id
                    HomeReminderComposerSheet(
                        colorScheme: colorScheme,
                        onCreate: { request in
                            guard let expectedUID, expectedSession == authManager.currentSessionIdentity else { throw CancellationError() }
                            try await viewModel.createReminder(title: request.title, dueAt: request.dueAt,
                                requestID: request.id, expectedUID: expectedUID,
                                isCurrentSession: { expectedSession == authManager.currentSessionIdentity && expectedUID == authManager.userSession?.id },
                                requestTimezone: request.timezone)
                        }
                    )
                    .id(expectedSession)
                case .taskComposer:
                    let expectedSession = authManager.currentSessionIdentity
                    let expectedUID = authManager.userSession?.id
                    HomeTaskComposerSheet(
                        colorScheme: colorScheme,
                        onCreate: { title, details, dueAt in
                            guard let expectedUID, expectedSession == authManager.currentSessionIdentity else { throw CancellationError() }
                            try await viewModel.createTask(title: title, details: details, dueAt: dueAt,
                                expectedUID: expectedUID, isCurrentSession: { expectedSession == authManager.currentSessionIdentity && expectedUID == authManager.userSession?.id })
                        }
                    )
                    .id(expectedSession)
                case .noteComposer:
                    let expectedSession = authManager.currentSessionIdentity
                    let expectedUID = authManager.userSession?.id
                    HomeNoteComposerSheet(
                        colorScheme: colorScheme,
                        onCreate: { title, content in
                            guard let expectedUID, expectedSession == authManager.currentSessionIdentity else { throw CancellationError() }
                            try await viewModel.createNote(title: title, content: content,
                                expectedUID: expectedUID, isCurrentSession: { expectedSession == authManager.currentSessionIdentity && expectedUID == authManager.userSession?.id })
                        }
                    )
                    .id(expectedSession)
                case .reminderManager:
                    HomeReminderManagerSheet(
                        colorScheme: colorScheme,
                        reminders: Array((viewModel.dueTodayReminders + viewModel.upcomingReminders).prefix(12)),
                        onUpdateTitle: { id, title in
                            try await viewModel.updateReminderTitle(reminderID: id, title: title)
                        },
                        onDelete: { id in
                            try await viewModel.deleteReminder(reminderID: id)
                        }
                    )
                case .taskManager:
                    HomeTaskManagerSheet(
                        colorScheme: colorScheme,
                        tasks: Array(viewModel.openTasks.prefix(12)),
                        onUpdateTitle: { id, title in
                            try await viewModel.updateTaskTitle(taskID: id, title: title)
                        },
                        onDelete: { id in
                            try await viewModel.deleteTask(taskID: id)
                        }
                    )
                case .noteManager:
                    HomeNoteManagerSheet(
                        colorScheme: colorScheme,
                        notes: Array(viewModel.recentNotes.prefix(12)),
                        onUpdateTitle: { id, title in
                            try await viewModel.updateNoteTitle(noteID: id, title: title)
                        },
                        onDelete: { id in
                            try await viewModel.deleteNote(noteID: id)
                        }
                    )
                }
            }
            .skydownSheet(.browse)
        }
        .fullScreenCover(item: $originalVideoViewerTarget, onDismiss: endHeroMoment) { target in
            SkydownOriginalVideoDestinationView(urlString: target.urlString, title: target.title)
                .skydownHeroDestination(heroSourceID, in: heroNamespace)
        }
        .fullScreenCover(item: $fullscreenVideoTarget, onDismiss: endHeroMoment) { target in
            HomeFullscreenVideoViewer(video: target.video)
                .skydownHeroDestination(heroSourceID, in: heroNamespace)
        }
        .onReceive(NotificationCenter.default.publisher(for: .skydownOpenHomeProductivitySheet)) { notification in
            guard let rawSheet = notification.userInfo?["sheet"] as? String else { return }
            switch rawSheet {
            case AgentHomeProductivityTarget.reminderManager.rawValue:
                presentSheet(.reminderManager)
            case AgentHomeProductivityTarget.taskManager.rawValue:
                presentSheet(.taskManager)
            case AgentHomeProductivityTarget.noteManager.rawValue:
                presentSheet(.noteManager)
            default:
                break
            }
        }
        .sheet(item: $briefingStore.presentation) { presentation in
            FounderBriefingResultSheet(
                colorScheme: colorScheme,
                presentation: presentation,
                onCopy: {
                    UIPasteboard.general.string = presentation.shareText
                }
            )
        }
        .alert(
            AppLocalized.text("common.status.idle", fallback: "Status"),
            isPresented: Binding(
                get: { briefingStore.errorMessage != nil },
                set: { shouldShow in
                    if !shouldShow { briefingStore.errorMessage = nil }
                }
            ),
            actions: {
                Button(AppLocalized.text("common.close", fallback: "Close"), role: .cancel) {
                    briefingStore.errorMessage = nil
                }
            },
            message: {
                Text(briefingStore.errorMessage ?? "")
            }
        )
        .overlay {
            if briefingStore.modeInFlight != nil {
                ZStack {
                    Color.black.opacity(0.12).ignoresSafeArea()
                    SkydownPremiumInlineSurface(
                        colorScheme: colorScheme,
                        accent: AppColors.accentMystic(for: colorScheme),
                        cornerRadius: SkydownLayout.compactRadius
                    ) {
                        HStack(spacing: SkydownLayout.stackSpacingPill) {
                            SkydownPremiumCircularProgress(
                                tint: AppColors.accentMystic(for: colorScheme),
                                colorScheme: colorScheme,
                                scale: 0.76
                            )
                            Text(AppLocalized.text("home.owner.founder.progress", fallback: "Composing your intelligence briefing…"))
                                .font(.inter(.footnote).weight(.semibold))
                                .foregroundColor(AppColors.text(for: colorScheme))
                        }
                    }
                    .padding(.horizontal, SkydownLayout.cardPadding)
                }
            }
        }
    }

    private var activePresentedSheetBinding: Binding<HomePresentedSheet?> {
        Binding(
            get: { sheetPresentation.activeItem },
            set: { sheetPresentation.updatePresentedItem($0) }
        )
    }

    private func presentSheet(_ sheet: HomePresentedSheet) {
        sheetPresentation.request(sheet)
    }

    private func openOriginalVideo(_ video: FeaturedHomeVideo) {
        let urlString = {
            let primary = video.openURLString.trimmingCharacters(in: .whitespacesAndNewlines)
            if !primary.isEmpty { return primary }
            return video.embedURL.trimmingCharacters(in: .whitespacesAndNewlines)
        }()
        guard !urlString.isEmpty, let url = URL(string: urlString) else { return }
        audioPlayerManager.pause()
        videoPlaybackManager.stop()
        activePresentedSheetBinding.wrappedValue = nil
        beginHeroMoment(SkydownHeroSourceID.homeFeaturedVideo)
        originalVideoViewerTarget = HomeOriginalVideoViewerTarget(
            urlString: url.absoluteString,
            title: video.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Original" : video.title
        )
    }

    private func stopAllMediaPlayback() {
        audioPlayerManager.pause()
        videoPlaybackManager.stop()
    }

    private func triggerQuickAction(_ action: @escaping () -> Void) {
        guard !isQuickActionCoolingDown else { return }
        isQuickActionCoolingDown = true
        action()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
            isQuickActionCoolingDown = false
        }
    }

    private func runProductivityAction(presenting sheet: HomePresentedSheet) {
        triggerQuickAction {
            if authManager.userSession == nil, let onGuestSignIn {
                onGuestSignIn()
            } else {
                presentSheet(sheet)
            }
        }
    }


    @MainActor
    private func runFounderBriefing(mode: FounderBriefingMode) async {
        let uid = authManager.userSession?.id
        await briefingStore.run(
            mode: mode,
            uid: uid,
            isOwner: authManager.userSession?.isPlatformOwner == true,
            sessionIsCurrent: {
                authManager.userSession?.id == uid &&
                authManager.userSession?.isPlatformOwner == true
            }
        )
    }

    private func openVideoHubFromMediaCluster(video: FeaturedHomeVideo) {
        stopAllMediaPlayback()
        activePresentedSheetBinding.wrappedValue = nil
        beginHeroMoment(SkydownHeroSourceID.homeFeaturedVideo)
        fullscreenVideoTarget = HomeFullscreenVideoTarget(video: video)
    }

    private func beginHeroMoment(_ source: String) {
        heroSourceID = source
        SkydownHeroFeedback.open()
    }

    private func endHeroMoment() {
        guard heroSourceID != nil else { return }
        SkydownHeroFeedback.dock()
        heroSourceID = nil
    }

    private func openOriginalFromMediaCluster(video: FeaturedHomeVideo) {
        if video.supportsInlinePlayback {
            openVideoHubFromMediaCluster(video: video)
            return
        }
        openOriginalVideo(video)
    }
}

private enum HomePresentedSheet: String, Identifiable, Equatable {
    case nicmaProducer
    case reminderComposer
    case taskComposer
    case noteComposer
    case reminderManager
    case taskManager
    case noteManager
    var id: String { rawValue }
}
