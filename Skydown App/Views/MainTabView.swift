//
//  ContentView.swift
//  Skydown App
//
//  Created by Yang D. Nash on 23.07.25.
//

import SwiftUI

enum AppleReviewCompliance {
    static let hidesThirdPartyMediaSurfaces = false
}

enum MainTab: Hashable {
    case hub
    case zweizwei
    case skydown
    case merch
    case tools

    /// Position in der Reel-Leiste (MERCH · MUSIK · HOME · VIDEO · KI); bestimmt die Richtung des Eintritts.
    static func reelOrder(of tab: MainTab) -> Int {
        switch tab {
        case .merch: return 0
        case .zweizwei: return 1
        case .hub: return 2
        case .skydown: return 3
        case .tools: return 4
        }
    }
}

private enum AIHubMode: String, CaseIterable, Identifiable {
    case bot = "Bot"
    case agent = "Agent"

    var id: String { rawValue }

    var iconName: String {
        switch self {
        case .bot:
            return "sparkles"
        case .agent:
            return "bolt.fill"
        }
    }

    var displayTitle: String {
        switch self {
        case .bot:
            return AppLocalized.text("ai.hub.mode.core_ai", fallback: "AI chat")
        case .agent:
            return AppLocalized.text("ai.hub.mode.agent", fallback: "Agent")
        }
    }

    var displaySubtitle: String {
        switch self {
        case .bot:
            return AppLocalized.text("ai.hub.mode.core_ai.subtitle", fallback: "Questions & ideas")
        case .agent:
            return AppLocalized.text("ai.hub.mode.agent.subtitle", fallback: "Plan tasks")
        }
    }
}

private enum MainTabModal: Identifiable, Equatable {
    case notifications
    case chats
    case settings
    case profile
    case cart
    case login(AuthEntryContext)

    var id: String {
        switch self {
        case .notifications: return "notifications"
        case .chats: return "chats"
        case .settings: return "settings"
        case .profile: return "profile"
        case .cart: return "cart"
        case .login(let context): return "login-\(context.rawValue)"
        }
    }
}

private enum TopBarPreset {
    static func useMiniMode(horizontalSizeClass: UserInterfaceSizeClass?) -> Bool {
        horizontalSizeClass == .compact
    }

    static func sessionChipHorizontalPadding(useMiniMode: Bool) -> CGFloat {
        useMiniMode ? 9 : 11
    }

    static func sessionChipVerticalPadding(useMiniMode: Bool) -> CGFloat {
        useMiniMode ? 5 : 6
    }

    static func actionIconPadding(horizontalSizeClass: UserInterfaceSizeClass?) -> CGFloat {
        horizontalSizeClass == .compact ? 8 : 10
    }
}

struct MainTabView: View {
    @AppStorage("colorScheme") private var colorScheme: String = "system"
    @Environment(\.colorScheme) private var systemColorScheme
    @Environment(\.accessibilityReduceMotion) private var accessibilityReduceMotion
    @EnvironmentObject private var services: AppServices
    @EnvironmentObject private var featureFlags: FeatureFlagsService
    @EnvironmentObject private var authManager: AuthManager
    @State private var selectedTab: MainTab = .hub
    @State private var lastNonToolsTab: MainTab = .hub
    @State private var modalPresentation = SkydownQueuedPresentation<MainTabModal>()
    @State private var showsWorkflowWorkspace = false
    /// Einstieg über die Home-Karte: die KI öffnet den Co-Writer, sobald der Tab-Wechsel sitzt.
    @State private var pendingCoWriterOpen = false
    /// Richtung des Szenen-Eintritts: vorwärts von rechts, zurück von links (wie Android `PrimaryNext/Previous`).
    @State private var tabEntranceTravel: CGFloat = 22
    @State private var pendingAgentPrefillPrompt: String?
    @State private var pendingZweizweiArtistPageRequest: String?
    @State private var pendingZweizweiCatalogArtistRequest: String?
    @State private var settingsInitialAdminWorkspaceRawValue: String?
    @State private var loginReturnModal: MainTabModal?
    @State private var resumesAfterLogin = false

    private var isMusicPreviewContextVisible: Bool {
        (selectedTab == .hub || selectedTab == .zweizwei) && modalPresentation.activeItem == nil
    }

    private var preferredScheme: ColorScheme? {
        switch colorScheme {
        case "light":
            return .light
        case "dark":
            return .dark
        default:
            return nil
        }
    }

    private var currentScheme: ColorScheme {
        preferredScheme ?? systemColorScheme
    }

    init(initialTab: MainTab = .hub) {
        _selectedTab = State(initialValue: initialTab)
        _lastNonToolsTab = State(initialValue: initialTab == .tools ? .hub : initialTab)
    }

    private var hasAIAccess: Bool {
        featureFlags.allowsAIAccess(for: authManager.userSession)
    }

    private var coWriterEntry: CoWriterHomeEntry {
        let user = authManager.userSession
        return CoWriterHomeEntry.resolve(
            aiEnabled: featureFlags.isAIEnabled,
            accessOff: featureFlags.aiAccessMode == .off,
            adminOnly: featureFlags.aiAccessMode == .adminOnly,
            signedIn: user != nil,
            hasConsent: user?.hasAIDataSharingConsent == true,
            isStaff: user?.hasStaffAccess == true
        )
    }

    private var isOwner: Bool {
        authManager.userSession?.isPlatformOwner == true
    }

    /// Single Skydown chrome accent for tab bar + `.accentColor` — avoids per-tab Spotify/YouTube retail colors reading as five separate products.
    private var selectedTabAccent: Color {
        AppColors.accentMystic(for: currentScheme)
    }

    private var atmosphereWorld: SkydownAtmosphereWorld {
        switch selectedTab {
        case .hub: return .home
        case .zweizwei: return .music
        case .skydown: return .video
        case .merch: return .shop
        case .tools: return .intelligence
        }
    }

    private func localized(_ key: String, _ fallback: String) -> String {
        AppLocalized.text(key, fallback: fallback)
    }

    var body: some View {
        Group {
            if SkydownPlatform.isDesktop {
                rootTabView
                    .inspector(isPresented: desktopAccessoryPresented) {
                        if let activeModal = modalPresentation.activeItem {
                            modalContent(for: activeModal)
                                .inspectorColumnWidth(min: 320, ideal: 420, max: 520)
                        }
                    }
            } else {
                rootTabView
                    .sheet(item: activeModalBinding, onDismiss: resumeAfterSuccessfulLogin) { modal in
                        modalContent(for: modal)
                            .skydownSheetChrome()
                    }
            }
        }
        .skydownPremiumInputSurface()
        .onReceive(NotificationCenter.default.publisher(for: GuidedToolsTour.requested)) { _ in
            modalPresentation.updatePresentedItem(nil)
            openAITools()
        }
        .onReceive(AppNotificationCoordinator.shared.$showCenter) { show in
            if show { AppNotificationCoordinator.shared.showCenter = false; presentModal(.notifications) }
        }
        .accentColor(selectedTabAccent)
        .background {
            AppColors.primaryBackground(for: currentScheme)
                .edgesIgnoringSafeArea(.all)
                .overlay {
                    SkydownAtmosphereBackdrop(colorScheme: currentScheme, world: atmosphereWorld)
                        .animation(accessibilityReduceMotion ? nil : SkydownMotion.tabContextTransition,
                                   value: atmosphereWorld)
                }
        }
        .preferredColorScheme(preferredScheme)
        .onChange(of: hasAIAccess) { _, allowed in
            if !allowed {
                showsWorkflowWorkspace = false
                pendingCoWriterOpen = false
            }
        }
        .onChange(of: selectedTab) { oldTab, newTab in
            tabEntranceTravel = MainTab.reelOrder(of: newTab) >= MainTab.reelOrder(of: oldTab) ? 22 : -22
            services.musicPreviewSession.setMediaRootVisible(isMusicPreviewContextVisible)
            if newTab != .tools {
                lastNonToolsTab = newTab
                showsWorkflowWorkspace = false
            }
        }
        .task(id: selectedTab) {
            guard selectedTab == .tools else { return }
            await featureFlags.refresh()
            await authManager.refreshCurrentUser(maxAge: 120)
        }
        .onChange(of: modalPresentation.activeItem) { _, _ in
            services.musicPreviewSession.setMediaRootVisible(isMusicPreviewContextVisible)
        }
        .onAppear { services.musicPreviewSession.setMediaRootVisible(isMusicPreviewContextVisible) }
        .onDisappear { services.musicPreviewSession.setMediaRootVisible(false) }
    }

    private var rootTabView: some View {
        TabView(selection: selectedTabBinding) {
            Group {
                DeferredView {
                    ShopView(
                        authManager: services.authManager,
                        onOpenLogin: { presentLogin(.merchShop) },
                        onOpenCart: { presentModal(.cart) },
                        onOpenProfile: { presentModal(.profile) },
                        onOpenSettings: { presentSettings() },
                        onGuestSignIn: { presentLogin(.standard) },
                        onExploreMusic: AppleReviewCompliance.hidesThirdPartyMediaSurfaces ? nil : { selectTab(.zweizwei) },
                        merchandiseService: services.merchandiseService
                    )
                    .skydownSceneActivation(isActive: selectedTab == .merch, axis: .horizontal, travel: tabEntranceTravel)
                }
                .tabItem { Label(localized("tabs.merch", "Merch"), systemImage: "bag.fill") }
                .skydownTabBadge(count: services.cartViewModel.items.count)
                .tag(MainTab.merch)

                if !AppleReviewCompliance.hidesThirdPartyMediaSurfaces {
                    DeferredView {
                        ZweizweiTabView(
                            artistPageRequest: pendingZweizweiArtistPageRequest,
                            onConsumeArtistPageRequest: { pendingZweizweiArtistPageRequest = nil },
                            catalogArtistRequest: pendingZweizweiCatalogArtistRequest,
                            onConsumeCatalogArtistRequest: { consumed in
                                if pendingZweizweiCatalogArtistRequest == consumed { pendingZweizweiCatalogArtistRequest = nil }
                            },
                            onOpenCart: { presentModal(.cart) },
                            onOpenProfile: { presentModal(.profile) },
                            onOpenSettings: { presentSettings() },
                            onGuestSignIn: { presentLogin(.music) }
                        )
                        .skydownSceneActivation(isActive: selectedTab == .zweizwei, axis: .horizontal, travel: tabEntranceTravel)
                    }
                    .tabItem { Label(localized("tabs.music", "Music"), systemImage: "waveform.circle.fill") }
                    .tag(MainTab.zweizwei)
                }

                DeferredView {
                    HomeView(
                        onOpenChats: { presentModal(.chats) },
                        onOpenCart: { presentModal(.cart) },
                        onOpenShop: { selectTab(.merch) },
                        onOpenProfile: { presentModal(.profile) },
                        onOpenSettings: { presentSettings() },
                        onGuestSignIn: { presentLogin(.standard) },
                        onOpenWorkflow: hasAIAccess ? { openAITools(workflow: true) } : nil,
                        onOpenWorkflowWithPrompt: (hasAIAccess && isOwner) ? { prompt in
                            pendingAgentPrefillPrompt = prompt
                            openAITools(workflow: true)
                        } : nil,
                        onOpenArtistPage: AppleReviewCompliance.hidesThirdPartyMediaSurfaces ? nil : { artistName in
                            pendingZweizweiCatalogArtistRequest = nil
                            pendingZweizweiArtistPageRequest = artistName
                            withAnimation(
                                SkydownMotion.preferredScreenTransition(
                                    accessibilityReduceMotion: accessibilityReduceMotion
                                )
                            ) {
                                selectedTab = .zweizwei
                            }
                        },
                        onOpenMusicForArtist: AppleReviewCompliance.hidesThirdPartyMediaSurfaces ? nil : { artistName in
                            pendingZweizweiArtistPageRequest = nil
                            pendingZweizweiCatalogArtistRequest = artistName
                            withAnimation(SkydownMotion.preferredScreenTransition(accessibilityReduceMotion: accessibilityReduceMotion)) {
                                selectedTab = .zweizwei
                            }
                        },
                        onOpenMedia: { isVideo in
                            pendingZweizweiArtistPageRequest = nil
                            pendingZweizweiCatalogArtistRequest = nil
                            withAnimation(SkydownMotion.preferredScreenTransition(accessibilityReduceMotion: accessibilityReduceMotion)) {
                                selectedTab = isVideo ? .skydown : .zweizwei
                            }
                        },
                        coWriter: HomeCoWriterAccess(entry: coWriterEntry, open: openCoWriterFromHome)
                    )
                    .skydownSceneActivation(isActive: selectedTab == .hub, axis: .horizontal, travel: tabEntranceTravel)
                }
                .tabItem { Label(localized("tabs.home", "Home"), systemImage: "house.fill") }
                .tag(MainTab.hub)

                if !AppleReviewCompliance.hidesThirdPartyMediaSurfaces {
                    DeferredView {
                        VideoHubTabView(
                            onOpenCart: { presentModal(.cart) },
                            onOpenProfile: { presentModal(.profile) },
                            onOpenSettings: { presentSettings() },
                            onGuestSignIn: { presentLogin(.standard) }
                        )
                        .skydownSceneActivation(isActive: selectedTab == .skydown, axis: .horizontal, travel: tabEntranceTravel)
                    }
                    .tabItem { Label(localized("tabs.videos", "Videos"), systemImage: "play.rectangle.fill") }
                    .tag(MainTab.skydown)
                }

                DeferredView {
                    AIHubView(
                        aiChatService: services.aiChatService,
                        agentChatService: services.agentChatService,
                        featureFlags: services.featureFlags,
                        showsWorkflowWorkspace: $showsWorkflowWorkspace,
                        pendingAgentPrefillPrompt: $pendingAgentPrefillPrompt,
                        pendingCoWriterOpen: $pendingCoWriterOpen,
                        onExitImmersive: exitAITools,
                        onOpenCart: { presentModal(.cart) },
                        onOpenLogin: { presentLogin(.ai) },
                        onGuestSignIn: { presentLogin(.standard) },
                        onOpenProfile: { presentModal(.profile) },
                        onOpenSettings: { presentSettings() },
                        onOpenAutomationSettings: { presentSettings(initialAdminWorkspaceRawValue: "Automation") },
                        onOpenHomeProductivityFromAgent: { target in
                            withAnimation(
                                SkydownMotion.preferredScreenTransition(
                                    accessibilityReduceMotion: accessibilityReduceMotion
                                )
                            ) {
                                showsWorkflowWorkspace = false
                                selectedTab = .hub
                            }
                            NotificationCenter.default.post(
                                name: .skydownOpenHomeProductivitySheet,
                                object: nil,
                                userInfo: ["sheet": target.rawValue]
                            )
                        }
                    )
                    .skydownSceneActivation(isActive: selectedTab == .tools, axis: .horizontal, travel: tabEntranceTravel)
                }
                .tabItem { Label(localized("tabs.tools", "AI"), systemImage: "sparkles") }
                .tag(MainTab.tools)
            }
            // SKYDOWN Deep: on iPhone the reel below replaces the system tab bar.
            .skydownTabBarChrome(
                colorScheme: currentScheme,
                accent: selectedTabAccent,
                isVisible: SkydownPlatform.isDesktop
            )
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !SkydownPlatform.isDesktop && selectedTab != .tools {
                // Die Leiste gleitet beim Wechsel in die KI ruhig nach unten statt zu verschwinden; der Inhalt
                // wächst im selben Übergang in den frei werdenden Platz.
                SkydownReelNavigation(items: reelItems, selection: selectedTabBinding, colorScheme: currentScheme)
                    .transition(accessibilityReduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
            }
        }
        // Tab switches cut directly; no letterbox sweep over the new world (speed, owner feedback 03.12.).
        .skydownSelectionFeedback(trigger: selectedTab)
    }

    /// Same worlds and order as the TabView; media worlds follow the review-compliance flag.
    private var reelItems: [SkydownReelItem<MainTab>] {
        let showsMedia = !AppleReviewCompliance.hidesThirdPartyMediaSurfaces
        var items = [SkydownReelItem(id: MainTab.merch, title: localized("tabs.merch", "Merch"))]
        if showsMedia { items.append(SkydownReelItem(id: .zweizwei, title: localized("tabs.music", "Music"))) }
        items.append(SkydownReelItem(id: .hub, title: localized("tabs.home", "Home")))
        if showsMedia { items.append(SkydownReelItem(id: .skydown, title: localized("tabs.videos", "Videos"))) }
        items.append(SkydownReelItem(id: .tools, title: localized("tabs.tools", "AI")))
        return items
    }

    private var selectedTabBinding: Binding<MainTab> {
        Binding(
            get: { selectedTab },
            set: { newTab in
                withAnimation(
                    SkydownMotion.preferredScreenTransition(accessibilityReduceMotion: accessibilityReduceMotion)
                ) {
                    selectedTab = newTab
                }
                if modalPresentation.activeItem == .settings {
                    modalPresentation.updatePresentedItem(nil)
                }
            }
        )
    }

    private var activeModalBinding: Binding<MainTabModal?> {
        Binding(
            get: { modalPresentation.activeItem },
            set: { modalPresentation.updatePresentedItem($0) }
        )
    }

    /// Ein Weg für jeden Tab-Wechsel aus dem Code: gleiche Animation wie ein Tipp auf die Leiste.
    private func selectTab(_ tab: MainTab) {
        withAnimation(SkydownMotion.preferredScreenTransition(accessibilityReduceMotion: accessibilityReduceMotion)) {
            selectedTab = tab
        }
    }

    /// Ein Weg in die KI: Arbeitsbereich und Co-Writer werden mit demselben Übergang gesetzt.
    private func openAITools(workflow: Bool = false, coWriter: Bool = false) {
        pendingCoWriterOpen = coWriter
        withAnimation(SkydownMotion.preferredScreenTransition(accessibilityReduceMotion: accessibilityReduceMotion)) {
            showsWorkflowWorkspace = workflow
            selectedTab = .tools
        }
    }

    private func openCoWriterFromHome() {
        switch coWriterEntry {
        case .open: openAITools(coWriter: true)
        case .signIn: presentLogin(.ai)
        case .unlock: openAITools()
        case .hidden: break
        }
    }

    private func exitAITools() {
        let fallbackTab = lastNonToolsTab == .tools ? .hub : lastNonToolsTab
        withAnimation(
            SkydownMotion.preferredScreenTransition(accessibilityReduceMotion: accessibilityReduceMotion)
        ) {
            showsWorkflowWorkspace = false
            selectedTab = fallbackTab
        }
    }

    private var desktopAccessoryPresented: Binding<Bool> {
        Binding(
            get: { modalPresentation.activeItem != nil },
            set: { isPresented in
                if !isPresented {
                    modalPresentation.updatePresentedItem(nil)
                }
            }
        )
    }

    @ViewBuilder
    private func modalContent(for modal: MainTabModal) -> some View {
        switch modal {
        case .notifications:
            if let uid = authManager.userSession?.id {
                AppNotificationCenterView(uid: uid, initialEventID: AppNotificationCoordinator.shared.pendingEventID).id(uid)
            } else {
                ContentUnavailableView(AppLocalized.text("views.main_tab.please_sign_in", fallback: "Bitte anmelden"), systemImage: "person.crop.circle",
                    description: Text(AppLocalized.text("views.main_tab.your_notifications_are_only", fallback: "Deine Benachrichtigungen sind nur in deinem angemeldeten Konto sichtbar.")))
            }
        case .chats:
            if let uid = authManager.userSession?.id {
                DirectChatWorkspaceView(workspace: services.directChatWorkspace, uid: uid,
                    epoch: authManager.currentSessionIdentity, isOwner: isOwner,
                    canSupport: authManager.userSession?.resolvedRole == .admin)
                    .id(authManager.currentSessionIdentity)
            } else {
                NavigationStack {
                    ContentUnavailableView {
                        Label(AppLocalized.text("views.main_tab.personal_chats", fallback: "Persönliche Chats"), systemImage: "bubble.left.and.bubble.right")
                    } description: {
                        Text(AppLocalized.text("views.main_tab.sign_in_to_manage", fallback: "Melde dich an, um Kontaktanfragen und Gespräche zu verwalten."))
                    } actions: {
                        Button(AppLocalized.text("auth.login.title", fallback: "Anmelden")) { presentLogin(.standard) }
                    }
                }
            }
        case .settings:
            DeferredSettingsPresentation(
                colorScheme: $colorScheme,
                initialAdminWorkspaceRawValue: settingsInitialAdminWorkspaceRawValue,
                onOpenAgentWithPrompt: { prompt in
                    pendingAgentPrefillPrompt = prompt
                    withAnimation(
                        SkydownMotion.preferredScreenTransition(
                            accessibilityReduceMotion: accessibilityReduceMotion
                        )
                    ) {
                        showsWorkflowWorkspace = true
                        modalPresentation.updatePresentedItem(nil)
                        selectedTab = .tools
                    }
                }
            )
        case .profile:
            ProfileView(
                authManager: services.authManager,
                onOpenSettings: { presentSettings() }
            )
        case .cart:
            CartView(
                onOpenProfile: { presentModal(.profile) },
                onOpenSettings: { presentSettings() },
                onGuestSignIn: { presentLogin(.cart) }
            )
        case .login(let context):
            LoginView(entryContext: context) {
                resumesAfterLogin = true
                if SkydownPlatform.isDesktop {
                    modalPresentation.updatePresentedItem(nil)
                    resumeAfterSuccessfulLogin()
                }
            }
        }
    }

    private func presentModal(_ modal: MainTabModal) {
        modalPresentation.request(modal)
    }

    private func presentLogin(_ context: AuthEntryContext) {
        resumesAfterLogin = false
        switch modalPresentation.activeItem {
        case .notifications: loginReturnModal = .notifications
        case .chats: loginReturnModal = .chats
        case .cart: loginReturnModal = .cart
        case .profile: loginReturnModal = .profile
        case .settings: loginReturnModal = .settings
        default: loginReturnModal = nil
        }
        presentModal(.login(context))
    }

    private func resumeAfterSuccessfulLogin() {
        guard resumesAfterLogin else { return }
        resumesAfterLogin = false
        defer { loginReturnModal = nil }
        guard authManager.userSession?.id != nil, let destination = loginReturnModal else { return }
        presentModal(destination)
    }

    private func presentSettings(initialAdminWorkspaceRawValue: String? = nil) {
        settingsInitialAdminWorkspaceRawValue = initialAdminWorkspaceRawValue
        presentModal(.settings)
    }
}

private struct DeferredSettingsPresentation: View {
    @Binding var colorScheme: String
    let initialAdminWorkspaceRawValue: String?
    let onOpenAgentWithPrompt: ((String) -> Void)?
    @Environment(\.accessibilityReduceMotion) private var accessibilityReduceMotion
    @Environment(\.colorScheme) private var systemColorScheme
    @State private var isReady = false

    private var effectiveColorScheme: ColorScheme {
        switch colorScheme {
        case "light":
            return .light
        case "dark":
            return .dark
        default:
            return systemColorScheme
        }
    }

    var body: some View {
        ZStack {
            if isReady {
                SettingsView(
                    colorScheme: $colorScheme,
                    initialAdminWorkspaceRawValue: initialAdminWorkspaceRawValue,
                    onOpenAgentWithPrompt: onOpenAgentWithPrompt
                )
                .transition(.opacity)
            } else {
                ZStack {
                    AppColors.screenGradient(
                        for: effectiveColorScheme,
                        secondaryAccent: AppColors.accentHighlight(for: effectiveColorScheme)
                    )
                    .ignoresSafeArea()

                    VStack(spacing: SkydownLayout.stackSpacingRelaxed) {
                        SkydownPremiumCircularProgress(
                            tint: AppColors.accent(for: effectiveColorScheme),
                            colorScheme: effectiveColorScheme,
                            scale: 0.92
                        )

                        Text(AppLocalized.text("settings.loading", fallback: "Loading settings"))
                            .font(.inter(.headline))
                            .foregroundColor(AppColors.text(for: effectiveColorScheme))
                    }
                }
                .transition(.opacity)
            }
        }
        .task {
            guard !isReady else { return }
            await Task.yield()
            withAnimation(
                SkydownMotion.preferredStatusTransition(accessibilityReduceMotion: accessibilityReduceMotion)
            ) {
                isReady = true
            }
        }
    }
}

struct AppSessionToolbarActions: View {
    @State private var showTour = false
    let onOpenCart: (() -> Void)?
    let onOpenProfile: (() -> Void)?
    let onOpenSettings: () -> Void
    let onGuestSignIn: (() -> Void)?
    /// Im KI-Chat steht keine Tasche in der Leiste (Owner 04.12.); der Warenkorb liegt dann im „…“-Menü.
    let showsCartShortcut: Bool
    @EnvironmentObject private var authManager: AuthManager
    @EnvironmentObject private var cartViewModel: CartViewModel
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    init(
        onOpenCart: (() -> Void)? = nil,
        onOpenProfile: (() -> Void)? = nil,
        onOpenSettings: @escaping () -> Void,
        onGuestSignIn: (() -> Void)? = nil,
        showsCartShortcut: Bool = true
    ) {
        self.onOpenCart = onOpenCart
        self.onOpenProfile = onOpenProfile
        self.onOpenSettings = onOpenSettings
        self.onGuestSignIn = onGuestSignIn
        self.showsCartShortcut = showsCartShortcut
    }

    private var displayName: String {
        let trimmed = authManager.userSession?.username.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return trimmed.isEmpty ? AppLocalized.text("common.guest", fallback: "Guest") : trimmed
    }

    private var initials: String {
        String(displayName.prefix(1)).uppercased()
    }

    private var sessionAccent: Color {
        authManager.userSession == nil
            ? AppColors.accentMystic(for: colorScheme)
            : AppColors.accent(for: colorScheme)
    }

    private var shouldCollapseIdentityLabel: Bool {
        horizontalSizeClass == .compact
    }

    // Balanced preset:
    // - compact (phone): mini menu + tighter chip
    // - regular (tablet/desktop): identity visible + direct actions
    private var useMiniMode: Bool {
        TopBarPreset.useMiniMode(horizontalSizeClass: horizontalSizeClass)
    }

    private var usesOverflowMenu: Bool { useMiniMode || !showsCartShortcut }

    private var sessionChipHorizontalPadding: CGFloat {
        TopBarPreset.sessionChipHorizontalPadding(useMiniMode: useMiniMode)
    }

    private var sessionChipVerticalPadding: CGFloat {
        TopBarPreset.sessionChipVerticalPadding(useMiniMode: useMiniMode)
    }

    var body: some View {
        HStack(spacing: SkydownLayout.stackSpacingPill) {
            if !useMiniMode {
                Button(action: authManager.userSession == nil ? onOpenSettings : (onOpenProfile ?? onOpenSettings)) {
                    HStack(spacing: SkydownLayout.stackSpacingPill) {
                        ZStack(alignment: .bottomTrailing) {
                            if let profileImageURL = authManager.userSession?.profileImageURL,
                               let url = URL(string: profileImageURL) {
                                AsyncImage(url: url) { image in
                                    image
                                        .resizable()
                                        .scaledToFill()
                                } placeholder: {
                                    profileFallbackAvatar
                                }
                                .frame(width: 28, height: 28)
                                .clipShape(Circle())
                            } else {
                                profileFallbackAvatar
                            }

                            Circle()
                                .fill(sessionAccent)
                                .frame(width: 9, height: 9)
                                .overlay(
                                    Circle()
                                        .stroke(AppColors.cardBackground(for: colorScheme), lineWidth: 1.5)
                                )
                                .offset(x: 2, y: 1)
                        }

                        if !shouldCollapseIdentityLabel {
                            Text(displayName)
                                .font(.inter(.footnote).weight(.semibold))
                                .foregroundColor(AppColors.text(for: colorScheme))
                                .lineLimit(1)

                            Image(systemName: "chevron.down")
                                .font(.caption.weight(.bold))
                                .foregroundColor(AppColors.secondaryText(for: colorScheme).opacity(0.88))
                        }
                    }
                }
                .contentShape(Capsule())
                .padding(.horizontal, sessionChipHorizontalPadding)
                .padding(.vertical, sessionChipVerticalPadding)
                .frame(minHeight: SkydownLayout.minimumTouchTarget)
                .skydownCapsuleSurface(
                    colorScheme: colorScheme,
                    accent: sessionAccent
                )
                .buttonStyle(.plain)
                .skydownTactileAction()
                .accessibilityIdentifier("app.toolbar.session")
                .accessibilityLabel(AppLocalized.text(authManager.userSession != nil && onOpenProfile != nil
                    ? "profile.nav.title" : "settings.title", fallback: "Settings"))
                .accessibilityValue(displayName)

                if !usesOverflowMenu, authManager.userSession == nil, let onGuestSignIn {
                    Button(action: onGuestSignIn) {
                        Text(AppLocalized.text("auth.session.sign_in", fallback: "Sign in"))
                            .font(.inter(.caption).weight(.semibold))
                            .foregroundColor(AppColors.secondaryText(for: colorScheme).opacity(0.72))
                    }
                    .buttonStyle(.plain)
                    .frame(minWidth: SkydownLayout.minimumTouchTarget, minHeight: SkydownLayout.minimumTouchTarget)
                    .accessibilityIdentifier("app.toolbar.guest_sign_in")
                }
            }

            if usesOverflowMenu {
                Menu {
                    Button { showTour = true } label: {
                        Label(AppLocalized.text("app.tour.open", fallback: "Open app tour"), systemImage: "questionmark.circle")
                    }
                    // „Warenkorb“ nur, wenn die Tasche nicht direkt daneben steht (Premium-Audit 04.12.).
                    if !showsCartShortcut, let onOpenCart {
                        Button(action: onOpenCart) { Label(AppLocalized.text("home.command.cart", fallback: "Cart"), systemImage: "bag") }
                    }
                    if authManager.userSession != nil {
                        Button(action: onOpenProfile ?? onOpenSettings) {
                            Label(AppLocalized.text("profile.nav.title", fallback: "Profile"), systemImage: "person.crop.circle")
                        }
                    }
                    if authManager.userSession == nil, let onGuestSignIn {
                        Button(action: onGuestSignIn) {
                            Label(AppLocalized.text("auth.session.sign_in", fallback: "Sign in"), systemImage: "person.badge.plus")
                        }
                    }
                    Button(action: onOpenSettings) {
                        Label(AppLocalized.text("settings.title", fallback: "Settings"), systemImage: "gearshape.fill")
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.footnote.weight(.semibold))
                        .foregroundColor(AppColors.text(for: colorScheme))
                        .padding(8)
                        .frame(minWidth: SkydownLayout.minimumTouchTarget, minHeight: SkydownLayout.minimumTouchTarget)
                        .skydownToolbarIconSurface(
                            colorScheme: colorScheme,
                            accent: AppColors.accentMystic(for: colorScheme)
                        )
                }
                .frame(minWidth: SkydownLayout.minimumTouchTarget, minHeight: SkydownLayout.minimumTouchTarget)
                .contentShape(Rectangle())
                .accessibilityIdentifier("app.toolbar.more")
                .accessibilityLabel(AppLocalized.text("app.toolbar.more", fallback: "Account and more options"))
                .skydownTactileAction()
            } else if showsCartShortcut, let onOpenCart {
                SessionToolbarIconButton(
                    systemName: "bag.fill",
                    accessibilityID: "app.open_cart",
                    accent: AppColors.accentHighlight(for: colorScheme),
                    colorScheme: colorScheme,
                    badgeCount: cartViewModel.items.count,
                    action: onOpenCart
                )
                .accessibilityLabel(AppLocalized.text("home.command.cart", fallback: "Cart"))
            }

            if useMiniMode, showsCartShortcut, let onOpenCart {
                SessionToolbarIconButton(
                    systemName: "bag.fill", accessibilityID: "app.open_cart",
                    accent: AppColors.accentHighlight(for: colorScheme), colorScheme: colorScheme,
                    badgeCount: cartViewModel.items.count, action: onOpenCart
                )
                .accessibilityLabel(AppLocalized.text("home.command.cart", fallback: "Cart"))
            } else if !usesOverflowMenu {
                SessionToolbarIconButton(
                    systemName: "questionmark.circle", accessibilityID: "app.tour.global",
                    accent: AppColors.accentMystic(for: colorScheme), colorScheme: colorScheme,
                    action: { showTour = true }
                ).accessibilityLabel(AppLocalized.text("app.tour.open", fallback: "Open app tour"))
                SessionToolbarIconButton(
                    systemName: "gearshape.fill",
                    accessibilityID: "app.open_settings",
                    accent: AppColors.accentMystic(for: colorScheme),
                    colorScheme: colorScheme,
                    action: onOpenSettings
                )
                .accessibilityLabel(AppLocalized.text("settings.title", fallback: "Settings"))
            }
        }
        .sheet(isPresented: $showTour) { AppQuickStartView() }
    }

    private var profileFallbackAvatar: some View {
        ZStack {
            Circle()
                .fill(sessionAccent.opacity(0.16))
                .frame(width: 28, height: 28)

            Text(initials)
                .font(.inter(.caption).weight(.bold))
                .foregroundColor(sessionAccent)
        }
    }
}

private struct SessionToolbarIconButton: View {
    let systemName: String
    let accessibilityID: String
    let accent: Color
    let colorScheme: ColorScheme
    let badgeCount: Int?
    let action: () -> Void
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var badgePulse = false

    private var iconPadding: CGFloat {
        TopBarPreset.actionIconPadding(horizontalSizeClass: horizontalSizeClass)
    }

    init(
        systemName: String,
        accessibilityID: String,
        accent: Color,
        colorScheme: ColorScheme,
        badgeCount: Int? = nil,
        action: @escaping () -> Void
    ) {
        self.systemName = systemName
        self.accessibilityID = accessibilityID
        self.accent = accent
        self.colorScheme = colorScheme
        self.badgeCount = badgeCount
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.footnote.weight(.semibold))
                .foregroundColor(AppColors.text(for: colorScheme))
                .padding(iconPadding)
                .frame(minWidth: SkydownLayout.minimumTouchTarget, minHeight: SkydownLayout.minimumTouchTarget)
                .skydownToolbarIconSurface(
                    colorScheme: colorScheme,
                    accent: accent
                )
                .overlay(alignment: .topTrailing) {
                    if let badgeCount, badgeCount > 0 {
                        Text(badgeCount > 99 ? "99+" : "\(badgeCount)")
                            .font(.inter(.caption2).weight(.bold))
                            // Phase 4: der Zähler springt sichtbar, wenn sich der Warenkorb ändert.
                            .contentTransition(.numericText(value: Double(badgeCount)))
                            .foregroundColor(.white)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 1)
                            .background(
                                Capsule(style: .continuous)
                                    .fill(accent.opacity(0.95))
                            )
                            .offset(x: 3, y: -3)
                            .scaleEffect(badgePulse && !reduceMotion ? 1.25 : 1)
                    }
                }
        }
        .onChange(of: badgeCount ?? 0) { old, new in
            guard new > old, !reduceMotion else { return }
            withAnimation(.spring(response: 0.22, dampingFraction: 0.5)) { badgePulse = true } completion: {
                withAnimation(.spring(response: 0.34, dampingFraction: 0.7)) { badgePulse = false }
            }
        }
        .frame(minWidth: SkydownLayout.minimumTouchTarget, minHeight: SkydownLayout.minimumTouchTarget)
        .contentShape(Rectangle())
        .accessibilityIdentifier(accessibilityID)
        .accessibilityLabel(systemName == "bag.fill" ? "Warenkorb" : "Einstellungen")
        .accessibilityValue(badgeCount.map { "\($0) Artikel" } ?? "")
        .buttonStyle(.plain)
        .skydownTactileAction()
    }
}

private struct AIHubView: View {
    @ObservedObject private var guidedTour = GuidedToolsTour.shared
    let aiChatService: AIChatServicing
    let agentChatService: AgentChatServicing
    @ObservedObject private var featureFlags: FeatureFlagsService
    @Binding var showsWorkflowWorkspace: Bool
    @Binding var pendingAgentPrefillPrompt: String?
    @Binding var pendingCoWriterOpen: Bool
    let onExitImmersive: () -> Void
    let onOpenCart: () -> Void
    let onOpenLogin: () -> Void
    let onGuestSignIn: (() -> Void)?
    let onOpenProfile: () -> Void
    let onOpenSettings: () -> Void
    let onOpenAutomationSettings: () -> Void
    let onOpenHomeProductivityFromAgent: (AgentHomeProductivityTarget) -> Void
    @State private var mode: AIHubMode = .bot
    @StateObject private var membershipCoordinator = AIMembershipCoordinator()
    @State private var isAgentSurfaceReady = false
    /// Phase 9: der Agent fährt als Panel über dem einen Chat hoch (Owner-Entscheidung 03.12.).
    @State private var showsAgentPanel = false
    @State private var showsCoWriter = false
    @State private var showsMembershipToast = false
    @State private var membershipToastMessage = ""
    @State private var membershipToastStyle: ToastStyle = .info
    @State private var isEnablingAIConsent = false
    @State private var aiConsentErrorMessage: String?
    @Environment(\.accessibilityReduceMotion) private var accessibilityReduceMotion
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject private var aiSubscriptionStore: NativeAISubscriptionStore
    @EnvironmentObject private var authManager: AuthManager

    init(
        aiChatService: AIChatServicing,
        agentChatService: AgentChatServicing,
        featureFlags: FeatureFlagsService,
        showsWorkflowWorkspace: Binding<Bool>,
        pendingAgentPrefillPrompt: Binding<String?>,
        pendingCoWriterOpen: Binding<Bool>,
        onExitImmersive: @escaping () -> Void,
        onOpenCart: @escaping () -> Void,
        onOpenLogin: @escaping () -> Void,
        onGuestSignIn: (() -> Void)?,
        onOpenProfile: @escaping () -> Void,
        onOpenSettings: @escaping () -> Void,
        onOpenAutomationSettings: @escaping () -> Void,
        onOpenHomeProductivityFromAgent: @escaping (AgentHomeProductivityTarget) -> Void
    ) {
        self.aiChatService = aiChatService
        self.agentChatService = agentChatService
        self.onExitImmersive = onExitImmersive
        self.onOpenCart = onOpenCart
        self.onOpenLogin = onOpenLogin
        self.onGuestSignIn = onGuestSignIn
        self.onOpenProfile = onOpenProfile
        self.onOpenSettings = onOpenSettings
        self.onOpenAutomationSettings = onOpenAutomationSettings
        self.onOpenHomeProductivityFromAgent = onOpenHomeProductivityFromAgent
        _featureFlags = ObservedObject(wrappedValue: featureFlags)
        _showsWorkflowWorkspace = showsWorkflowWorkspace
        _pendingAgentPrefillPrompt = pendingAgentPrefillPrompt
        _pendingCoWriterOpen = pendingCoWriterOpen
    }

    private var motionState: String {
        if authManager.userSession == nil {
            return "login"
        }

        if !featureFlags.allowsAIAccess(for: authManager.userSession) {
            return "restricted"
        }

        if showsWorkflowWorkspace {
            return "workflow"
        }

        return "mode-\(mode.rawValue)"
    }

    private var membershipObservationKey: String {
        let session = authManager.userSession
        return [
            session?.id ?? "guest",
            session?.resolvedQuotaPlan.rawValue ?? UserQuotaPlan.free.rawValue,
            String(session?.resolvedAIHistoryRetentionDays ?? UserRole.user.defaultAIHistoryRetentionDays),
            session?.normalizedAISubscriptionProvider ?? "none",
            String(session?.aiAccessEnabled ?? false),
            String(session?.aiConsentGiven ?? false),
            mode.rawValue
        ].joined(separator: "|")
    }

    private var currentUserQuotaPlan: UserQuotaPlan? {
        authManager.userSession?.resolvedQuotaPlan
    }

    private var canEnableAIConsentFromHub: Bool {
        guard let user = authManager.userSession, !user.hasAIDataSharingConsent else { return false }
        guard featureFlags.isAIEnabled, featureFlags.aiAccessMode != .off else { return false }
        if featureFlags.aiAccessMode == .adminOnly {
            return user.hasStaffAccess
        }
        return true
    }

    private func activatePendingAgentPrefillIfNeeded(_ value: String?) {
        let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !trimmed.isEmpty else { return }
        guard authManager.userSession != nil,
              featureFlags.allowsAIAccess(for: authManager.userSession) else { return }
        withAnimation(
                SkydownMotion.preferredScreenTransition(accessibilityReduceMotion: accessibilityReduceMotion)
            ) {
            membershipCoordinator.closeMembership()
            showsWorkflowWorkspace = false
            isAgentSurfaceReady = false
            mode = .agent
        }
    }

    private func selectMode(_ newMode: AIHubMode) {
        withAnimation(
                SkydownMotion.preferredScreenTransition(accessibilityReduceMotion: accessibilityReduceMotion)
            ) {
            membershipCoordinator.closeMembership()
            showsWorkflowWorkspace = false
            if newMode == .agent, mode != .agent {
                isAgentSurfaceReady = false
            }
            mode = newMode
        }
    }

    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                let layout = SkydownResponsiveLayout(availableWidth: geometry.size.width)
                let contentWidth = min(
                    layout.contentMaxWidth,
                    max(geometry.size.width - (layout.horizontalPadding * 2), 0)
                )
                let aiLoginTitle = featureFlags.aiAccessMode == .adminOnly
                    ? AppLocalized.text("auth.ai.login.title_staff", fallback: "Staff access")
                    : AppLocalized.text("auth.ai.login.title", fallback: "Keep your AI momentum")
                let aiLoginMessage = featureFlags.aiAccessMode == .signedIn
                    ? AppLocalized.text("auth.ai.login.hint_signed_in", fallback: "Save workflows and return to the same thread without losing context.")
                    : featureFlags.aiAccessMessage(for: nil)

                VStack(spacing: SkydownLayout.stackSpacingPill) {
                    GuidedToolsCoach(showsEntry: authManager.userSession == nil
                        || !featureFlags.allowsAIAccess(for: authManager.userSession))
                    if authManager.userSession == nil {
                        // Abgemeldet: Karte im freien Raum zentriert statt leerer unterer Hälfte (Premium-Audit 04.12.).
                        Spacer(minLength: 0)
                        AIHubLoginCard(
                            colorScheme: colorScheme,
                            title: aiLoginTitle,
                            message: aiLoginMessage,
                            ctaTitle: AppLocalized.text("auth.continue_with_account", fallback: "Continue with account"),
                            onOpenLogin: onOpenLogin
                        )
                        .frame(maxWidth: .infinity)
                        Spacer(minLength: 0)
                        Spacer(minLength: 0)
                    } else if !featureFlags.allowsAIAccess(for: authManager.userSession) {
                        AIHubRestrictedCard(
                            colorScheme: colorScheme,
                            message: featureFlags.aiAccessMessage(for: authManager.userSession),
                            canEnableAIConsent: canEnableAIConsentFromHub,
                            isEnablingAIConsent: isEnablingAIConsent,
                            aiConsentErrorMessage: aiConsentErrorMessage,
                            onEnableAIConsent: {
                                Task { await enableAIConsentFromHub() }
                            },
                            onOpenSettings: onOpenSettings
                        )
                        .frame(maxWidth: .infinity)
                    } else {
                        // Phase 9: ein Chat – keine Modus-Leiste mehr; der Router im Composer wählt Text, Bild oder Agent.
                        // „KI-Zugang und Hinweise“ liegt im Hilfe-Menü des Chats (`AIAccessNoticeSheet`), nicht als Zeile darüber.
                        Group {
                            if guidedTour.step >= 0 {
                                GuidedToolsPractice().id(guidedTour.session)
                            } else if showsWorkflowWorkspace {
                                AIWorkflowWorkspaceCard(
                                    colorScheme: colorScheme,
                                    onOpenSettings: onOpenAutomationSettings
                                ) {
                                    withAnimation(
                SkydownMotion.preferredScreenTransition(accessibilityReduceMotion: accessibilityReduceMotion)
            ) {
                                        showsWorkflowWorkspace = false
                                    }
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            } else if mode == .bot {
                                AIView(
                                    aiChatService: aiChatService,
                                    featureFlags: featureFlags,
                                    membershipCoordinator: membershipCoordinator,
                                    showsNavigation: false,
                                    onAgentPrompt: { prompt in
                                        pendingAgentPrefillPrompt = prompt
                                        showsAgentPanel = true
                                    },
                                    onOpenWorkflows: {
                                        withAnimation(SkydownMotion.preferredScreenTransition(accessibilityReduceMotion: accessibilityReduceMotion)) {
                                            showsWorkflowWorkspace = true
                                        }
                                    },
                                    onOpenCoWriter: { showsCoWriter = true }
                                )
                            } else if isAgentSurfaceReady {
                                AIHubBackToChatButton(colorScheme: colorScheme) { selectMode(.bot) }
                                AgentView(
                                    agentChatService: agentChatService,
                                    featureFlags: featureFlags,
                                    membershipCoordinator: membershipCoordinator,
                                    prefilledPrompt: pendingAgentPrefillPrompt,
                                    onConsumePrefilledPrompt: { pendingAgentPrefillPrompt = nil },
                                    onOpenHomeProductivity: onOpenHomeProductivityFromAgent,
                                    showsNavigation: false
                                )
                            } else {
                                AIHubAgentWarmupView(colorScheme: colorScheme)
                                    .task(id: mode.rawValue) {
                                        guard mode == .agent else { return }
                                        await Task.yield()
                                        guard !Task.isCancelled else { return }
                                        isAgentSurfaceReady = true
                                    }
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                        // Nur Blende: der Tab-Eintritt bewegt schon seitlich; ein zweiter Schub wirkte doppelt.
                        .skydownSceneMotion(trigger: motionState, axis: .horizontal, travel: 0)
                    }
                }
                .frame(maxWidth: contentWidth, maxHeight: .infinity, alignment: .top)
                .padding(.horizontal, layout.horizontalPadding)
                .padding(.top, SkydownLayout.screenTopPadding * 0.5)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
            .background(SkydownScreenBackground(colorScheme: colorScheme, world: .intelligence))
            .fancyToast(
                isPresented: $showsMembershipToast,
                message: membershipToastMessage,
                style: membershipToastStyle
            )
            .navigationTitle(AppLocalized.text("nav.title.ai", fallback: "Skydown Godai"))
            .navigationBarTitleDisplayMode(.inline)
            .skydownNavigationChrome(colorScheme: colorScheme)
            .task(id: membershipObservationKey) {
                membershipCoordinator.cacheCurrentPlan(currentUserQuotaPlan)
                await aiSubscriptionStore.prepareStorefront(for: authManager.userSession)
            }
            .onAppear {
                activatePendingAgentPrefillIfNeeded(pendingAgentPrefillPrompt)
            }
            .sheet(
                isPresented: Binding(
                    get: { membershipCoordinator.isPresented },
                    set: { if !$0 { membershipCoordinator.closeMembership() } }
                )
            ) {
                membershipSheet
            }
            .onDisappear { GuidedToolsTour.shared.step = -1 }
            .onChange(of: guidedTour.step) { _, step in
                // Phase 9: die Tour übt den einen Chat – danach landet man wieder im Chat.
                if step >= 0 { mode = .bot; showsWorkflowWorkspace = false }
            }
            .onChange(of: authManager.userSession?.id) { _, userID in
                GuidedToolsTour.shared.step = -1
                if userID == nil {
                    membershipCoordinator.closeMembership()
                }
            }
            .sheet(isPresented: $showsCoWriter) {
                SongwritingCoWriterView { showsCoWriter = false }
                    .skydownSheet(.form)
            }
            .sheet(isPresented: $showsAgentPanel) {
                AIHubAgentPanel(colorScheme: colorScheme, onClose: { showsAgentPanel = false }) {
                    AgentView(
                        agentChatService: agentChatService,
                        featureFlags: featureFlags,
                        membershipCoordinator: membershipCoordinator,
                        prefilledPrompt: pendingAgentPrefillPrompt,
                        onConsumePrefilledPrompt: { pendingAgentPrefillPrompt = nil },
                        onOpenHomeProductivity: { target in
                            showsAgentPanel = false
                            onOpenHomeProductivityFromAgent(target)
                        },
                        showsNavigation: false
                    )
                }
                .skydownSheet(.form)
            }
            .onChange(of: showsWorkflowWorkspace) { _, isVisible in
                if isVisible {
                    membershipCoordinator.closeMembership()
                }
            }
            .onChange(of: featureFlags.allowsAIAccess(for: authManager.userSession)) { _, allowed in
                if !allowed {
                    membershipCoordinator.closeMembership()
                }
            }
            .onChange(of: pendingAgentPrefillPrompt) { _, newValue in
                activatePendingAgentPrefillIfNeeded(newValue)
            }
            .task(id: pendingCoWriterOpen) {
                guard pendingCoWriterOpen else { return }
                // Erst den Tab-Übergang ausklingen lassen, dann fährt der Co-Writer hoch: ein Schritt nach dem anderen.
                if !accessibilityReduceMotion { try? await Task.sleep(for: .milliseconds(320)) }
                guard !Task.isCancelled else { return }
                pendingCoWriterOpen = false
                guard featureFlags.allowsAIAccess(for: authManager.userSession) else { return }
                membershipCoordinator.closeMembership()
                showsWorkflowWorkspace = false
                showsCoWriter = true
            }
            .toolbar {
                if !SkydownPlatform.isDesktop {
                    ToolbarItem(placement: .topBarLeading) {
                        Button(action: onExitImmersive) {
                            Image(systemName: "chevron.backward")
                                .font(.body.weight(.semibold))
                                .frame(minWidth: SkydownLayout.minimumTouchTarget, minHeight: SkydownLayout.minimumTouchTarget)
                        }
                        .foregroundStyle(AppColors.text(for: colorScheme))
                        .accessibilityLabel(AppLocalized.text("common.back", fallback: "Zurück"))
                        .accessibilityIdentifier("ai.hub.exit")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    AppSessionToolbarActions(
                        onOpenCart: onOpenCart,
                        onOpenProfile: onOpenProfile,
                        onOpenSettings: onOpenSettings,
                        onGuestSignIn: onGuestSignIn,
                        showsCartShortcut: false
                    )
                }
            }
        }
    }

    @ViewBuilder
    private var membershipSheet: some View {
        if mode == .bot {
            AIMembershipSheet(
                colorScheme: colorScheme,
                isLoadingProducts: aiSubscriptionStore.isLoadingProducts,
                isSyncing: aiSubscriptionStore.isSyncing,
                activePurchasePlan: aiSubscriptionStore.activePurchasePlan,
                products: aiSubscriptionStore.products, selectedPeriod: aiSubscriptionStore.selectedPeriod, onSelectPeriod: aiSubscriptionStore.selectPeriod,
                productLoadError: aiSubscriptionStore.lastErrorMessage,
                onSelectPlan: { plan in
                    Task { await purchaseMembership(plan: plan) }
                },
                onRestore: {
                    Task { await restoreMembership() }
                },
                onManage: {
                    Task { await manageMembership() }
                }, onReload: { Task { await aiSubscriptionStore.reloadProducts() } },
                recoveryState: aiSubscriptionStore.recoveryState, onCheckPurchase: { Task { await aiSubscriptionStore.resumeOpenPurchases(manual: true) } }
            )
            .skydownSheet(.browse)
        } else {
            AgentMembershipSheet(
                colorScheme: colorScheme,
                isLoadingProducts: aiSubscriptionStore.isLoadingProducts,
                isSyncing: aiSubscriptionStore.isSyncing,
                activePurchasePlan: aiSubscriptionStore.activePurchasePlan,
                products: aiSubscriptionStore.products, selectedPeriod: aiSubscriptionStore.selectedPeriod, onSelectPeriod: aiSubscriptionStore.selectPeriod,
                productLoadError: aiSubscriptionStore.lastErrorMessage,
                onSelectPlan: { plan in
                    Task { await purchaseMembership(plan: plan) }
                },
                onRestore: {
                    Task { await restoreMembership() }
                },
                onManage: {
                    Task { await manageMembership() }
                }, onReload: { Task { await aiSubscriptionStore.reloadProducts() } },
                recoveryState: aiSubscriptionStore.recoveryState, onCheckPurchase: { Task { await aiSubscriptionStore.resumeOpenPurchases(manual: true) } }
            )
            .skydownSheet(.browse)
        }
    }

    private func purchaseMembership(plan: UserQuotaPlan) async {
        let origin = authManager.currentSessionIdentity
        membershipCoordinator.track("plan_selected", ["plan": plan.rawValue])
        membershipCoordinator.track("purchase_started", ["plan": plan.rawValue])
        if mode == .bot {
            membershipCoordinator.track("purchase_started_pipeline", ["surface": membershipCoordinator.surface])
        }
        MembershipAnalyticsTracker().track(
            "plan_selected",
            reason: membershipCoordinator.lastOpenReason.rawValue,
            plan: plan.rawValue,
            surface: membershipCoordinator.surface,
            currentPlan: membershipCoordinator.currentPlanCache.rawValue
        )
        MembershipAnalyticsTracker().track(
            "purchase_started",
            reason: membershipCoordinator.lastOpenReason.rawValue,
            plan: plan.rawValue,
            surface: membershipCoordinator.surface,
            currentPlan: membershipCoordinator.currentPlanCache.rawValue
        )

        do {
            let outcome = try await aiSubscriptionStore.purchase(plan: plan, accountRole: authManager.userSession?.resolvedRole.rawValue)
            guard origin == authManager.currentSessionIdentity else { return }
            switch outcome {
            case .success(let activatedPlan):
                membershipCoordinator.track("purchase_success", ["plan": plan.rawValue])
                MembershipAnalyticsTracker().track(
                    "purchase_success",
                    reason: membershipCoordinator.lastOpenReason.rawValue,
                    plan: plan.rawValue,
                    surface: membershipCoordinator.surface,
                    currentPlan: membershipCoordinator.currentPlanCache.rawValue
                )
                await membershipCoordinator.postPurchaseRefresh(plan: activatedPlan) {
                    _ = await authManager.refreshCurrentUser()
                }
                guard origin == authManager.currentSessionIdentity else { return }
                showMembershipToast(
                    mode == .bot
                        ? "Upgrade erfolgreich aktiviert."
                        : AppLocalized.text("membership.upgrade.success", fallback: "Upgrade activated successfully."),
                    style: .success
                )
            case .received(let status, let actualPlan):
                showMembershipToast(MembershipFlowPolicy.purchaseMessage(status: status, plan: actualPlan?.rawValue), style: .info)
            case .pending:
                showMembershipToast(
                    mode == .bot
                        ? "Kauf wartet auf App-Store-Freigabe."
                        : AppLocalized.text("membership.purchase.pending", fallback: "Purchase is pending App Store approval."),
                    style: .info
                )
            case .cancelled:
                membershipCoordinator.track("purchase_cancelled", ["plan": plan.rawValue])
                MembershipAnalyticsTracker().track(
                    "purchase_cancelled",
                    reason: membershipCoordinator.lastOpenReason.rawValue,
                    plan: plan.rawValue,
                    surface: membershipCoordinator.surface,
                    currentPlan: membershipCoordinator.currentPlanCache.rawValue
                )
                showMembershipToast(
                    mode == .bot
                        ? "Kauf abgebrochen."
                        : AppLocalized.text("membership.purchase.cancelled", fallback: "Purchase cancelled."),
                    style: .info
                )
            }
        } catch {
            guard origin == authManager.currentSessionIdentity else { return }
            showMembershipToast(
                mode == .bot
                    ? "Upgrade konnte nicht gestartet werden: \(error.localizedDescription)"
                    : "\(AppLocalized.text("membership.upgrade.failed", fallback: "Could not start upgrade")): \(error.localizedDescription)",
                style: .error
            )
        }
    }

    private func restoreMembership() async {
        let origin = authManager.currentSessionIdentity
        do {
            let shouldForceEmptySync = authManager.userSession?.normalizedAISubscriptionProvider == "app_store"
            let result = try await aiSubscriptionStore.restorePurchases(forceEmptySync: shouldForceEmptySync)
            guard origin == authManager.currentSessionIdentity else { return }
            await membershipCoordinator.restore {
                _ = await authManager.refreshCurrentUser()
            }
            guard origin == authManager.currentSessionIdentity else { return }
            showMembershipToast(
                MembershipFlowPolicy.restoreMessage(statuses: result.map { [$0.status] } ?? []),
                style: result.map { MembershipFlowPolicy.isActive($0.status) } == true ? .success : .info
            )
        } catch {
            guard origin == authManager.currentSessionIdentity else { return }
            showMembershipToast(
                mode == .bot
                    ? "Synchronisierung fehlgeschlagen: \(error.localizedDescription)"
                    : "\(AppLocalized.text("membership.restore.failed", fallback: "Sync failed")): \(error.localizedDescription)",
                style: .error
            )
        }
    }

    private func manageMembership() async {
        do {
            try await aiSubscriptionStore.manageSubscriptions()
        } catch {
            showMembershipToast(
                mode == .bot
                    ? "Abo-Verwaltung konnte nicht geöffnet werden."
                    : AppLocalized.text("membership.manage.failed", fallback: "Could not open subscription management."),
                style: .error
            )
        }
    }

    private func showMembershipToast(_ message: String, style: ToastStyle) {
        membershipToastMessage = message
        membershipToastStyle = style
        showsMembershipToast = true
    }

    private func enableAIConsentFromHub() async {
        guard !isEnablingAIConsent else { return }
        isEnablingAIConsent = true
        aiConsentErrorMessage = nil
        defer { isEnablingAIConsent = false }

        do {
            try await authManager.updateCurrentAIAccessEnabled(true)
            showMembershipToast(
                AppLocalized.text("ai.consent.enabled.toast", fallback: "AI data sharing enabled."),
                style: .success
            )
        } catch {
            aiConsentErrorMessage = error.localizedDescription
        }
    }
}

private struct AIHubAgentWarmupView: View {
    let colorScheme: ColorScheme

    var body: some View {
        VStack {
            Spacer(minLength: 56)
            SkydownPremiumCircularProgress(
                tint: AppColors.accentMystic(for: colorScheme),
                colorScheme: colorScheme,
                scale: 0.96
            )
                .accessibilityIdentifier("agent.surface.warmup")
            Spacer(minLength: 56)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
    }
}

private struct VideoHubTabView: View {
    let onOpenCart: () -> Void
    let onOpenProfile: () -> Void
    let onOpenSettings: () -> Void
    let onGuestSignIn: (() -> Void)?

    var body: some View {
        NavigationStack {
            VideoHubView()
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        AppSessionToolbarActions(
                            onOpenCart: onOpenCart,
                            onOpenProfile: onOpenProfile,
                            onOpenSettings: onOpenSettings,
                            onGuestSignIn: onGuestSignIn
                        )
                    }
                }
        }
    }
}

private struct AIHubLoginCard: View {
    let colorScheme: ColorScheme
    let title: String
    let message: String
    let ctaTitle: String
    let onOpenLogin: () -> Void

    var body: some View {
        // SKYDOWN Deep: the signed-out AI tab owns a full hero place instead of a filled card.
        SkydownWorldSectionHeader(colorScheme: colorScheme, section: "SKYDOWN", title: title,
                                  message: message, world: .intelligence) {
            HStack(spacing: SkydownLayout.stackSpacingPill) {
                AIHubBadge(text: AppLocalized.text("ai.hub.mode.core_ai", fallback: "Core AI"), color: AppColors.accent(for: colorScheme))
                AIHubBadge(text: AppLocalized.text("ai.hub.badge.agent", fallback: "Agent"), color: AppColors.accentMystic(for: colorScheme))
                AIHubBadge(text: AppLocalized.text("ai.hub.badge.visuals", fallback: "Visuals"), color: AppColors.accentHighlight(for: colorScheme))
            }

            SkydownBrandActionButton(
                title: ctaTitle,
                systemImage: "arrow.right.circle.fill",
                accent: AppColors.accent(for: colorScheme),
                colorScheme: colorScheme,
                font: .inter(.headline),
                cornerRadius: SkydownLayout.denseRadius,
                verticalPadding: 14,
                action: onOpenLogin
            )
        }
    }
}

private struct AIHubRestrictedCard: View {
    let colorScheme: ColorScheme
    let message: String
    let canEnableAIConsent: Bool
    let isEnablingAIConsent: Bool
    let aiConsentErrorMessage: String?
    let onEnableAIConsent: () -> Void
    let onOpenSettings: () -> Void

    var body: some View {
        SkydownWorldSectionHeader(colorScheme: colorScheme, section: "SKYDOWN",
                                  title: AppLocalized.text("ai.hub.restricted.title", fallback: "AI is currently disabled"),
                                  message: message, world: .intelligence) {

            if canEnableAIConsent {
                Text(AppLocalized.text(
                    "ai.consent.hub_disclosure",
                    fallback: "To use Bot, Visuals or Agent, allow Skydown to send your AI prompts, optional attachments, recent context, account ID, usage metadata and AI outputs to changing AI providers through the Skydown AI gateway (including Google Gemini, NVIDIA, Mistral, Groq, Cloudflare, OpenRouter, Zhipu). Nothing is sent until you allow this."
                ))
                .font(.inter(.footnote).weight(.semibold))
                .foregroundColor(AppColors.secondaryText(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)

                if let aiConsentErrorMessage,
                   !aiConsentErrorMessage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text(aiConsentErrorMessage)
                        .font(.inter(.footnote).weight(.semibold))
                        .foregroundColor(AppColors.error(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            HStack(spacing: SkydownLayout.stackSpacingPill) {
                AIHubBadge(text: AppLocalized.text("ai.hub.mode.core_ai", fallback: "Core AI"), color: AppColors.accent(for: colorScheme))
                AIHubBadge(text: AppLocalized.text("ai.hub.badge.agent", fallback: "Agent"), color: AppColors.accentHighlight(for: colorScheme))
                AIHubBadge(text: AppLocalized.text("ai.hub.badge.visuals", fallback: "Visuals"), color: AppColors.accentMystic(for: colorScheme))
            }

            if canEnableAIConsent {
                SkydownBrandActionButton(
                    title: AppLocalized.text("ai.consent.allow_button", fallback: "Allow AI data sharing"),
                    systemImage: "checkmark.shield.fill",
                    accent: AppColors.accentMystic(for: colorScheme),
                    colorScheme: colorScheme,
                    isLoading: isEnablingAIConsent,
                    font: .inter(.headline),
                    cornerRadius: SkydownLayout.denseRadius,
                    verticalPadding: 14,
                    action: onEnableAIConsent
                )
            }

            SkydownBrandActionButton(
                title: AppLocalized.text("ai.hub.open_settings", fallback: "Settings"),
                systemImage: "gearshape.fill",
                accent: AppColors.accent(for: colorScheme),
                colorScheme: colorScheme,
                role: .muted,
                font: .inter(.subheadline).weight(.semibold),
                cornerRadius: SkydownLayout.denseRadius,
                verticalPadding: 12,
                action: onOpenSettings
            )
        }
    }
}

private struct AIWorkflowWorkspaceCard: View {
    let colorScheme: ColorScheme
    let onOpenSettings: () -> Void
    let onClose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingRelaxed) {
            Text(AppLocalized.text("ai.hub.workflow.automation_studio", fallback: "Automation Studio"))
                .font(AppTypography.sectionTitle).skydownLineHeight(.display)
                .foregroundColor(AppColors.text(for: colorScheme))

            Text(AppLocalized.text("ai.hub.workflow.connect_description", fallback: "Connect agent, context, and actions so the next step stays clear."))
                .font(.inter(.body))
                .foregroundColor(AppColors.secondaryText(for: colorScheme))

            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
                AIWorkflowStepRow(
                    index: "01",
                    title: AppLocalized.text("ai.hub.workflow.step1.title", fallback: "Briefing"),
                    detail: AppLocalized.text("ai.hub.workflow.step1.detail", fallback: "The agent turns an idea into a clear plan."),
                    colorScheme: colorScheme
                )
                AIWorkflowStepRow(
                    index: "02",
                    title: AppLocalized.text("ai.hub.workflow.step2.title", fallback: "Action"),
                    detail: AppLocalized.text("ai.hub.workflow.step2.detail", fallback: "Optionally your automation service starts with user context."),
                    colorScheme: colorScheme
                )
                AIWorkflowStepRow(
                    index: "03",
                    title: AppLocalized.text("ai.hub.workflow.step3.title", fallback: "Return"),
                    detail: AppLocalized.text("ai.hub.workflow.step3.detail", fallback: "You stay in the app and can keep working immediately."),
                    colorScheme: colorScheme
                )
            }

            HStack(spacing: SkydownLayout.stackSpacingPill) {
                AIHubBadge(text: AppLocalized.text("ai.hub.workflow.badge.n8n", fallback: "n8n"), color: AppColors.accentHighlight(for: colorScheme))
                AIHubBadge(text: AppLocalized.text("ai.hub.badge.agent", fallback: "Agent"), color: AppColors.accent(for: colorScheme))
                AIHubBadge(text: AppLocalized.text("ai.hub.workflow.badge.context", fallback: "Context"), color: AppColors.accentMystic(for: colorScheme))
            }

            SkydownBrandActionButton(
                title: AppLocalized.text("ai.hub.workflow.setup", fallback: "Set up automation"),
                systemImage: "link.badge.plus",
                accent: AppColors.accentHighlight(for: colorScheme),
                colorScheme: colorScheme,
                font: .inter(.headline),
                cornerRadius: SkydownLayout.denseRadius,
                verticalPadding: 14,
                action: onOpenSettings
            )

            SkydownBrandActionButton(
                title: AppLocalized.text("ai.hub.workflow.back_to_ai", fallback: "Back to AI"),
                systemImage: "arrow.uturn.backward.circle.fill",
                accent: AppColors.accent(for: colorScheme),
                colorScheme: colorScheme,
                role: .muted,
                font: .inter(.headline),
                cornerRadius: SkydownLayout.denseRadius,
                verticalPadding: 14,
                action: onClose
            )
        }
        .padding(SkydownLayout.cardPadding)
        .background(AppColors.cardBackground(for: colorScheme))
        .overlay(
            RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius, style: .continuous)
                .stroke(AppColors.hairline(for: colorScheme), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius, style: .continuous))
    }
}

private struct AIWorkflowStepRow: View {
    let index: String
    let title: String
    let detail: String
    let colorScheme: ColorScheme

    var body: some View {
        HStack(alignment: .top, spacing: SkydownLayout.stackSpacingCompact) {
            Text(index)
                .font(.inter(.caption).weight(.bold))
                .foregroundColor(AppColors.accentHighlight(for: colorScheme))
                .frame(width: 38, height: 38)
                .background(
                    Circle()
                        .fill(AppColors.accentHighlight(for: colorScheme).opacity(0.12))
                )

            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingTick) {
                Text(title)
                    .font(.inter(.subheadline).weight(.bold))
                    .foregroundColor(AppColors.text(for: colorScheme))
                Text(detail)
                    .font(.inter(.caption))
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
            }
        }
    }
}

private struct AIHubBadge: View {
    let text: String
    let color: Color

    var body: some View {
        SkydownMetaLabel(text: text, tint: color)
    }
}

/// Baut einen Tab erst, wenn er zum ersten Mal sichtbar wird; danach bleibt er erhalten (Zustand, Scrollposition).
/// Vorher entstanden alle Welten beim Eintreten auf einmal (~1,3 s Main-Thread-Hänger, Premium-Audit 04.12.).
private struct DeferredView<Content: View>: View {
    private let content: () -> Content
    @State private var isActivated = false

    init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }

    var body: some View {
        if isActivated {
            content()
        } else {
            Color.clear.onAppear { isActivated = true }
        }
    }
}

private extension View {
    @ViewBuilder
    func skydownTabBadge(count: Int) -> some View {
        if count > 0 {
            badge(count)
        } else {
            self
        }
    }
}

#Preview {
    let services = AppServices()

    MainTabView()
        .environmentObject(services)
        .environmentObject(services.featureFlags)
        .environmentObject(services.authManager)
        .environmentObject(services.cartViewModel)
}
