import SwiftUI
import UIKit

struct AIView: View {
    @StateObject private var viewModel: AIChatViewModel
    @ObservedObject private var featureFlags: FeatureFlagsService
    @ObservedObject private var membershipCoordinator: AIMembershipCoordinator
    @EnvironmentObject private var authManager: AuthManager
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showingPromptComposer = false
    @State private var showingFAQ = false
    @State private var showingAccessNotice = false
    @State private var opensMembershipAfterNotice = false
    @State private var showingConversationSessions = false
    @State private var showingUsageDetails = false
    @State private var usageSheetSessionIdentity: UUID?
    @State private var pendingMembershipSessionIdentity: UUID?
    @State private var configuredUsageObservationKey: String?
    @State private var pendingDeleteContext: AIConversationActionContext?
    @State private var renameEditor = AIConversationRenameDraft()
    @State private var followsLatestMessage = true
    /// Seitenleiste mit Projekten und eigenen Assistenten (Owner 04.12.2026).
    @StateObject private var workspaceStore = AIWorkspaceStore()
    @State private var showingKnowledge = false
    @State private var showingSidebar = false
    @State private var workspaceEditor: AIWorkspaceEditorItem?
    private let showsNavigation: Bool
    /// Im KI-Hub setzt der Hub den Rand (20 pt); eigener Rand nur eigenständig – sonst doppelt (40–60 pt, Premium-Audit 04.12.).
    private var contentInset: CGFloat { showsNavigation ? SkydownLayout.screenHorizontalPadding : 0 }
    @State private var autoPresentedUpgradeHint = false
    @State private var promptComposerAwaitingResult = false
    @State private var promptComposerSession: AIConversationActionContext?
    @State private var pendingWelcomeStarter: String?
    /// Phase 9: ein Chat – Router-Vorschlag pro Entwurf; `.text` nach Antippen des Chips.
    @State private var intentOverride: AIChatIntent?
    private let allowsAgentRouting: Bool
    private let onAgentPrompt: ((String) -> Void)?
    private let onOpenWorkflows: (() -> Void)?
    private let onOpenCoWriter: (() -> Void)?

    init(
        aiChatService: AIChatServicing = FirebaseFunctionsAIChatService(),
        featureFlags: FeatureFlagsService,
        membershipCoordinator: AIMembershipCoordinator,
        showsNavigation: Bool = true,
        onAgentPrompt: ((String) -> Void)? = nil,
        onOpenWorkflows: (() -> Void)? = nil,
        onOpenCoWriter: (() -> Void)? = nil
    ) {
        self.showsNavigation = showsNavigation
        self.onAgentPrompt = onAgentPrompt
        self.onOpenWorkflows = onOpenWorkflows
        self.onOpenCoWriter = onOpenCoWriter
        self.allowsAgentRouting = onAgentPrompt != nil
        _viewModel = StateObject(
            wrappedValue: AIChatViewModel(service: aiChatService)
        )
        _featureFlags = ObservedObject(wrappedValue: featureFlags)
        _membershipCoordinator = ObservedObject(wrappedValue: membershipCoordinator)
    }

    /// Phase 9: erkannter Weg für den aktuellen Entwurf (Override gewinnt, leerer Entwurf = Text).
    private var routedIntent: AIChatIntent {
        intentOverride ?? AIIntentRouter.intent(for: viewModel.draft, allowsAgent: allowsAgentRouting)
    }

    /// Ein Composer, drei Wege: Text und Bild im selben Verlauf, Agent-Entwurf wird an den Agent übergeben
    /// (dort erst nach eigenem Senden ausgeführt – keine stille Aktion).
    private func sendRouted() {
        let intent = routedIntent
        intentOverride = nil
        switch intent {
        case .text:
            viewModel.sendTextFollowUp()
        case .image:
            viewModel.generateVisual(viewModel.draft)
        case .agent:
            let prompt = viewModel.draft
            viewModel.draft = ""
            onAgentPrompt?(prompt)
        }
    }

    var body: some View {
        Group {
            if showsNavigation {
                navigationContent
            } else {
                content
            }
        }
        .overlay { sidebarOverlay }
        .sheet(isPresented: $showingKnowledge) {
            AIKnowledgeView(store: workspaceStore, chatCount: viewModel.sessions.filter { $0.promptCount > 0 }.count,
                            onDeleteAllChats: { viewModel.deleteAllConversations() })
                .skydownSheet(.form)
        }
        .sheet(item: $workspaceEditor) { item in
            Group {
                if item.kind == .project {
                    AIWorkspaceProjectEditor(store: workspaceStore, existing: item.project, colorScheme: colorScheme)
                } else {
                    AIWorkspaceAssistantEditor(store: workspaceStore, existing: item.assistant, colorScheme: colorScheme)
                }
            }
            .skydownSheet(.form)
        }
        .sheet(isPresented: $showingFAQ) { AppFAQView() }
        .sheet(isPresented: $showingAccessNotice, onDismiss: {
            guard opensMembershipAfterNotice else { return }
            opensMembershipAfterNotice = false
            membershipCoordinator.openMembership(reason: .manual, surface: "ai_hub_manual")
        }) {
            AIAccessNoticeSheet(colorScheme: colorScheme) {
                opensMembershipAfterNotice = true
                showingAccessNotice = false
            }
        }
        .sheet(isPresented: $showingUsageDetails, onDismiss: {
            let requestedIdentity = pendingMembershipSessionIdentity
            let presentedIdentity = usageSheetSessionIdentity
            pendingMembershipSessionIdentity = nil
            usageSheetSessionIdentity = nil
            if let requestedIdentity, requestedIdentity == presentedIdentity,
               requestedIdentity == authManager.currentSessionIdentity {
                membershipCoordinator.openMembership(reason: .manual, surface: "ai_usage_details")
            }
        }) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(AppLocalized.text("ai.workspace.usage_details", fallback: "Tarif & Nutzung"))
                        .font(.inter(.title2).weight(.semibold)).accessibilityAddTraits(.isHeader)
                    if usageSheetSessionIdentity == authManager.currentSessionIdentity, let usage = currentRevenueUsage {
                        AIRevenueUsageCard(usage: usage, colorScheme: colorScheme)
                    }
                    Button(AppLocalized.text("membership.open_store", fallback: "View AI memberships")) {
                        guard usageSheetSessionIdentity == authManager.currentSessionIdentity,
                              configuredUsageObservationKey == sessionObservationKey else {
                            showingUsageDetails = false
                            return
                        }
                        pendingMembershipSessionIdentity = authManager.currentSessionIdentity
                        showingUsageDetails = false
                    }
                    .frame(minHeight: 44)
                }.padding(20)
            }
            .skydownSheet(.browse)
        }
        .modifier(PromptStarterConfirmation(candidate: $pendingWelcomeStarter,
            draft: Binding(get: { viewModel.draft }, set: { text in
                viewModel.composerMode = .text
                viewModel.textMode = .general
                viewModel.draft = text
            }), canReplace: !viewModel.phase.isBusy))
        .sheet(isPresented: $showingPromptComposer, onDismiss: { promptComposerSession = nil }) {
            promptComposerSheet
        }
        .sheet(isPresented: $showingConversationSessions) {
            AIConversationSessionsSheet(
                history: viewModel.historyWindow,
                contextKey: "bot.\(authManager.currentSessionIdentity.uuidString)",
                title: AppLocalized.text("ai.sessions.list_title", fallback: "Chats"),
                accent: AppColors.accent(for: colorScheme),
                colorScheme: colorScheme,
                sessions: viewModel.sessions,
                activeSessionID: viewModel.activeSessionID,
                isBusy: viewModel.isHistoryActionBusy,
                renameState: viewModel.titleStore.state,
                renameEditorSnapshot: currentRenameEditor,
                renameDraft: Binding(get: { currentRenameEditor.text }, set: { renameEditor = currentRenameEditor.editing($0) }),
                onSelectSession: { sessionID in
                    if viewModel.openConversation(sessionID) { showingConversationSessions = false }
                },
                onRenameActiveSession: renameActiveConversation,
                onDeleteActiveSession: { },
                onDeleteSession: { viewModel.deleteConversation($0) },
                onDeleteAllSessions: { viewModel.deleteAllConversations() }
            )
            .skydownSheet(.browse)
        }
        .confirmationDialog(
            AppLocalized.text("ai.sessions.delete_all.title", fallback: "Delete all chats?"),
            isPresented: Binding(get: { pendingDeleteContext != nil }, set: { if !$0 { pendingDeleteContext = nil } }),
            titleVisibility: .visible,
            presenting: pendingDeleteContext
        ) { target in
            // Im „…“-Menü steht „Alle Chats löschen“ (Owner 04.12.); einzelne Chats löscht man im Verlauf.
            Button(AppLocalized.text("agent.delete_chat.confirm", fallback: "Delete"), role: .destructive) {
                if target.allows(current: historyActionContext, busy: viewModel.isHistoryActionBusy), viewModel.deleteAllConversations() {
                    showingConversationSessions = false
                }
                pendingDeleteContext = nil
            }
            .disabled(!target.allows(current: historyActionContext, busy: viewModel.isHistoryActionBusy))
            Button(AppLocalized.text("common.cancel", fallback: "Cancel"), role: .cancel) { }
        } message: { _ in
            Text(AppLocalized.text("ai.sessions.delete_all.message",
                fallback: "All chats will be deleted on all your devices. This cannot be undone."))
        }
        .task(id: sessionObservationKey) {
            let store = workspaceStore
            viewModel.workspaceSelectionProvider = { [weak store] sessionID in store?.selection(for: sessionID) }
            workspaceStore.configure(userID: authManager.userSession?.id)
            viewModel.configureUser(user: authManager.userSession)
            viewModel.bindTitleEpoch(authManager.currentSessionIdentity.uuidString)
            configuredUsageObservationKey = sessionObservationKey
        }
        .onChange(of: authManager.userSession?.id) { _, _ in
            pendingWelcomeStarter = nil; renameEditor = .init()
            showingSidebar = false; workspaceEditor = nil
            showingPromptComposer = false; showingConversationSessions = false
            pendingDeleteContext = nil; promptComposerAwaitingResult = false
        }
        .onChange(of: authManager.currentSessionIdentity) { _, _ in
            viewModel.bindTitleEpoch(authManager.currentSessionIdentity.uuidString)
            configuredUsageObservationKey = nil
            showingUsageDetails = false
            usageSheetSessionIdentity = nil
            pendingMembershipSessionIdentity = nil
            autoPresentedUpgradeHint = false
            promptComposerSession = nil; promptComposerAwaitingResult = false; showingPromptComposer = false
            pendingDeleteContext = nil
            showingConversationSessions = false; renameEditor = .init()
        }
        .onChange(of: viewModel.revenueUsage?.warningLevel) { _, level in
            handleCriticalUsageWarning(level)
        }
        .onChange(of: viewModel.phase) { _, phase in
            updatePromptComposerPhase(phase)
        }
        .onAppear {
            renameEditor = currentRenameEditor
        }
        .onChange(of: viewModel.activeSessionID) { _, _ in
            pendingDeleteContext = nil
            renameEditor = currentRenameEditor
            followsLatestMessage = true
        }
        .onChange(of: viewModel.activeSessionTitle) { _, _ in
            renameEditor = currentRenameEditor
        }
    }

    private var promptComposerSheet: some View {
        let context = historyActionContext
        let continuesConversation = promptComposerSession == context
        return AIPromptComposerSheet(
            colorScheme: colorScheme,
            draft: $viewModel.draft,
            composerMode: $viewModel.composerMode,
            textMode: $viewModel.textMode,
            selectedLevel: $viewModel.selectedLevel,
            interactionPhase: viewModel.phase,
            continuesConversation: continuesConversation,
            quickPrompts: viewModel.quickPrompts,
            visualPrompts: viewModel.visualPrompts,
            personaStore: viewModel.personaStore,
            onDismiss: dismissPromptComposer,
            onSend: { submitPromptComposer(context: context, continuesConversation: continuesConversation) },
            onStop: {
                guard context == historyActionContext else { return }
                viewModel.stopResponse()
                dismissPromptComposer()
            }
        )
        .skydownSheet(.form)
    }

    private func submitPromptComposer(context: AIConversationActionContext, continuesConversation: Bool) {
        guard context == historyActionContext else { return }
        let didStart = viewModel.submitComposerDraft(inNewConversation: !continuesConversation)
        promptComposerAwaitingResult = didStart && viewModel.phase.isBusy
        if promptComposerAwaitingResult { promptComposerSession = historyActionContext }
        if didStart, viewModel.phase.presentsCompletedAnswer { dismissPromptComposer() }
    }

    private func updatePromptComposerPhase(_ phase: BotInteractionPhase) {
        guard promptComposerAwaitingResult, !phase.isBusy, phase != .idle, phase != .typing else { return }
        promptComposerAwaitingResult = false
        if phase.presentsCompletedAnswer { dismissPromptComposer() }
    }

    private func dismissPromptComposer() {
        promptComposerAwaitingResult = false
        showingPromptComposer = false
    }

    @ViewBuilder private var sidebarOverlay: some View {
        if showingSidebar {
            AIWorkspaceDrawer(isPresented: $showingSidebar) {
                AIWorkspaceSidebar(store: workspaceStore, sessions: viewModel.sessions,
                    activeSessionID: viewModel.activeSessionID, isBusy: viewModel.isHistoryActionBusy,
                    colorScheme: colorScheme,
                    onNewChat: startWorkspaceChat,
                    onOpenSession: { _ = viewModel.openConversation($0) },
                    onDeleteSession: { _ = viewModel.deleteConversation($0) },
                    onOpenCoWriter: onOpenCoWriter,
                    onEditProject: { workspaceEditor = .init(kind: .project, project: $0) },
                    onEditAssistant: { workspaceEditor = .init(kind: .assistant, assistant: $0) },
                    onOpenKnowledge: { showingKnowledge = true },
                    onClose: { withAnimation(.snappy) { showingSidebar = false } })
            }
        }
    }

    /// Neuer Chat, optional in einem Projekt oder mit einem eigenen Assistenten.
    private func startWorkspaceChat(projectID: String?, assistantID: String?) {
        viewModel.startNewConversation()
        if let sessionID = viewModel.activeSessionID {
            workspaceStore.attachNewSession(sessionID, projectID: projectID, assistantID: assistantID)
        }
    }

    private var historyActionContext: AIConversationActionContext {
        .init(epoch: authManager.currentSessionIdentity.uuidString, sessionID: viewModel.activeSessionID?.uuidString)
    }
    private var currentRenameEditor: AIConversationRenameDraft {
        renameEditor.synchronizing(context: historyActionContext, title: viewModel.activeSessionTitle)
    }
    private func renameActiveConversation(_ editor: AIConversationRenameDraft) async -> Bool {
        let userID = authManager.userSession?.id
        guard configuredUsageObservationKey == sessionObservationKey,
              let context = editor.context, context.allows(current: historyActionContext, busy: viewModel.isHistoryActionBusy),
              let sessionID = context.sessionID.flatMap(UUID.init(uuidString:)),
              !Task.isCancelled else { return false }
        let result = await viewModel.renameActiveConversation(editor.text,
            expectedTitle: editor.sourceTitle, expectedSessionID: sessionID, epoch: context.epoch)
        guard !Task.isCancelled, context == historyActionContext,
              userID == authManager.userSession?.id,
              configuredUsageObservationKey == sessionObservationKey,
              case .confirmed(let receipt) = result else { return false }
        let latest = currentRenameEditor
        guard latest.editRevision == editor.editRevision, latest.text == editor.text else { return false }
        renameEditor = latest.acceptingLocalTitle(receipt.title, submitted: editor.text,
            context: context, submittedRevision: editor.editRevision)
        return true
    }
    private func requestConversationDeletion() {
        let target = historyActionContext
        if target.allows(current: historyActionContext, busy: viewModel.isHistoryActionBusy) { pendingDeleteContext = target }
    }

    private func handleCriticalUsageWarning(_ level: String?) {
        guard configuredUsageObservationKey == sessionObservationKey else { return }
        guard !autoPresentedUpgradeHint else { return }
        guard level == "critical" else { return }
        autoPresentedUpgradeHint = true
        membershipCoordinator.openMembership(reason: .criticalUsage, surface: "ai_chat")
    }

    private var sessionObservationKey: String {
        let session = authManager.userSession
        return [
            authManager.currentSessionIdentity.uuidString,
            session?.id ?? "guest",
            session?.resolvedQuotaPlan.rawValue ?? UserQuotaPlan.free.rawValue,
            String(session?.resolvedAIHistoryRetentionDays ?? UserRole.user.defaultAIHistoryRetentionDays),
            session?.normalizedAISubscriptionProvider ?? "none",
            String(session?.aiAccessEnabled ?? false)
        ].joined(separator: "|")
    }

    private var currentRevenueUsage: AIChatViewModel.RevenueUsageState? {
        configuredUsageObservationKey == sessionObservationKey ? viewModel.revenueUsage : nil
    }

    private var content: some View {
        let activeSessionSummary = viewModel.sessions.first { $0.id == viewModel.activeSessionID }
        let activeSessionSubtitle = {
            if let activeSessionSummary {
                if !activeSessionSummary.preview.isEmpty {
                    return activeSessionSummary.preview
                }
                return activeSessionSummary.promptCount == 0 ? "Noch leer" : "\(activeSessionSummary.promptCount) Anfragen"
            }
            return "Noch leer"
        }()
        let pinnedSessionStrip = AIConversationSessionStrip(
            title: viewModel.activeSessionTitle,
            subtitle: activeSessionSubtitle,
            accent: AppColors.accent(for: colorScheme),
            colorScheme: colorScheme,
            isBusy: viewModel.isHistoryActionBusy,
            canDelete: viewModel.activeSessionID != nil,
            showsManagementActions: false,
            compact: true,
            onOpenSessions: { showingConversationSessions = true },
            onRefreshChat: viewModel.refreshActiveConversation,
            onDeleteChat: requestConversationDeletion
        )

        return ZStack(alignment: .bottom) {
            VStack(spacing: SkydownLayout.stackSpacingNone) {
                if featureFlags.isAIEnabled {
                    HStack(spacing: 8) {
                        Button { withAnimation(.snappy) { showingSidebar = true } } label: {
                            Image(systemName: "sidebar.left").frame(minWidth: 44, minHeight: 44)
                        }
                        .disabled(viewModel.isHistoryActionBusy)
                        .skydownTactileAction()
                        .accessibilityLabel(AppLocalized.text("ai.sidebar.open", fallback: "Seitenleiste"))
                        .accessibilityIdentifier("ai.sidebar.open")
                        pinnedSessionStrip.id(sessionObservationKey)
                        // Wie ChatGPT/Claude/Gemini (Owner 04.12.): Umschalter, „Neuer Chat“ und genau ein „…“-Menü
                        // statt zwei Menüs, Hilfe- und Nutzungssymbol nebeneinander.
                        Button { startWorkspaceChat(projectID: nil, assistantID: nil) } label: {
                            Image(systemName: "square.and.pencil").frame(minWidth: 44, minHeight: 44)
                        }
                        .disabled(viewModel.isHistoryActionBusy ||
                                  (viewModel.messages.isEmpty && workspaceStore.assignment(for: viewModel.activeSessionID) == nil))
                        .skydownTactileAction()
                        .accessibilityLabel(AppLocalized.text("ai.sessions.new", fallback: "Neuer Chat"))
                        .accessibilityIdentifier("ai.chat.new")
                        Menu {
                            Button(AppLocalized.text("ai.sessions.a11y.refresh", fallback: "Refresh chat"), systemImage: "arrow.clockwise",
                                   action: viewModel.refreshActiveConversation)
                            Button(AppLocalized.text("ai.sessions.delete_all", fallback: "Delete all chats"), systemImage: "trash", role: .destructive,
                                   action: requestConversationDeletion)
                                .disabled(viewModel.activeSessionID == nil || viewModel.sessions.allSatisfy {
                                    $0.promptCount == 0 && $0.preview.isEmpty })
                            Divider()
                            Button {
                                usageSheetSessionIdentity = authManager.currentSessionIdentity
                                showingUsageDetails = true
                            } label: {
                                Label(AppLocalized.text("ai.workspace.usage_details", fallback: "Tarif & Nutzung"), systemImage: "gauge.with.dots.needle.50percent")
                            }
                            .accessibilityIdentifier("ai.usage.details")
                            Button { showingFAQ = true } label: {
                                Label(AppLocalized.text("ai.workspace.help", fallback: "App help"), systemImage: "questionmark.circle")
                            }
                            Button { GuidedToolsTour.shared.start() } label: {
                                Label(AppLocalized.text("ai.ai.practice_the_ai_chat", fallback: "Den KI-Chat üben"), systemImage: "graduationcap")
                            }
                            .accessibilityIdentifier("tour.start")
                            Button { showingAccessNotice = true } label: {
                                Label(AppLocalized.text("ai.hub.access_details", fallback: "KI-Zugang und Hinweise"), systemImage: "info.circle")
                            }
                        } label: {
                            Image(systemName: "ellipsis").font(.body.weight(.semibold)).frame(minWidth: 44, minHeight: 44)
                        }
                        .disabled(viewModel.isHistoryActionBusy)
                        .skydownTactileAction()
                        .accessibilityLabel(AppLocalized.text("ai.workspace.actions", fallback: "Chat options"))
                    }
                        .padding(.horizontal, contentInset)
                        .padding(.top, showsNavigation ? 12 : 8)
                        .padding(.bottom, 10)
                        .zIndex(2)

                    AIHistoryLoadingControls(history: viewModel.historyWindow, colorScheme: colorScheme,
                                             isBusy: viewModel.phase.isBusy, thread: true)
                        .padding(.horizontal, contentInset)

                    if viewModel.messages.isEmpty {
                        ScrollView {
                            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
                                let chatProject = workspaceStore.project(for: viewModel.activeSessionID)
                                let chatAssistant = workspaceStore.assistant(for: viewModel.activeSessionID)
                                if chatProject != nil || chatAssistant != nil {
                                    AIWorkspaceChatBanner(project: chatProject, assistant: chatAssistant,
                                                          colorScheme: colorScheme) { starter in
                                        guard !viewModel.phase.isBusy else { return }
                                        viewModel.composerMode = .text
                                        viewModel.textMode = .general
                                        viewModel.draft = starter
                                    }
                                }
                                AIWelcomePanel(colorScheme: colorScheme, allowsAgent: allowsAgentRouting,
                                    onOpenWorkflows: onOpenWorkflows, onOpenCoWriter: onOpenCoWriter) { prompt in
                                    guard !viewModel.phase.isBusy else { return }
                                    if viewModel.draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                        viewModel.composerMode = .text
                                        viewModel.textMode = .general
                                        viewModel.draft = prompt
                                    } else { pendingWelcomeStarter = prompt }
                                }
                                if !showingPromptComposer {
                                    AIRequestStatusCard(phase: viewModel.phase, colorScheme: colorScheme)
                                }
                            }
                            .frame(maxWidth: 680)
                            .padding(.horizontal, contentInset)
                            .padding(.vertical, 20)
                            .frame(maxWidth: .infinity)
                        }
                        .scrollIndicators(.hidden)
                        .accessibilityIdentifier("ai.welcome.scroll")
                    } else {
                        ScrollViewReader { proxy in
                            let scrollToken = viewModel.messages.last.map { message in
                                "\(message.id.uuidString)-\(message.isStreaming)-\(message.text.count)-\(message.imageData?.count ?? 0)"
                            } ?? "chat-empty"

                            ScrollView {
                                LazyVStack(alignment: .leading, spacing: 6) {
                                    ForEach(viewModel.messages) { message in
                                        AIMessageBubble(
                                            message: message,
                                            colorScheme: colorScheme,
                                            tier: viewModel.godaiTier
                                        )
                                        .id(message.id)
                                        // New turns rise in softly instead of popping into place.
                                        .transition(reduceMotion ? .opacity : .opacity.combined(with: .offset(y: 10)))
                                    }

                                    if !showingPromptComposer {
                                        AIRequestStatusCard(phase: viewModel.phase, colorScheme: colorScheme)
                                            .id("ai-request-feedback")
                                    }
                                    Color.clear
                                        .frame(height: 4)
                                        .id("chat-end")
                                }
                                .padding(.horizontal, contentInset)
                                .padding(.top, 10)
                                .padding(.bottom, 10)
                                .animation(reduceMotion ? nil : .spring(response: 0.42, dampingFraction: 0.86), value: viewModel.messages.count)
                            }
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            // Soft edges: the conversation fades under header and composer instead of hard-cutting.
                            .mask(LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.035),
                                .init(color: .black, location: 0.965), .init(color: .clear, location: 1)], startPoint: .top, endPoint: .bottom))
                            .scrollIndicators(.hidden)
                            .scrollDismissesKeyboard(.interactively)
                            .onScrollGeometryChange(for: Bool.self) { geometry in
                                geometry.contentSize.height - geometry.visibleRect.maxY < 120
                            } action: { _, nearBottom in
                                followsLatestMessage = nearBottom
                            }
                            .overlay(alignment: .bottomTrailing) {
                                if !followsLatestMessage {
                                    Button {
                                        followsLatestMessage = true
                                        proxy.scrollTo("chat-end", anchor: .bottom)
                                    } label: {
                                        Label(AppLocalized.text("ai.chat.latest", fallback: "Latest message"), systemImage: "arrow.down")
                                            .font(.inter(.subheadline).weight(.semibold))
                                            .padding(12).skydownGlass(in: Capsule())
                                    }
                                    .padding()
                                }
                            }
                            .onAppear {
                                DispatchQueue.main.async {
                                    if reduceMotion {
                                        var transaction = Transaction()
                                        transaction.disablesAnimations = true
                                        withTransaction(transaction) {
                                            proxy.scrollTo("chat-end", anchor: .bottom)
                                        }
                                    } else {
                                        proxy.scrollTo("chat-end", anchor: .bottom)
                                    }
                                }
                            }
                            .onChange(of: scrollToken) { _, _ in
                                // Sending appends the user turn and its assistant placeholder together.
                                if viewModel.phase == .sending, let last = viewModel.messages.last,
                                   last.isStreaming, last.text.isEmpty {
                                    followsLatestMessage = true
                                }
                                guard followsLatestMessage else { return }
                                // Premium-Audit 04.12.: Während des Streamens ohne Animation folgen – sonst stapeln sich
                                // 0,25-s-Animationen pro Textstück und der Chat ruckelt.
                                let streaming = viewModel.messages.last?.isStreaming == true
                                DispatchQueue.main.async {
                                    if reduceMotion || streaming {
                                        var transaction = Transaction()
                                        transaction.disablesAnimations = true
                                        withTransaction(transaction) {
                                            proxy.scrollTo("chat-end", anchor: .bottom)
                                        }
                                    } else {
                                        withAnimation(.easeOut(duration: 0.25)) {
                                            proxy.scrollTo("chat-end", anchor: .bottom)
                                        }
                                    }
                                }
                            }
                        }
                    }
                } else {
                    VStack {
                        Spacer(minLength: 24)
                        AIDisabledCard(colorScheme: colorScheme)
                            .padding(.horizontal, SkydownLayout.screenHorizontalPadding)
                        Button(AppLocalized.text("ai.workspace.help", fallback: "App help")) { showingFAQ = true }
                            .frame(minHeight: 44)
                        Spacer()
                    }
                }
            }
            .safeAreaInset(edge: .bottom, spacing: SkydownLayout.stackSpacingNone) {
            if featureFlags.isAIEnabled {
                VStack(alignment: .trailing, spacing: SkydownLayout.stackSpacingCompact) {
                    if let usage = currentRevenueUsage {
                        AIQuotaExceptionNotice(usage: usage, colorScheme: colorScheme)
                    }
                    AIInlineNotice(
                        isPresented: $viewModel.showToast,
                        message: viewModel.toastMessage,
                        style: viewModel.toastStyle,
                        colorScheme: colorScheme
                    )

                    if routedIntent == .image, AIPersonaSelectionStore.isAvailable {
                        AIPersonaInlineBar(store: viewModel.personaStore, draft: viewModel.draft, colorScheme: colorScheme)
                            .frame(maxWidth: 680, alignment: .leading)
                    }
                    if routedIntent != .text {
                        AIIntentChip(intent: routedIntent, colorScheme: colorScheme) { intentOverride = .text }
                            .frame(maxWidth: 680, alignment: .leading)
                    }
                    Group {
                        AIThreadFollowUpBar(
                            colorScheme: colorScheme,
                            draft: $viewModel.draft,
                            isWorking: viewModel.phase.isBusy,
                            onSend: sendRouted,
                            onStop: viewModel.stopResponse,
                            onOpenFullComposer: { showingPromptComposer = true },
                            canSend: { viewModel.isCurrentTextFollowUpSendable }
                        )
                        .frame(maxWidth: 680)
                        if let usage = currentRevenueUsage {
                            Button {
                                usageSheetSessionIdentity = authManager.currentSessionIdentity
                                showingUsageDetails = true
                            } label: {
                                HStack(spacing: 8) {
                                    if let fraction = AIUsageQuota.remainingFraction(remaining: usage.remaining, limit: usage.limit, unit: usage.unit) {
                                        AIUsageRing(fraction: fraction, warningLevel: usage.warningLevel, colorScheme: colorScheme)
                                    }
                                    Text(AIUsageQuota.summary(remaining: usage.remaining, limit: usage.limit,
                                        unit: usage.unit, period: usage.period,
                                        legacyWord: AppLocalized.text("ai.membership.available", fallback: "available")))
                                        .monospacedDigit()
                                    if let percent = AIUsageQuota.remainingPercent(remaining: usage.remaining, limit: usage.limit, unit: usage.unit) {
                                        Text("· \(percent) %").monospacedDigit()
                                    }
                                }
                                .font(.inter(.caption))
                                .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                                .lineLimit(1).minimumScaleFactor(0.8)
                                .frame(minHeight: 44)
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("ai.usage.inline")
                        }
                        AIPrivacyHintLine(draft: viewModel.draft, colorScheme: colorScheme)
                            .frame(maxWidth: 680)
                            .padding(.top, -4)
                    }

                }
                .padding(.horizontal, contentInset)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity)
                // Content fades out under the composer instead of running visibly through it (no hard edge).
                .background {
                    LinearGradient(stops: [.init(color: AppColors.primaryBackground(for: colorScheme).opacity(0), location: 0),
                                           .init(color: AppColors.primaryBackground(for: colorScheme).opacity(0.96), location: 0.32),
                                           .init(color: AppColors.primaryBackground(for: colorScheme), location: 1)],
                                   startPoint: .top, endPoint: .bottom)
                        .padding(.top, -28).padding(.horizontal, -SkydownLayout.screenHorizontalPadding)
                        .ignoresSafeArea(edges: .bottom).allowsHitTesting(false)
                }
            }
            }
        }
        .skydownDismissKeyboardOnTap()
        // „Fertig“-Leiste kommt einmal von der Wurzel (MainTabView/App) – eine eigene hier erschien doppelt.
        .animation(reduceMotion ? nil : .spring(response: 0.32, dampingFraction: 0.82), value: routedIntent)
        .onChange(of: viewModel.draft.isEmpty) { _, isEmpty in if isEmpty { intentOverride = nil } }
        .background(backgroundWorld.ignoresSafeArea())
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    @ViewBuilder private var backgroundWorld: some View {
        if showsNavigation {
            SkydownScreenBackground(colorScheme: colorScheme, world: .intelligence)
        } else {
            Color.clear
        }
    }

}

private extension AIView {
    var navigationContent: some View {
        NavigationStack {
            content
                .navigationTitle(AppLocalized.text("ai.bot.nav.title", fallback: "Bot"))
                .skydownNavigationChrome(colorScheme: colorScheme)
        }
    }
}

private struct AIWelcomePanel: View {
    let colorScheme: ColorScheme
    /// Phase 9: der Start zeigt alles, was der eine Chat kann – Text, Bild, Agent, Workflows.
    var allowsAgent = false
    var onOpenWorkflows: (() -> Void)? = nil
    /// Rap-Co-Writer (04.12.): sichtbar über den Ideen, nicht in der Klappe versteckt.
    var onOpenCoWriter: (() -> Void)? = nil
    let onSelect: (String) -> Void

    /// Ein Startvorschlag: kurzer Chip-Titel, der Entwurf, den er einsetzt.
    private struct Starter: Identifiable {
        let key: String, fallback: String, promptKey: String, prompt: String, icon: String
        var id: String { key }
    }

    private var starters: [Starter] {
        var items = [
            Starter(key: "ai.welcome.copy", fallback: "Text verfeinern", promptKey: "ai.welcome.copy.prompt", prompt: "Hilf mir, einen Text klarer und markentauglich zu formulieren. Frage zuerst nach meinem Entwurf und der Zielgruppe.", icon: "pencil.line"),
            Starter(key: "ai.welcome.release", fallback: "Release planen", promptKey: "ai.welcome.release.prompt", prompt: "Hilf mir, einen Musikrelease zu planen. Frage zuerst nach dem Datum, meinem Ziel und vorhandenen Assets.", icon: "music.note"),
            Starter(key: "ai.welcome.video", fallback: "Video-Idee", promptKey: "ai.welcome.video.prompt", prompt: "Hilf mir, eine Videoidee mit starkem Einstieg zu entwickeln. Frage zuerst nach Format, Thema und Zielgruppe.", icon: "play.rectangle"),
            Starter(key: "ai.welcome.image", fallback: "Bild erstellen", promptKey: "ai.welcome.image.prompt", prompt: "Mach ein Bild von ", icon: "camera.aperture")
        ]
        if allowsAgent {
            items.append(Starter(key: "ai.welcome.reminder", fallback: "Erinnerung", promptKey: "ai.welcome.reminder.prompt", prompt: "Erinnere mich ", icon: "bolt.fill"))
        }
        return items
    }

    var body: some View {
        SkydownWorldSectionHeader(
            colorScheme: colorScheme,
            section: "Skydown AI",
            title: AppLocalized.text("ai.welcome.title", fallback: "Deine nächste Idee."),
            message: AppLocalized.text("ai.welcome.subtitle", fallback: "Schreib, was du vorhast. Wir machen den nächsten Schritt klar."),
            world: .intelligence,
            titleAccessibilityIdentifier: "ai.welcome.title"
        ) {
            // Startvorschläge sofort sichtbar als Chips (Owner 04.12., wie ChatGPT/Claude/Gemini) statt in einer
            // Klappe. Chips brechen nur als Ganzes in die nächste Zeile um, nie ihr Text.
            AIChipFlowLayout(spacing: SkydownLayout.stackSpacingPill) {
                ForEach(starters) { starter in
                    Button { onSelect(AppLocalized.text(starter.promptKey, fallback: starter.prompt)) } label: {
                        Label(AppLocalized.text(starter.key, fallback: starter.fallback), systemImage: starter.icon)
                            .font(.inter(.footnote).weight(.medium)).lineLimit(1)
                            .foregroundStyle(AppColors.text(for: colorScheme))
                            .padding(.horizontal, 12).frame(minHeight: SkydownLayout.minimumTouchTarget)
                            .background(AppColors.secondaryBackground(for: colorScheme).opacity(0.6), in: Capsule())
                            .overlay(Capsule().stroke(AppColors.hairline(for: colorScheme), lineWidth: 1))
                    }
                    .buttonStyle(.plain).skydownTactileAction()
                    .accessibilityHint(AppLocalized.text("ai.welcome.hint", fallback: "Die Vorschläge füllen nur deinen Entwurf. Du entscheidest, was du sendest."))
                }
            }
            .accessibilityIdentifier("ai.welcome.starters")

            // Co-Writer und Automationen als ruhige Zeilen statt dominanter Knöpfe (Owner 04.12.).
            VStack(spacing: 0) {
                if let onOpenCoWriter {
                    quietRow(AppLocalized.text("ai.welcome.cowriter", fallback: "Rap-Co-Writer öffnen"), icon: "music.mic",
                             action: onOpenCoWriter).accessibilityIdentifier("ai.welcome.cowriter")
                }
                if let onOpenWorkflows {
                    quietRow(AppLocalized.text("ai.welcome.workflows", fallback: "Automationen"), icon: "square.stack.3d.up",
                             action: onOpenWorkflows).accessibilityIdentifier("ai.welcome.workflows")
                }
            }
        }
    }

    private func quietRow(_ title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: SkydownLayout.stackSpacingPill) {
                Image(systemName: icon).foregroundStyle(AppColors.accentMystic(for: colorScheme)).frame(width: 24)
                Text(title).font(.inter(.body)).foregroundStyle(AppColors.text(for: colorScheme))
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold))
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
            }
            .frame(maxWidth: .infinity, minHeight: SkydownLayout.minimumTouchTarget).contentShape(Rectangle())
        }
        .buttonStyle(.plain).skydownTactileAction()
    }
}

/// Reiht Chips in Zeilen und bricht nur zwischen ganzen Chips um.
private struct AIChipFlowLayout: Layout {
    var spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = arrange(width: proposal.width ?? .infinity, subviews: subviews)
        return CGSize(width: rows.map(\.width).max() ?? 0, height: rows.last.map { $0.y + $0.height } ?? 0)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for row in arrange(width: bounds.width, subviews: subviews) {
            var x = bounds.minX
            for index in row.indices {
                let size = subviews[index].sizeThatFits(.unspecified)
                subviews[index].place(at: CGPoint(x: x, y: bounds.minY + row.y), proposal: ProposedViewSize(
                    width: min(size.width, bounds.width), height: size.height))
                x += size.width + spacing
            }
        }
    }

    private struct Row { var indices: [Int] = []; var width: CGFloat = 0; var y: CGFloat = 0; var height: CGFloat = 0 }

    private func arrange(width: CGFloat, subviews: Subviews) -> [Row] {
        var rows = [Row()]
        for (index, subview) in subviews.enumerated() {
            let size = subview.sizeThatFits(.unspecified)
            if !rows[rows.count - 1].indices.isEmpty, rows[rows.count - 1].width + spacing + size.width > width {
                let last = rows[rows.count - 1]
                rows.append(Row(y: last.y + last.height + spacing))
            }
            rows[rows.count - 1].width += (rows[rows.count - 1].indices.isEmpty ? 0 : spacing) + size.width
            rows[rows.count - 1].height = max(rows[rows.count - 1].height, size.height)
            rows[rows.count - 1].indices.append(index)
        }
        return rows
    }
}

/// Exceptional server feedback stays visible; ordinary quota detail remains optional.
private struct AIQuotaExceptionNotice: View {
    let usage: AIChatViewModel.RevenueUsageState
    let colorScheme: ColorScheme

    private var lines: [String] {
        let warning = usage.warningLevel == "critical"
            ? AppLocalized.text("ai.usage.warning.critical", fallback: "Quota is almost used up.")
            : usage.warningLevel == "high"
                ? AppLocalized.text("ai.usage.warning.high", fallback: "Usage is approaching the limit.") : ""
        let retry = usage.retryAfterSeconds > 0
            ? "\(AppLocalized.text("ai.retry_in", fallback: "Please retry in about")) \(usage.retryAfterSeconds)s." : ""
        guard !warning.isEmpty || !usage.userFacingReason.isEmpty || !retry.isEmpty || !usage.lowerCostOption.isEmpty else { return [] }
        return [warning, usage.userFacingReason, retry, usage.lowerCostOption, usage.resetHint]
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
    }

    var body: some View {
        if !lines.isEmpty {
            Text(lines.joined(separator: "\n"))
                .font(.inter(.caption)).foregroundStyle(AppColors.text(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true).textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading).padding(10)
                .background(AppColors.accent(for: colorScheme).opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
                .accessibilityIdentifier("ai.usage.exception")
        }
    }
}

private struct AIRevenueUsageCard: View {
    let usage: AIChatViewModel.RevenueUsageState
    let colorScheme: ColorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
            HStack {
                Text("\(AppLocalized.text("ai.membership.current_plan", fallback: "Plan")): \(usage.planTitle)")
                    .font(.inter(.caption).weight(.bold))
                    .foregroundColor(AppColors.accentMystic(for: colorScheme))
                Spacer()
                Text(AIUsageQuota.summary(remaining: usage.remaining, limit: usage.limit, unit: usage.unit, period: usage.period,
                    legacyWord: AppLocalized.text("ai.membership.available", fallback: "available")))
                    .font(.inter(.caption2).weight(.bold))
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
            }

            if let fraction = AIUsageQuota.remainingFraction(remaining: usage.remaining, limit: usage.limit, unit: usage.unit) {
                HStack(spacing: 14) {
                    AIUsageRing(fraction: fraction, warningLevel: usage.warningLevel, colorScheme: colorScheme,
                        size: 64, lineWidth: 6, showsPercent: true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(usage.remaining)")
                            .font(.inter(.title2).weight(.bold)).monospacedDigit()
                            .foregroundStyle(AppColors.text(for: colorScheme))
                        Text(AIUsageQuota.summary(remaining: usage.remaining, limit: usage.limit, unit: usage.unit, period: usage.period,
                            legacyWord: AppLocalized.text("ai.membership.available", fallback: "available")))
                            .font(.inter(.caption)).monospacedDigit()
                            .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                            .lineLimit(1).minimumScaleFactor(0.8)
                    }
                }
                .accessibilityElement(children: .combine)
            }

            if usage.warningLevel != "ok" {
                Text(
                    usage.warningLevel == "critical"
                        ? AppLocalized.text("ai.usage.warning.critical", fallback: "Quota is almost used up.")
                        : AppLocalized.text("ai.usage.warning.high", fallback: "Usage is approaching the limit.")
                )
                    .font(.inter(.caption).weight(.semibold))
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
            }

            if !usage.userFacingReason.isEmpty {
                AIUsageReasonCard(reason: usage.userFacingReason, colorScheme: colorScheme)
            }

            if !usage.lowerCostOption.isEmpty {
                AILowerCostNotice(option: usage.lowerCostOption, colorScheme: colorScheme)
            }

            if usage.retryAfterSeconds > 0 {
                AIRetryNotice(retryAfterSeconds: usage.retryAfterSeconds, colorScheme: colorScheme)
            }

            if !usage.suggestedUpgrade.isEmpty {
                Text("\(AppLocalized.text("ai.membership.upgrade_hint", fallback: "Upgrade hint")): \(usage.suggestedUpgrade.uppercased())")
                    .font(.inter(.caption2).weight(.bold))
                    .foregroundColor(AppColors.accent(for: colorScheme))
            }

            if !usage.resetHint.isEmpty {
                Text(usage.resetHint)
                    .font(.inter(.caption2))
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
            }
        }
        .padding(12)
        .background(AppColors.secondaryBackground(for: colorScheme))
        .overlay(
            RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius, style: .continuous)
                .stroke(AppColors.hairline(for: colorScheme), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius, style: .continuous))
    }
}

private struct AIStatusChip: View {
    let text: String
    let accent: Color
    let colorScheme: ColorScheme

    var body: some View {
        Text(text)
            .font(.inter(.caption2).weight(.black))
            .foregroundColor(accent)
            .fixedSize(horizontal: false, vertical: true)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 9)
            .padding(.vertical, 6)
            .background(
                Capsule(style: .continuous)
                    .fill(accent.opacity(colorScheme == .dark ? 0.16 : 0.1))
            )
            .overlay(
                Capsule(style: .continuous)
                    .stroke(accent.opacity(0.16), lineWidth: 1)
            )
    }
}

private struct AIDisabledCard: View {
    let colorScheme: ColorScheme
    var body: some View {
        SkydownStatePanel(
            title: AppLocalized.text("ai.bot.paused", fallback: "Skydown Bot paused"),
            message: AppLocalized.text("ai.bot.paused.detail", fallback: "The rest of the app stays available. The bot continues once re-enabled."),
            colorScheme: colorScheme, systemImage: "lock"
        )
    }
}

private struct AIQuickPromptCard: View {
    let colorScheme: ColorScheme
    var showsInlineHeading: Bool = true
    let prompts: [String]
    let onPromptSelected: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
            if showsInlineHeading {
                HStack(spacing: SkydownLayout.stackSpacingMicro) {
                    AIStatusChip(
                        text: AppLocalized.text("ai.bot.chip.text_mode", fallback: "Text"),
                        accent: AppColors.accent(for: colorScheme),
                        colorScheme: colorScheme
                    )
                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingHairline) {
                        Text(AppLocalized.text("ai.quick_prompts.title", fallback: "Prompts"))
                            .font(.inter(.subheadline).weight(.bold))
                            .foregroundColor(AppColors.text(for: colorScheme))
                        Text(AppLocalized.text("ai.quick_prompts.hint", fallback: "Quick to dive in."))
                            .font(.inter(.caption))
                            .foregroundColor(AppColors.secondaryText(for: colorScheme))
                    }
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: SkydownLayout.stackSpacingPill) {
                    ForEach(prompts, id: \.self) { prompt in
                        SkydownPremiumPromptTile(
                            title: prompt,
                            tint: AppColors.accent(for: colorScheme),
                            colorScheme: colorScheme,
                            width: 230
                        ) {
                            onPromptSelected(prompt)
                        }
                    }
                }
            }
        }
        .padding(.vertical, 2)
    }
}

private struct AIVisualPromptCard: View {
    let colorScheme: ColorScheme
    var showsInlineHeading: Bool = true
    let prompts: [AIVisualPrompt]
    let onPromptSelected: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
            if showsInlineHeading {
                HStack(spacing: SkydownLayout.stackSpacingMicro) {
                    AIStatusChip(
                        text: AppLocalized.text("ai.bot.chip.visual_mode", fallback: "Visual"),
                        accent: AppColors.accentHighlight(for: colorScheme),
                        colorScheme: colorScheme
                    )
                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingHairline) {
                        Text(AppLocalized.text("ai.visual_prompts.title", fallback: "Visuals"))
                            .font(.inter(.subheadline).weight(.bold))
                            .foregroundColor(AppColors.text(for: colorScheme))
                        Text(AppLocalized.text("ai.visual_prompts.hint", fallback: "One prompt is enough."))
                            .font(.inter(.caption))
                            .foregroundColor(AppColors.secondaryText(for: colorScheme))
                    }
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: SkydownLayout.stackSpacingPill) {
                    ForEach(prompts) { prompt in
                        SkydownPremiumPromptTile(
                            title: prompt.label,
                            tint: AppColors.accentHighlight(for: colorScheme),
                            colorScheme: colorScheme,
                            width: 170
                        ) {
                            onPromptSelected(prompt.prompt)
                        }
                    }
                }
            }
        }
        .padding(.vertical, 2)
    }
}

private struct AIMessageBubble: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let message: AIChatMessage
    let colorScheme: ColorScheme
    var tier: AIGodaiTier = .chi
    @State private var showingShareSheet = false
    @State private var shareItems: [Any] = []
    @State private var copyFeedbackID: UUID?
    @State private var showingImageViewer = false
    @Namespace private var visualHeroNamespace

    private var isUser: Bool {
        message.role == .user
    }

    private var generatedImage: UIImage? {
        guard let imageData = message.imageData else { return nil }
        return UIImage(data: imageData)
    }

    private var replyActivity: AIReplyActivityPresentation {
        .resolve(assistant: !isUser, streaming: message.isStreaming,
            hasText: !message.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, progressRecord: false)
    }

    var body: some View {
        Group {
            if isUser { userMessage } else { assistantMessage }
        }
        .sheet(isPresented: $showingShareSheet) {
            AIShareSheet(activityItems: shareItems)
        }
        .fullScreenCover(isPresented: $showingImageViewer) {
            if let image = generatedImage {
                AIGeneratedVisualViewer(
                    image: image,
                    caption: message.text,
                    colorScheme: colorScheme
                )
                .skydownHeroDestination(SkydownHeroSourceID.aiVisual, in: visualHeroNamespace)
            }
        }
    }

    /// Own prompt: compact accent bubble that hugs its text, no name label (Owner 06.12.2026: Chat weniger kastig).
    private var userMessage: some View {
        let material = SkydownBrandActionMaterial(accent: AppColors.accent(for: colorScheme),
            base: AppColors.secondaryBackground(for: colorScheme), colorScheme: colorScheme)
        let shape = UnevenRoundedRectangle(topLeadingRadius: 22, bottomLeadingRadius: 22,
            bottomTrailingRadius: 7, topTrailingRadius: 22, style: .continuous)
        return HStack(spacing: 0) {
            Spacer(minLength: dynamicTypeSize.isAccessibilitySize ? 12 : 56)
            VStack(alignment: .trailing, spacing: 6) {
                if let image = generatedImage { visual(image) }
                if !message.text.isEmpty {
                    Text(message.text)
                        .font(AppTypography.body)
                        .foregroundStyle(material.foreground)
                        .textSelection(.enabled)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 15).padding(.vertical, 10)
                        .background {
                            shape.fill(material.surface)
                                .overlay(shape.fill(LinearGradient(colors: [.white.opacity(colorScheme == .dark ? 0.14 : 0.22), .clear],
                                    startPoint: .top, endPoint: .center)))
                                .shadow(color: AppColors.accent(for: colorScheme).opacity(colorScheme == .dark ? 0.28 : 0.18), radius: 10, y: 4)
                        }
                        .accessibilityLabel("\(AppLocalized.text("agent.bubble.user", fallback: "You")): \(message.text)")
                }
            }
            .frame(maxWidth: 320, alignment: .trailing)
        }
        .padding(.top, 10)
    }

    /// Assistant reply: open text on the timeline with a small identity mark and quiet icon actions.
    private var assistantMessage: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "sparkles")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(colorScheme == .dark ? Color.black : Color.white)
                    .frame(width: 22, height: 22)
                    .background(LinearGradient(colors: [AppColors.accent(for: colorScheme), AppColors.accentMystic(for: colorScheme)],
                        startPoint: .topLeading, endPoint: .bottomTrailing), in: Circle())
                    .accessibilityHidden(true)
                HStack(spacing: 5) {
                    Text(tier.name)
                        .font(.inter(.caption).weight(.semibold))
                        .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    Text(tier.kanji)
                        .font(.inter(.caption2))
                        .foregroundStyle(AppColors.secondaryText(for: colorScheme).opacity(0.6))
                        .accessibilityHidden(true)
                }
                .lineLimit(1)
                .accessibilityLabel("\(AIGodaiTier.systemName) \(tier.name)")
            }
            if replyActivity.isPlaceholder {
                AIReplyActivityIndicator(activity: replyActivity,
                    waitingText: AppLocalized.text("ai.bot.progress.building", fallback: "Skydown Bot is drafting a calm answer…"),
                    accent: AppColors.accent(for: colorScheme), colorScheme: colorScheme)
            } else {
                AIMarkdownText(text: message.text, colorScheme: colorScheme)
                    .contextMenu {
                        Button(AppLocalized.text("agent.bubble.copy", fallback: "Copy"), systemImage: "doc.on.doc") {
                            UIPasteboard.general.string = message.text
                            SkydownHaptics.notification(.success)
                        }
                        Button(AppLocalized.text("ai.bot.action.share_save", fallback: "Share / save"), systemImage: "square.and.arrow.up") {
                            shareItems = sharePayload()
                            showingShareSheet = true
                        }
                    }
                if replyActivity == .partial {
                    AIReplyActivityIndicator(activity: replyActivity, waitingText: "",
                        accent: AppColors.accent(for: colorScheme), colorScheme: colorScheme)
                }
                if let image = generatedImage { visual(image).padding(.top, 2) }
                if !message.isStreaming {
                    HStack(spacing: 2) {
                        copyAction
                        replyIconAction(systemImage: "square.and.arrow.up",
                            title: AppLocalized.text("ai.bot.action.share_save", fallback: "Share / save")) {
                            shareItems = sharePayload()
                            showingShareSheet = true
                        }
                    }
                    .padding(.leading, -8)
                }
            }
        }
        .frame(maxWidth: 680, alignment: .leading)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 14)
    }

    private func visual(_ image: UIImage) -> some View {
        let shape = RoundedRectangle(cornerRadius: 20, style: .continuous)
        return Button {
            SkydownHeroFeedback.open()
            showingImageViewer = true
        } label: {
            ZStack(alignment: .bottomTrailing) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 340)
                    .clipShape(shape)
                    .overlay(shape.strokeBorder(.white.opacity(0.08), lineWidth: 0.5))
                SkydownPremiumIconSurface(
                    systemImage: "arrow.up.left.and.arrow.down.right",
                    tint: .white,
                    colorScheme: colorScheme,
                    size: SkydownLayout.iconActionCompactSurfaceSize,
                    iconSize: 13
                )
                .padding(10)
            }
            .shadow(color: .black.opacity(colorScheme == .dark ? 0.35 : 0.12), radius: 16, y: 6)
        }
        .buttonStyle(.plain)
        .skydownHeroSource(SkydownHeroSourceID.aiVisual, in: visualHeroNamespace)
        .accessibilityLabel(AppLocalized.text("ai.visual.fullscreen.open", fallback: "Open large"))
    }

    /// Icon-only reply action; the label lives in accessibility and the long-press tooltip (labels never wrap).
    private func replyIconAction(systemImage: String, title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                .frame(width: 36, height: 36)
                .contentShape(Circle())
        }
        .buttonStyle(SkydownTactileButtonStyle())
        .help(title)
        .accessibilityLabel(title)
    }

    private var copyAction: some View {
        let copyTitle = AppLocalized.text("agent.bubble.copy", fallback: "Copy")
        let copiedTitle = AppLocalized.text("agent.bubble.copied", fallback: "Copied")
        let copied = copyFeedbackID != nil
        return replyIconAction(systemImage: copied ? "checkmark" : "doc.on.doc", title: copied ? copiedTitle : copyTitle) {
            UIPasteboard.general.string = message.text
            copyFeedbackID = UUID()
            SkydownHaptics.notification(.success)
            SkydownHaptics.announce(copiedTitle)
        }
        .contentTransition(reduceMotion ? .identity : .symbolEffect(.replace))
        .animation(reduceMotion ? nil : SkydownMotion.microInteraction, value: copied)
        .task(id: copyFeedbackID) {
            guard copyFeedbackID != nil else { return }
            do {
                try await Task.sleep(for: .milliseconds(1400))
                try Task.checkCancellation()
                copyFeedbackID = nil
            } catch { return }
        }
        .onDisappear { copyFeedbackID = nil }
    }

    private func sharePayload() -> [Any] {
        var items: [Any] = [message.text]
        if let imageData = message.imageData,
           let image = UIImage(data: imageData) {
            items.append(image)
        }
        return items
    }
}

private struct AIGeneratedVisualViewer: View {
    let image: UIImage
    let caption: String
    let colorScheme: ColorScheme
    @Environment(\.dismiss) private var dismiss
    @State private var showingShareSheet = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.94)
                .ignoresSafeArea()

            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .padding(.horizontal, 16)
                .padding(.vertical, 72)

            VStack(spacing: 0) {
                HStack(spacing: SkydownLayout.stackSpacingComfortable) {
                    Text(AppLocalized.text("ai.visual.fullscreen.title", fallback: "Generated visual"))
                        .font(.inter(.headline).weight(.bold))
                        .foregroundColor(.white)
                        .fixedSize(horizontal: false, vertical: true)

                    Spacer(minLength: 12)

                    SkydownPremiumIconAction(
                        systemImage: "xmark",
                        tint: .white,
                        colorScheme: colorScheme,
                        size: SkydownLayout.iconActionCompactSurfaceSize,
                        iconSize: 13,
                        accessibilityLabel: AppLocalized.text("ai.visual.fullscreen.close", fallback: "Close"),
                        action: { dismiss() }
                    )
                }
                .padding(.horizontal, 18)
                .padding(.top, 18)

                Spacer()

                SkydownBrandActionButton(
                    title: AppLocalized.text("ai.visual.fullscreen.share_save", fallback: "Share / save"),
                    systemImage: "square.and.arrow.up",
                    accent: .white,
                    colorScheme: colorScheme,
                    role: .muted,
                    font: .inter(.subheadline).weight(.semibold),
                    cornerRadius: SkydownLayout.tightRadius,
                    verticalPadding: 10,
                    expandToFullWidth: false,
                    action: {
                        showingShareSheet = true
                    }
                )
                .padding(.bottom, 18)
            }
        }
        .sheet(isPresented: $showingShareSheet) {
            AIShareSheet(activityItems: shareItems)
        }
    }

    private var shareItems: [Any] {
        var items: [Any] = []
        let trimmedCaption = caption.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedCaption.isEmpty {
            items.append(trimmedCaption)
        }
        items.append(image)
        return items
    }
}

private struct AIThreadFollowUpBar: View {
    let colorScheme: ColorScheme
    @Binding var draft: String
    let isWorking: Bool
    let onSend: () -> Void
    let onStop: () -> Void
    let onOpenFullComposer: () -> Void
    let canSend: () -> Bool
    @FocusState private var isFocused: Bool
    @StateObject private var dictation = AIDictationController()
    /// Entwurf vor Beginn des Diktats; das Live-Transkript wird dahinter gesetzt und bleibt editierbar.
    @State private var dictationBase = ""

    private var composerShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: SkydownLayout.elevatedPanelRadius, style: .continuous)
    }

    private func toggleDictation() {
        if !dictation.isListening, !dictation.isStarting {
            dictationBase = draft.trimmingCharacters(in: .whitespacesAndNewlines)
            dictation.onTranscript = { transcript in
                draft = dictationBase.isEmpty ? transcript : dictationBase + " " + transcript
            }
        }
        dictation.toggle()
    }

    private func submit() {
        guard canSend(), !isWorking else { return }
        dictation.cancel()
        isFocused = false
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        onSend()
    }

    var body: some View {
        // Ein Composer wie bei ChatGPT, Claude und Gemini (Stand 2026): Text oben, Werkzeuge darunter, eine Fläche.
        VStack(alignment: .leading, spacing: 0) {
            draftField
            controls
        }
        .padding(.horizontal, 6)
        .padding(.top, 4)
        // Liquid Glass ab iOS 26 – schwebt über dem auslaufenden Verlauf; darunter Karte + Haarlinie.
        // Nie `interactive` um Texteingaben: interaktives Glas fängt den Tipp ab, die Tastatur öffnet nicht.
        .skydownGlass(in: composerShape, interactive: false) {
            composerShape
                .fill(AppColors.cardBackground(for: colorScheme))
                .overlay(composerShape.stroke(AppColors.hairline(for: colorScheme), lineWidth: 1))
        }
        .onDisappear { dictation.stop() }
    }

    private var draftField: some View {
        TextField(
            "",
            text: $draft,
            prompt: Text(
                AppLocalized.text(
                    isWorking ? "ai.thread.next_draft.placeholder" : "ai.thread.followup.placeholder",
                    fallback: isWorking ? "Prepare your next message…" : "Continue in this chat..."
                )
            )
            .foregroundColor(AppColors.secondaryText(for: colorScheme)),
            axis: .vertical
        )
        .lineLimit(1...4)
        .focused($isFocused)
        .submitLabel(isWorking ? .return : .send)
        .onSubmit(submit)
        .font(AppTypography.body)
        .foregroundColor(AppColors.text(for: colorScheme))
        .padding(.horizontal, 10)
        .padding(.top, 10)
        .padding(.bottom, 4)
        .accessibilityIdentifier("ai.thread.followup.field")
        .accessibilityLabel(AppLocalized.text("ai.composer.prompt", fallback: "Message"))
    }

    private var controls: some View {
        HStack(spacing: 10) {
            Button {
                guard !isWorking else { return }
                isFocused = false
                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                onOpenFullComposer()
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.body.weight(.semibold))
                    .frame(minWidth: SkydownLayout.minimumTouchTarget, minHeight: SkydownLayout.minimumTouchTarget)
            }
            .buttonStyle(SkydownTactileButtonStyle())
            .foregroundColor(AppColors.accent(for: colorScheme))
            .disabled(isWorking)
            .opacity(isWorking ? 0.45 : 1)
            .accessibilityLabel(
                AppLocalized.text("ai.thread.open_full_composer.a11y", fallback: "Mode and details")
            )
            .accessibilityIdentifier("ai.composer.open")

            Spacer(minLength: 0)

            AIDictationButton(dictation: dictation, colorScheme: colorScheme, isDisabled: false, onToggle: toggleDictation)

            Button {
                if isWorking { onStop() } else { submit() }
            } label: {
                Image(systemName: isWorking ? "stop.circle.fill" : "arrow.up.circle.fill")
                    .contentTransition(.symbolEffect(.replace))
                    .animation(SkydownMotion.microInteraction, value: isWorking)
                    .font(.system(size: 30, weight: .semibold))
                    .frame(minWidth: SkydownLayout.minimumTouchTarget, minHeight: SkydownLayout.minimumTouchTarget)
            }
            .buttonStyle(SkydownTactileButtonStyle())
            .foregroundColor(
                isWorking || canSend()
                    ? AppColors.accent(for: colorScheme)
                    : AppColors.secondaryText(for: colorScheme).opacity(0.35)
            )
            .disabled(!isWorking && !canSend())
            .accessibilityLabel(isWorking
                ? AppLocalized.text("ai.response.stop", fallback: "Stop response")
                : AppLocalized.text("ai.thread.send.a11y", fallback: "Send"))
        }
    }
}

private struct AIInlineNotice: View {
    @Binding var isPresented: Bool
    let message: String
    let style: ToastStyle
    let colorScheme: ColorScheme
    @Environment(\.accessibilityReduceMotion) private var accessibilityReduceMotion

    var body: some View {
        Group {
            if isPresented && !message.isEmpty {
                HStack(spacing: SkydownLayout.stackSpacingPill) {
                    Image(systemName: style.icon)
                        .font(.subheadline.weight(.black))
                        .foregroundColor(style.color)
                        .frame(width: 28, height: 28)
                        .background(
                            Circle()
                                .fill(style.color.opacity(0.12))
                        )

                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingHairline) {
                        Text(style.title)
                            .font(.inter(.caption2).weight(.black))
                            .foregroundColor(style.color)
                            .lineLimit(1)

                        Text(message)
                            .font(.inter(.caption).weight(.semibold))
                            .foregroundColor(AppColors.text(for: colorScheme))
                            .lineLimit(2)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .frame(maxWidth: 330, alignment: .leading)
                .skydownGlass(in: RoundedRectangle(cornerRadius: SkydownLayout.elevatedPanelRadius, style: .continuous),
                              tint: style.color.opacity(0.10)) {
                    RoundedRectangle(cornerRadius: SkydownLayout.elevatedPanelRadius, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .overlay(RoundedRectangle(cornerRadius: SkydownLayout.elevatedPanelRadius, style: .continuous)
                            .stroke(style.color.opacity(0.22), lineWidth: 1))
                        .shadow(color: style.color.opacity(0.16), radius: 18, y: 8)
                }
                .transition(
                    accessibilityReduceMotion
                        ? .opacity
                        : .move(edge: .bottom)
                            .combined(with: .opacity)
                            .combined(with: .scale(scale: 0.97, anchor: .bottom))
                )
                .task(id: message + style.title) {
                    SkydownHaptics.announce(message)
                    switch style {
                    case .success:
                        SkydownHaptics.notification(.success)
                    case .warning:
                        SkydownHaptics.notification(.warning)
                    case .error:
                        SkydownHaptics.notification(.error)
                    case .info:
                        SkydownHaptics.impact(.soft)
                    }

                    let duration = min(max(2.4, Double(message.count) / 22.0), 5.2)
                    try? await Task.sleep(for: .seconds(duration))
                    guard !Task.isCancelled else { return }
                    await MainActor.run {
                        withAnimation(
                            SkydownMotion.preferredStatusTransition(
                                accessibilityReduceMotion: accessibilityReduceMotion
                            )
                        ) {
                            isPresented = false
                        }
                    }
                }
            }
        }
        .animation(
            SkydownMotion.preferredStatusTransition(accessibilityReduceMotion: accessibilityReduceMotion),
            value: isPresented
        )
        .accessibilityElement(children: .combine)
    }
}

private struct AIPromptComposerSheet: View {
    let colorScheme: ColorScheme
    @Binding var draft: String
    @Binding var composerMode: AIComposerMode
    @Binding var textMode: AITextMode
    @Binding var selectedLevel: AIExperienceLevel
    let interactionPhase: BotInteractionPhase
    let continuesConversation: Bool
    let quickPrompts: [String]
    let visualPrompts: [AIVisualPrompt]
    let personaStore: AIPersonaSelectionStore
    let onDismiss: () -> Void
    let onSend: () -> Void
    let onStop: () -> Void
    @FocusState private var isFocused: Bool
    @State private var pendingStarter: String?

    private func selectStarter(_ text: String) {
        guard !interactionPhase.isBusy else { return }
        if draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { draft = text }
        else { pendingStarter = text }
    }

    private var trimmedDraft: String {
        draft.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var composerAccent: Color {
        composerMode == .visual
            ? AppColors.accentMystic(for: colorScheme)
            : AppColors.accent(for: colorScheme)
    }

    @ViewBuilder
    private var aiSettingsDropdownRows: some View {
        HStack(alignment: .center) {
            Text(AppLocalized.text("ai.composer.format", fallback: "Format"))
                .font(.inter(.subheadline))
                .foregroundColor(AppColors.secondaryText(for: colorScheme))
            Spacer(minLength: 12)
            Picker(AppLocalized.text("ai.composer.format", fallback: "Format"), selection: $composerMode) {
                ForEach(AIComposerMode.allCases) { mode in
                    Text(mode.title).tag(mode)
                }
            }
            .labelsHidden()
            .pickerStyle(.menu)
            .accessibilityIdentifier("ai.composer.format")
            .tint(composerAccent)
            .disabled(interactionPhase.isBusy)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)

        if composerMode == .text {
            Divider()
                .padding(.leading, 8)
            HStack(alignment: .center) {
                Text(AppLocalized.text("ai.composer.tone", fallback: "Tone"))
                    .font(.inter(.subheadline))
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
                Spacer(minLength: 12)
                Picker(AppLocalized.text("ai.composer.tone", fallback: "Tone"), selection: $textMode) {
                    ForEach(AITextMode.allCases) { mode in
                        Text(mode.title).tag(mode)
                    }
                }
                .labelsHidden()
                .pickerStyle(.menu)
                .tint(composerAccent)
                .disabled(interactionPhase.isBusy)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
        }

        Divider()
            .padding(.leading, 8)

        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingTick) {
            HStack(alignment: .center) {
                Text(AppLocalized.text("ai.level.picker.title", fallback: "Tiefe"))
                    .font(.inter(.subheadline))
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
                Spacer(minLength: 12)
                Picker(AppLocalized.text("ai.composer.picker.depth", fallback: "Depth"), selection: $selectedLevel) {
                    ForEach(AIExperienceLevel.allCases) { level in
                        Text(level.title).tag(level)
                    }
                }
                .labelsHidden()
                .pickerStyle(.menu)
                .tint(composerAccent)
                .disabled(interactionPhase.isBusy)
            }
            Text(selectedLevel.subtitle)
                .font(.inter(.subheadline))
                .foregroundColor(AppColors.secondaryText(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingSection) {
                PremiumPromptSheetHeader(
                    iconSystemName: composerMode == .visual ? "camera.aperture" : "text.bubble.fill",
                    title: continuesConversation ? AppLocalized.text("ai.composer.section.input", fallback: "Your request")
                        : AppLocalized.text("ai.composer.title", fallback: "New request"),
                    subtitle: continuesConversation ? AppLocalized.text("ai.composer.subtitle", fallback: "Your idea first. Adjust options if needed, then send.")
                        : AppLocalized.text("ai.composer.new_chat_hint", fallback: "This composer starts a new chat. Use the message field to continue this conversation."),
                    accent: composerAccent, colorScheme: colorScheme, onDismiss: onDismiss
                )
                AIRequestStatusCard(phase: interactionPhase, colorScheme: colorScheme)

                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
                    PremiumPromptSectionHeader(
                        title: AppLocalized.text("ai.composer.section.input", fallback: "Your request"),
                        footnote: AppLocalized.text("ai.composer.section.input_footnote", fallback: "Describe your goal and the result you want."),
                        accent: composerAccent, colorScheme: colorScheme
                    )
                    PremiumPromptCard(colorScheme: colorScheme, emphasisAccent: composerAccent, isFocused: isFocused) {
                        TextField(
                            composerMode == .text ? textMode.placeholder
                                : AppLocalized.text("ai.composer.visual_prompt", fallback: "Describe subject, light and format."),
                            text: $draft, axis: .vertical
                        )
                        .lineLimit(4...9)
                        .focused($isFocused)
                        .submitLabel(.send)
                        .onSubmit {
                            if !trimmedDraft.isEmpty && !interactionPhase.isBusy { onSend() }
                        }
                        .disabled(interactionPhase.isBusy)
                        .font(.inter(.body))
                        .foregroundColor(AppColors.text(for: colorScheme))
                        .accessibilityIdentifier("ai.prompt.draft")
                    }
                }

                if composerMode == .visual, AIPersonaSelectionStore.isAvailable {
                    AIPersonaPickerSection(store: personaStore, draft: draft, accent: composerAccent,
                                           colorScheme: colorScheme, isDisabled: interactionPhase.isBusy)
                }

                PromptOptionalSection(
                    title: AppLocalized.text("ai.composer.section.settings", fallback: "Settings"),
                    summary: composerMode == .text
                        ? AppLocalized.format("ai.composer_summary.text", fallback: "%1$@ · %2$@ · %3$@",
                            composerMode.title, textMode.title, selectedLevel.title)
                        : AppLocalized.format("ai.composer_summary.visual", fallback: "%1$@ · %2$@",
                            composerMode.title, selectedLevel.title),
                    accent: composerAccent, colorScheme: colorScheme
                ) {
                    aiSettingsDropdownRows
                }

                PromptOptionalSection(
                    title: AppLocalized.text("ai.composer.section.inspiration", fallback: "Ideas"),
                    summary: AppLocalized.text("ai.composer.section.inspiration_footnote", fallback: "Choose a starter and make it yours."),
                    accent: composerAccent, colorScheme: colorScheme
                ) {
                    if composerMode == .text {
                        AIQuickPromptCard(colorScheme: colorScheme, showsInlineHeading: false,
                            prompts: quickPrompts, onPromptSelected: selectStarter)
                            .disabled(interactionPhase.isBusy)
                    } else {
                        AIVisualPromptCard(colorScheme: colorScheme, showsInlineHeading: false,
                            prompts: visualPrompts, onPromptSelected: selectStarter)
                            .disabled(interactionPhase.isBusy)
                    }
                }

                PremiumPromptPrimaryButton(
                    title: submitTitle,
                    systemImage: submitSymbol,
                    accent: composerAccent, colorScheme: colorScheme,
                    isEnabled: interactionPhase.isBusy || !trimmedDraft.isEmpty,
                    isLoading: false, action: interactionPhase.isBusy ? onStop : onSend
                )
            }
            .padding(.horizontal, SkydownLayout.screenHorizontalPadding)
            .padding(.top, 10).padding(.bottom, 28)
        }
        .background(SkydownScreenBackground(colorScheme: colorScheme, world: .intelligence).ignoresSafeArea())
        .modifier(PromptStarterConfirmation(candidate: $pendingStarter, draft: $draft, canReplace: !interactionPhase.isBusy))
    }

    private var submitTitle: String {
        if interactionPhase.isBusy { return AppLocalized.text("ai.response.stop", fallback: "Stop response") }
        if continuesConversation && interactionPhase == .retryable {
            return AppLocalized.text("ai.decision.state.retryable", fallback: "Try again")
        }
        return composerMode == .text ? AppLocalized.text("ai.composer.send", fallback: "Send")
            : AppLocalized.text("ai.composer.generate", fallback: "Generate")
    }

    private var submitSymbol: String {
        if interactionPhase.isBusy { return "stop.circle.fill" }
        if continuesConversation && interactionPhase == .retryable { return "arrow.clockwise" }
        return composerMode == .text ? "arrow.up.circle.fill" : "sparkles"
    }
}

#Preview {
    let services = AppServices()

    AIView(
        aiChatService: services.aiChatService,
        featureFlags: services.featureFlags,
        membershipCoordinator: AIMembershipCoordinator()
    )
}
