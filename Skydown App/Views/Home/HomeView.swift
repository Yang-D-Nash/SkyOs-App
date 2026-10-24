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
        onOpenMedia: ((Bool) -> Void)? = nil,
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
        self.onOpenMedia = onOpenMedia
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
            onOpenMedia: onOpenMedia,
            briefingService: briefingService
        )
    }
}

private enum HomeSectionAnchor: String {
    case release
    case video
}


struct HomeViewContent: View {
    var onOpenChats: (() -> Void)?
    @StateObject private var briefingStore: HomeFounderBriefingStore
    var onOpenMedia: ((Bool) -> Void)?
    @StateObject private var viewModel = HomeViewModel()
    @StateObject private var audioPlayerManager = AudioPlayerManager()
    @StateObject private var videoPlaybackManager = HomeInlineVideoPlaybackManager()
    @State private var sheetPresentation = SkydownQueuedPresentation<HomePresentedSheet>()
    @State private var fullscreenVideoTarget: HomeFullscreenVideoTarget?
    @State private var originalVideoViewerTarget: HomeOriginalVideoViewerTarget?
    @State private var hasLoadedInitialHomeContent = false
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
        onOpenMedia: ((Bool) -> Void)? = nil,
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
        self.onOpenMedia = onOpenMedia
        _briefingStore = StateObject(wrappedValue: HomeFounderBriefingStore(service: briefingService))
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
                                if let onOpenMedia {
                                    audioPlayerManager.stop()
                                    videoPlaybackManager.stop()
                                    onOpenMedia(false)
                                    return
                                }
                                withAnimation(scrollAnimation) {
                                    proxy.scrollTo(HomeSectionAnchor.release.rawValue, anchor: .top)
                                }
                            }
                            let openVideoSection = {
                                if let onOpenMedia {
                                    audioPlayerManager.stop()
                                    videoPlaybackManager.stop()
                                    onOpenMedia(true)
                                    return
                                }
                                withAnimation(scrollAnimation) {
                                    proxy.scrollTo(HomeSectionAnchor.video.rawValue, anchor: .top)
                                }
                            }
                            VStack(alignment: .leading, spacing: SkydownLayout.sectionSpacing) {
                                Spacer()
                                    .frame(height: 4)
                                HomeHeroIntroCard(
                                    viewModel: viewModel,
                                    colorScheme: colorScheme,
                                    onOpenProfile: onOpenProfile,
                                    onOpenTrack: openReleaseSection,
                                    onOpenVideo: openVideoSection,
                                    hidesThirdPartyMediaSurfaces: AppleReviewCompliance.hidesThirdPartyMediaSurfaces
                                )
                                .padding(.vertical, 4)
                                .homeReveal(0)

                                if let onOpenChats {
                                    HomeChatEntry(colorScheme: colorScheme, action: onOpenChats)
                                }

                                HomeUtilityRow(
                                    colorScheme: colorScheme,
                                    onOpenMusic: openReleaseSection,
                                    onOpenVideo: openVideoSection,
                                    onOpenMerch: onOpenShop ?? onOpenCart,
                                    onOpenSettings: onOpenSettings,
                                    hidesThirdPartyMediaSurfaces: AppleReviewCompliance.hidesThirdPartyMediaSurfaces
                                )

                                if !AppleReviewCompliance.hidesThirdPartyMediaSurfaces {
                                    HomeServicesOverview(
                                        colorScheme: colorScheme,
                                        onOpenMerch: onOpenShop ?? onOpenCart,
                                        onOpenStudio: onOpenArtistPage.map { open in { open("NICMA STUDIO") } }
                                    )
                                }

                                if !AppleReviewCompliance.hidesThirdPartyMediaSurfaces {
                                    HomeMediaClusterSection(
                                        colorScheme: colorScheme,
                                        viewModel: viewModel,
                                        playbackManager: audioPlayerManager,
                                        videoPlaybackManager: videoPlaybackManager,
                                        onOpenVideoHub: openVideoHubFromMediaCluster(video:),
                                        onOpenOriginal: openOriginalFromMediaCluster(video:)
                                    )
                                    .homeReveal(3)
                                }

                                if !AppleReviewCompliance.hidesThirdPartyMediaSurfaces {
                                    DisclosureGroup(AppLocalized.text("home.artist_links.title", fallback: "Artist links")) {
                                    HomeArtistSocialLinksRow(
                                        colorScheme: colorScheme,
                                        onOpenArtistPage: { artistName in
                                            if let onOpenArtistPage {
                                                onOpenArtistPage(artistName)
                                            } else {
                                                openReleaseSection()
                                            }
                                        }
                                    )
                                    .homeReveal(3)
                                    }
                                    .font(.subheadline.weight(.semibold))
                                    .tint(AppColors.accent(for: colorScheme))
                                    .accessibilityIdentifier("home.artist_links.expand")
                                }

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
                            .background {
                                LinearGradient(
                                    colors: [
                                        AppColors.accent(for: colorScheme).opacity(0.026),
                                        AppColors.accentMystic(for: colorScheme).opacity(0.016),
                                        AppColors.accentHighlight(for: colorScheme).opacity(0.012),
                                        AppColors.primaryBackground(for: colorScheme)
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            }

                        }
                        .frame(maxWidth: contentWidth, alignment: .leading)
                        .padding(.horizontal, layout.horizontalPadding)
                        .padding(.top, SkydownLayout.screenTopPadding * 0.5)
                        .padding(.bottom, SkydownLayout.screenBottomPadding)
                        .frame(maxWidth: .infinity)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize, axes: .vertical)
            .refreshable {
                viewModel.refresh()
                SkydownHaptics.notification(.success)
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
                .overlay { HomeMapBackdrop(colorScheme: colorScheme) }
                .ignoresSafeArea()
            }
            .navigationTitle("22kydwn")
            .navigationBarTitleDisplayMode(.inline)
            .skydownNavigationChrome(colorScheme: colorScheme)
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    if let onOpenChats {
                        Button("Chats", systemImage: "bubble.left.and.bubble.right") {
                            onOpenChats()
                        }
                        .labelStyle(.iconOnly)
                        .frame(minWidth: 44, minHeight: 44)
                        .accessibilityHint("Öffnet deine persönlichen Gespräche und Kontaktanfragen")
                    }
                    if let onOpenWorkflow {
                        SkydownBrandActionButton(
                            title: "",
                            systemImage: "arrow.triangle.branch",
                            accent: AppColors.accentHighlight(for: colorScheme),
                            colorScheme: colorScheme,
                            role: .muted,
                            font: .subheadline.weight(.semibold),
                            cornerRadius: SkydownLayout.denseRadius,
                            verticalPadding: 8,
                            expandToFullWidth: false,
                            action: onOpenWorkflow
                        )
                        .skydownInteractiveFeedback()
                        .accessibilityLabel(AppLocalized.text("home.toolbar.workflow", fallback: "Open automations"))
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
                audioPlayerManager.stop()
                videoPlaybackManager.stop()
            }
        }
        .onChange(of: authManager.userSession?.id) { _, _ in
            briefingStore.invalidate()
        }
        .onChange(of: authManager.userSession?.isPlatformOwner) { _, isOwner in
            if isOwner != true { briefingStore.invalidate() }
        }
        .sheet(item: activePresentedSheetBinding) { sheet in
            NavigationStack {
                switch sheet {
                case .nicmaProducer: NicmaProducerView { activePresentedSheetBinding.wrappedValue = nil }
                case .reminderComposer:
                    HomeReminderComposerSheet(
                        colorScheme: colorScheme,
                        onCreate: { title, dueAt in
                            try await viewModel.createReminder(title: title, dueAt: dueAt)
                        }
                    )
                case .taskComposer:
                    HomeTaskComposerSheet(
                        colorScheme: colorScheme,
                        onCreate: { title, details, dueAt in
                            try await viewModel.createTask(title: title, details: details, dueAt: dueAt)
                        }
                    )
                case .noteComposer:
                    HomeNoteComposerSheet(
                        colorScheme: colorScheme,
                        onCreate: { title, content in
                            try await viewModel.createNote(title: title, content: content)
                        }
                    )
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
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
        .fullScreenCover(item: $originalVideoViewerTarget) { target in
            SkydownOriginalVideoDestinationView(urlString: target.urlString, title: target.title)
        }
        .fullScreenCover(item: $fullscreenVideoTarget) { target in
            HomeFullscreenVideoViewer(video: target.video)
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
                                .font(.footnote.weight(.semibold))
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
        audioPlayerManager.stop()
        videoPlaybackManager.stop()
        activePresentedSheetBinding.wrappedValue = nil
        originalVideoViewerTarget = HomeOriginalVideoViewerTarget(
            urlString: url.absoluteString,
            title: video.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Original" : video.title
        )
    }

    private func stopAllMediaPlayback() {
        audioPlayerManager.stop()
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
        fullscreenVideoTarget = HomeFullscreenVideoTarget(video: video)
    }

    private func openOriginalFromMediaCluster(video: FeaturedHomeVideo) {
        if video.supportsInlinePlayback {
            openVideoHubFromMediaCluster(video: video)
            return
        }
        openOriginalVideo(video)
    }
}

@MainActor
private func homeTrackedSignalCount(_ viewModel: HomeViewModel) -> Int {
    [viewModel.featuredTrack != nil, viewModel.featuredVideo != nil]
        .filter { $0 }
        .count
}

@MainActor
private func homeCommandPriorityTarget(_ viewModel: HomeViewModel) -> String {
    if viewModel.featuredTrack == nil { return "music" }
    if viewModel.featuredVideo == nil { return "visuals" }
    let hour = Calendar.current.component(.hour, from: Date())
    return hour < 12 ? "music" : "visuals"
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
