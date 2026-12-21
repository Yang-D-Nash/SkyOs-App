import Foundation
import Combine
import FirebaseFunctions

enum AIChatRole {
    case user
    case assistant
}

enum AIComposerMode: String, CaseIterable, Identifiable {
    case text
    case visual

    var id: String { rawValue }

    var title: String {
        switch self {
        case .text:
            return "Text"
        case .visual:
            return "Visual"
        }
    }
}

enum AITextMode: String, CaseIterable, Identifiable {
    case general = "general"
    case faq = "faq"
    case caption = "caption"
    case releasePlan = "release_plan"
    case briefing = "briefing"
    case merchCopy = "merch_copy"
    case videoConcept = "video_concept"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .general:
            return AppLocalized.text("ai.composer_mode.general", fallback: "Allgemein")
        case .faq:
            return "FAQ"
        case .caption:
            return AppLocalized.text("ai.composer_mode.caption", fallback: "Captions")
        case .releasePlan:
            return AppLocalized.text("ai.composer_mode.release_plan", fallback: "Release")
        case .briefing:
            return AppLocalized.text("ai.composer_mode.briefing", fallback: "Briefing")
        case .merchCopy:
            return AppLocalized.text("ai.composer_mode.merch_copy", fallback: "Merch")
        case .videoConcept:
            return AppLocalized.text("ai.composer_mode.video_concept", fallback: "Video")
        }
    }

    var placeholder: String {
        switch self {
        case .general:
            return AppLocalized.text("ai.composer_hint.general", fallback: "Formuliere Copy, Briefing oder nächste Schritte.")
        case .faq:
            return AppLocalized.text("ai.composer_hint.faq", fallback: "Stelle eine Frage zu Membership, Restore oder Nutzung.")
        case .caption:
            return AppLocalized.text("ai.composer_hint.caption", fallback: "Beschreibe Thema, Ton und Ziel für die Caption.")
        case .releasePlan:
            return AppLocalized.text("ai.composer_hint.release_plan", fallback: "Nenne Ziel, Datum und vorhandene Assets.")
        case .briefing:
            return AppLocalized.text("ai.composer_hint.briefing", fallback: "Beschreibe Ziel, Mood, Team und Deliverables.")
        case .merchCopy:
            return AppLocalized.text("ai.composer_hint.merch_copy", fallback: "Nenne Produkt, Stil, Preislogik und Zielgruppe.")
        case .videoConcept:
            return AppLocalized.text("ai.composer_hint.video_concept", fallback: "Beschreibe Format, Mood, Hook und Szenen.")
        }
    }

    var quickPrompts: [String] {
        switch self {
        case .general:
            return [
                AppLocalized.text("ai.starter.general_1", fallback: "Schreib 3 starke Copy-Ideen für einen neuen Skydown-Post."),
                AppLocalized.text("ai.starter.general_2", fallback: "Gib mir eine markentaugliche Ansage für einen Story-Slide."),
                AppLocalized.text("ai.starter.general_3", fallback: "Mach mir eine klare Promo-Line für einen neuen Drop."),
                AppLocalized.text("ai.starter.general_4", fallback: "Überarbeite diesen Text moderner und druckvoller.")
            ]
        case .faq:
            return [
                AppLocalized.text("ai.starter.faq_1", fallback: "Wie stelle ich mein Abo wieder her?"),
                AppLocalized.text("ai.starter.faq_2", fallback: "Wo ist meine Bestellung und wie prüfe ich den Status sauber?"),
                AppLocalized.text("ai.starter.faq_3", fallback: "Welche Membership habe ich gerade und was bringt ein Upgrade?"),
                AppLocalized.text("ai.starter.faq_4", fallback: "Warum ist AI gesperrt und was kann ich konkret tun?")
            ]
        case .caption:
            return [
                AppLocalized.text("ai.starter.caption_1", fallback: "Schreib 3 Social-Captions für einen neuen Track mit CTA und 5 Hashtags."),
                AppLocalized.text("ai.starter.caption_2", fallback: "Mach mir 4 Story-Captions für einen dunklen Teaser mit kurzer Hook."),
                AppLocalized.text("ai.starter.caption_3", fallback: "Schreib eine Caption für ein Studio-Snippet mit Hamburg-Vibe."),
                AppLocalized.text("ai.starter.caption_4", fallback: "Formuliere einen Release-Post, kurz, druckvoll und nicht generisch.")
            ]
        case .releasePlan:
            return [
                AppLocalized.text("ai.starter.release_plan_1", fallback: "Baue mir einen 7-Tage-Release-Plan für einen neuen Track mit Assets und Deadlines."),
                AppLocalized.text("ai.starter.release_plan_2", fallback: "Strukturiere den Launch für Freitag von Teaser bis Post-Release."),
                AppLocalized.text("ai.starter.release_plan_3", fallback: "Mach einen Mini-Plan für Song, Story, Reel und CTA."),
                AppLocalized.text("ai.starter.release_plan_4", fallback: "Welche Assets brauche ich für einen sauberen Track-Release?")
            ]
        case .briefing:
            return [
                AppLocalized.text("ai.starter.briefing_1", fallback: "Schreib ein Briefing für einen Fotografen mit Mood, Shots und Deliverables."),
                AppLocalized.text("ai.starter.briefing_2", fallback: "Mach ein Briefing für einen Cover-Designer, urban und cinematic."),
                AppLocalized.text("ai.starter.briefing_3", fallback: "Erstelle ein kompaktes Creator-Briefing für einen Collab-Post."),
                AppLocalized.text("ai.starter.briefing_4", fallback: "Formuliere ein Team-Briefing für einen Promo-Dreh.")
            ]
        case .merchCopy:
            return [
                AppLocalized.text("ai.starter.merch_copy_1", fallback: "Formuliere einen Merch-Drop-Post mit Headline, Caption und Story-CTA."),
                AppLocalized.text("ai.starter.merch_copy_2", fallback: "Schreib Copy für ein limitiertes Hoodie-Release."),
                AppLocalized.text("ai.starter.merch_copy_3", fallback: "Gib mir 3 Shop-Claims für einen Premium-Streetwear-Drop."),
                AppLocalized.text("ai.starter.merch_copy_4", fallback: "Mach eine kurze Produktbeschreibung für Shirt und Hoodie.")
            ]
        case .videoConcept:
            return [
                AppLocalized.text("ai.starter.video_concept_1", fallback: "Mach mir ein 15-Sekunden Shortform-Skript mit Hook, Shots und On-Screen-Text."),
                AppLocalized.text("ai.starter.video_concept_2", fallback: "Gib mir 5 kurze Hook-Ideen für einen dunklen Song-Teaser."),
                AppLocalized.text("ai.starter.video_concept_3", fallback: "Baue ein Storyboard für ein moody Performance-Visual."),
                AppLocalized.text("ai.starter.video_concept_4", fallback: "Mach ein Konzept für ein vertikales Promo-Video mit 3 Szenen.")
            ]
        }
    }
}

enum AIExperienceLevel: String, CaseIterable, Identifiable {
    case standard = "standard"
    case advanced = "advanced"
    case pro = "pro"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .standard:
            return "Standard"
        case .advanced:
            return "Advanced"
        case .pro:
            return "Pro"
        }
    }

    var subtitle: String {
        switch self {
        case .standard:
            return AppLocalized.text("ai.level.standard.subtitle", fallback: "Für den Alltag")
        case .advanced:
            return AppLocalized.text("ai.level.advanced.subtitle", fallback: "Für komplexere Aufgaben")
        case .pro:
            return AppLocalized.text("ai.level.pro.subtitle", fallback: "Für tiefere Analysen")
        }
    }

    static var limitReachedMessage: String {
        AppLocalized.text(
            "ai.level.limit_reached",
            fallback: "Dein heutiges AI-Limit ist erreicht. Morgen kannst du weiterarbeiten oder einen höheren Modus nutzen, sobald er freigeschaltet ist."
        )
    }

    static var unavailableMessage: String {
        AppLocalized.text(
            "ai.level.unavailable",
            fallback: "Dieser Modus ist für deinen aktuellen Zugang noch nicht verfügbar."
        )
    }

    /// Praeferiert die Meldung aus Cloud Functions (Tageslimit, Stufenlimit, Budget, Rate), sonst Standard-Text.
    static func resourceExhaustedUserMessage(from error: Error) -> String {
        let raw = (error as NSError).localizedDescription.trimmingCharacters(in: .whitespacesAndNewlines)
        let lower = raw.lowercased()
        if raw.count >= 8,
           !lower.contains("internal error"),
           !lower.hasPrefix("the operation couldn") {
            return raw
        }
        return limitReachedMessage
    }

    func isAvailable(for quotaPlan: UserQuotaPlan) -> Bool {
        switch self {
        case .standard, .advanced:
            return true
        case .pro:
            switch quotaPlan {
            case .creator, .studio, .internalTeam, .ownerUnlimited:
                return true
            case .free:
                return false
            }
        }
    }
}

struct AIVisualPrompt: Identifiable, Equatable {
    let id = UUID()
    let label: String
    let prompt: String
}

struct AIChatMessage: Identifiable, Equatable {
    let id: UUID
    let role: AIChatRole
    var text: String
    var isStreaming: Bool
    var imageData: Data?

    init(
        id: UUID = UUID(),
        role: AIChatRole,
        text: String,
        isStreaming: Bool = false,
        imageData: Data? = nil
    ) {
        self.id = id
        self.role = role
        self.text = text
        self.isStreaming = isStreaming
        self.imageData = imageData
    }
}

@MainActor
final class AIChatViewModel: ObservableObject {
    struct RevenueUsageState {
        let planTitle: String
        let remaining: Int
        let limit: Int
        let warningLevel: String
        let userFacingReason: String
        let suggestedUpgrade: String
        let resetHint: String
        let retryAfterSeconds: Int
        let lowerCostOption: String
        var unit: String = "requests"
        var period: String = "day"
    }

    @Published var messages: [AIChatMessage] = []
    private var transientTurn: GodaiTransientTurn?
    private var conversationDrafts: [UUID: GodaiConversationDraft] = [:]
    @Published var draft = "" {
        didSet {
            guard !phase.isBusy else { return }
            let trimmed = draft.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.isEmpty {
                if phase == .typing {
                    phase = .idle
                }
            } else {
                phase = .typing
            }
        }
    }
    @Published var composerMode: AIComposerMode = .text
    @Published var textMode: AITextMode = .general
    @Published var selectedLevel: AIExperienceLevel = .standard
    /// Bot-only lifecycle (text vs visual). Use `phase.isBusy` instead of a shared `isSending` flag.
    @Published private(set) var phase: BotInteractionPhase = .idle
    @Published var showToast = false
    @Published var toastMessage = ""
    @Published var toastStyle: ToastStyle = .info
    @Published private(set) var revenueUsage: RevenueUsageState?
    @Published private(set) var lastDecision: AIBotDecision?
    @Published private(set) var sessions: [AIScriptHistorySessionSummary] = []
    @Published private(set) var activeSessionID: UUID?
    @Published private(set) var activeSessionTitle: String = AIScriptHistoryStore.defaultSessionTitle
    /// Seitenleiste: Projekt/Assistent des Chats, mit dem eine Frage gesendet wird.
    var workspaceSelectionProvider: (@MainActor (UUID) -> AIWorkspaceSelection?)?

    var quickPrompts: [String] {
        textMode.quickPrompts
    }

    let visualPrompts = [
        AIVisualPrompt(
            label: "Artist Foto",
            prompt: "Generiere ein cineastisches Artist-Foto für Skydown wie ein hochwertiger ARRI-Frame: 35mm Prime, offene Blende um f/1.4, organisches Bokeh, natürliche Tiefenstaffelung, moody Licht, realistisches Editorial-Foto, keine Illustration, kein CGI und kein generischer AI-Look."
        ),
        AIVisualPrompt(
            label: "Cover Art",
            prompt: "Generiere ein quadratisches Cover-Art für einen dunklen Hip-Hop-Release von Skydown mit cineastischer Nachtstimmung und starkem Fokus auf Mood statt Schrift."
        ),
        AIVisualPrompt(
            label: "Release Poster",
            prompt: "Generiere ein vertikales Release-Poster für Skydown, urban, premium, moody, mit Platz für einen künftigen Tracktitel."
        ),
        AIVisualPrompt(
            label: "Story Visual",
            prompt: "Generiere ein starkes 9:16 Story-Visual für einen neuen Skydown Drop, street, cinematic, klarer Fokus und wenig Text im Bild."
        )
    ]

    private let service: AIChatServicing
    /// Freigegebene Person für Bilder (Owner 05.12.2026); nur im Bild-Modus wirksam.
    let personaStore = AIPersonaSelectionStore()
    private let syncService: AIConversationSyncServicing
    private let historyStore: AIScriptHistoryStore
    private var currentUserID: String?
    private var currentUserKey: String?
    private var currentSessionID: UUID?
    private var currentPlanTitle: String = "Free"
    private var currentHistoryRetentionDays: Int = UserRole.user.defaultAIHistoryRetentionDays
    private var conversationRevision = 0
    private var activeRequestTask: Task<Void, Never>?
    private var remoteHydrationTask: Task<Void, Never>?
    let historyWindow: AIConversationHistoryWindow
    let titleStore: AIConversationTitleStore
    private var titleObservation: AnyCancellable?
    private var titleEpoch = UUID().uuidString
    var isHistoryActionBusy: Bool { phase.isBusy || titleStore.state.isPending }
    private var activeRequestContext: InFlightRequestContext?
    #if DEBUG
    private var activeTextTiming: GodaiTextDebugTiming?
    #endif
    private var currentQuotaPlan: UserQuotaPlan = .free
    /// Presentation tier for the assistant label; derived from the plan, never used for authorization.
    var godaiTier: AIGodaiTier { AIGodaiTier(plan: currentQuotaPlan) }

    private struct InFlightRequestContext: Equatable {
        let requestID: UUID
        let conversationRevision: Int
        let userKeyAtSend: String?
        let sessionIDAtSend: UUID?
        let aiLevelAtSend: AIExperienceLevel
    }

    init(
        service: AIChatServicing = FirebaseFunctionsAIChatService(),
        syncService: AIConversationSyncServicing = FirestoreAIConversationSyncService(),
        historyReader: (any AIConversationHistoryReading)? = nil,
        titleWriter: any AIConversationTitleWriting = FirestoreAIConversationTitleWriter()
    ) {
        self.service = service
        self.syncService = syncService
        self.historyWindow = AIConversationHistoryWindow(reader: historyReader)
        self.historyStore = AIScriptHistoryStore.shared
        self.titleStore = AIConversationTitleStore(writer: titleWriter)
        titleObservation = titleStore.objectWillChange.sink { [weak self] _ in self?.objectWillChange.send() }
    }

    deinit {
        activeRequestTask?.cancel()
        remoteHydrationTask?.cancel()
    }

    func configureUser(user: User?) {
        let trimmedUserID = user?.id?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let normalizedUserID = trimmedUserID.isEmpty ? nil : trimmedUserID
        let normalizedUserKey = normalizedUserKey(for: user?.id ?? user?.email)
        personaStore.configure(userID: normalizedUserID)
        if let user {
            currentQuotaPlan = user.resolvedQuotaPlan
            switch user.resolvedQuotaPlan {
            case .studio: currentPlanTitle = "Creator"
            case .creator: currentPlanTitle = "Pro"
            case .internalTeam: currentPlanTitle = "Team"
            case .ownerUnlimited: currentPlanTitle = "Owner"
            default: currentPlanTitle = "Free"
            }
        } else {
            currentQuotaPlan = .free
            currentPlanTitle = "Free"
        }
        currentHistoryRetentionDays = user?.resolvedAIHistoryRetentionDays ?? UserRole.user.defaultAIHistoryRetentionDays
        if !selectedLevel.isAvailable(for: currentQuotaPlan) {
            selectedLevel = .standard
        }
        historyStore.updateRetentionDays(currentHistoryRetentionDays)
        let didChangeIdentity = normalizedUserKey != currentUserKey || normalizedUserID != currentUserID
        if !didChangeIdentity {
            pruneRemoteHistoryIfNeeded()
            return
        }
        invalidateConversation(cancelActiveRequest: true)
        remoteHydrationTask?.cancel()
        conversationDrafts.removeAll()
        transientTurn = nil
        draft = ""; messages = []; revenueUsage = nil; lastDecision = nil
        showToast = false; toastMessage = ""
        currentUserID = normalizedUserID
        currentUserKey = normalizedUserKey
        startRemoteHistoryObservation()
        restoreConversationState()
        prepareRemoteHistoryIfNeeded()
        if normalizedUserID != nil {
            startNewConversation()
        }
    }

    func sendDraft() {
        switch composerMode {
        case .text:
            sendPrompt(draft)
        case .visual:
            generateVisual(draft)
        }
    }

    @discardableResult
    func sendDraftInNewConversation() -> Bool {
        submitComposerDraft(inNewConversation: true)
    }

    @discardableResult
    func submitComposerDraft(inNewConversation: Bool) -> Bool {
        let prompt = draft
        let trimmedPrompt = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedPrompt.isEmpty, !isHistoryActionBusy else { return false }
        guard selectedLevel.isAvailable(for: currentQuotaPlan) else {
            showUserToast(AIExperienceLevel.unavailableMessage, style: .info)
            return false
        }
        if inNewConversation { startNewConversation() }
        switch composerMode {
        case .text:
            sendPrompt(prompt)
        case .visual:
            generateVisual(prompt)
        }
        return true
    }

    func sendTextFollowUp() {
        sendPrompt(draft)
    }

    /// Invalidates callbacks before cancelling, so late deltas cannot revive the request.
    func stopResponse() {
        guard phase.isBusy else { return }
        invalidateConversation(cancelActiveRequest: true)
        if draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, let transientTurn {
            draft = transientTurn.prompt
            composerMode = transientTurn.mode
        }
        let notice = AppLocalized.text("ai.response.stopped", fallback: "Antwort gestoppt")
        for index in messages.indices where messages[index].isStreaming {
            messages[index].text += messages[index].text.isEmpty ? notice : "\n\n[\(notice)]"
            messages[index].isStreaming = false
        }
        phase = draft.isEmpty ? .idle : .typing
    }

    var isCurrentTextFollowUpSendable: Bool {
        !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
            !phase.isBusy &&
            selectedLevel.isAvailable(for: currentQuotaPlan)
    }

    func sendPrompt(_ prompt: String) {
        let trimmedPrompt = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedPrompt.isEmpty, !isHistoryActionBusy else { return }
        guard trimmedPrompt.count <= AITextContextBuilder.maximumUserCharacters else {
            showUserToast(AppLocalized.text("ai.prompt.too_long", fallback: "Bitte kürze deine Anfrage auf höchstens 10.000 Zeichen."), style: .info)
            return
        }
        guard selectedLevel.isAvailable(for: currentQuotaPlan) else {
            showUserToast(AIExperienceLevel.unavailableMessage, style: .info)
            return
        }
        #if DEBUG
        let timing = GodaiTextDebugTiming(streaming: service.textDelivery == .streaming)
        #endif
        let sessionID = refreshConversationMetadata()
        phase = .sending
        lastDecision = nil

        let history = buildHistoryContext()
        let assistantID = stageTurn(prompt: trimmedPrompt, mode: .text)
        let levelAtSend = selectedLevel
        let modeAtSend = textMode.rawValue
        let workspaceAtSend = workspaceSelectionProvider?(sessionID)
        let requestContext = makeRequestContext()
        draft = ""
        phase = .sending
        #if DEBUG
        timing.markFeedback()
        activeTextTiming = timing
        #endif

        activeRequestContext = requestContext
        activeRequestTask?.cancel()
        activeRequestTask = Task { @MainActor [weak self] in
            guard let self else { return }
            do {
                let result = try await service.generateText(
                    prompt: try buildPrompt(for: trimmedPrompt, history: history),
                    mode: modeAtSend,
                    aiLevel: levelAtSend.rawValue,
                    workspace: workspaceAtSend,
                    onPartial: { [weak self] partial in
                        guard let self, self.isRequestContextValid(requestContext) else { return }
                        guard !partial.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
                        let streaming = self.service.textDelivery.isStreamingUpdate(partial)
                        if streaming { self.phase = .streaming }
                        self.updateAssistantMessage(id: assistantID, text: partial, isStreaming: streaming)
                        #if DEBUG
                        if streaming { self.activeTextTiming?.markFirstText(source: .delta) }
                        #endif
                    }
                )
                guard isRequestContextValid(requestContext) else { releaseStaleRequest(requestContext, assistantID: assistantID); return }
                historyStore.updateRetentionDays(result.historyRetentionDays)
                applyUsage(result.usage)
                lastDecision = result.decision

                updateAssistantMessage(
                    id: assistantID,
                    text: result.text,
                    isStreaming: false
                )
                #if DEBUG
                let resultPhase = resolvedTerminalPhase(for: result.decision)
                if resultPhase != .blocked, resultPhase != .retryable,
                   !result.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    activeTextTiming?.markFirstText(source: .final)
                }
                #endif
                let terminalPhase = resolvedTerminalPhase(for: result.decision)
                if terminalPhase != .blocked, terminalPhase != .retryable, let savedResult = historyStore.saveEntry(
                    userKey: requestContext.userKeyAtSend,
                    source: .bot,
                    sessionID: requestContext.sessionIDAtSend,
                    prompt: trimmedPrompt,
                    response: result.text
                ) {
                    syncSavedEntryToRemote(savedResult)
                    transientTurn = nil
                }
                refreshConversationMetadata(preferredSessionID: requestContext.sessionIDAtSend)
                draft = terminalPhase.draftAfterResponse(current: draft, submitted: trimmedPrompt)
                phase = terminalPhase
                #if DEBUG
                finishTextTiming(.init(phase: terminalPhase, failedRequest: false))
                #endif
                clearActiveRequestIfNeeded(requestContext)
            } catch {
                if error is CancellationError || Task.isCancelled {
                    clearActiveRequestIfNeeded(requestContext)
                    return
                }
                guard isRequestContextValid(requestContext) else { releaseStaleRequest(requestContext, assistantID: assistantID); return }
                // A half-streamed answer stays; only a short note follows (Owner 04.12.: „stabil, keine Wartezeiten“).
                let partial = messages.first { $0.id == assistantID }?.text.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                let assistantText = partial.isEmpty ? userFacingErrorMessage(for: error)
                    : partial + "\n\n" + AppLocalized.text("ai.reply.interrupted", fallback: "Answer interrupted.")
                lastDecision = decision(for: error)
                if draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { draft = trimmedPrompt }
                phase = resolvedTerminalPhase(for: lastDecision)
                updateAssistantMessage(id: assistantID, text: assistantText, isStreaming: false)
                refreshConversationMetadata(preferredSessionID: requestContext.sessionIDAtSend)
                if partial.isEmpty { showUserToast(userFacingErrorMessage(for: error), style: .error) }
                #if DEBUG
                finishTextTiming(.init(phase: phase, failedRequest: true))
                #endif
                clearActiveRequestIfNeeded(requestContext)
            }
        }
    }

    func generateVisual(_ prompt: String) {
        let trimmedPrompt = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedPrompt.isEmpty, !phase.isBusy, !isHistoryActionBusy else { return }
        guard selectedLevel.isAvailable(for: currentQuotaPlan) else {
            showUserToast(AIExperienceLevel.unavailableMessage, style: .info)
            return
        }
        refreshConversationMetadata()
        phase = .sending
        lastDecision = nil

        let assistantID = stageTurn(prompt: trimmedPrompt, mode: .visual)
        let levelAtSend = selectedLevel
        let personaAtSend = personaStore.selected
        let visualPromptAtSend = personaAtSend == nil ? buildVisualPrompt(for: trimmedPrompt) : trimmedPrompt
        let requestContext = makeRequestContext()
        draft = ""
        phase = .toolPending

        activeRequestContext = requestContext
        activeRequestTask?.cancel()
        activeRequestTask = Task { @MainActor [weak self] in
            guard let self else { return }
            do {
                // Mit Person geht nur die Szene mit; das Gesicht kommt serverseitig aus der freigegebenen Referenz.
                let result = try await service.generateVisual(
                    prompt: visualPromptAtSend,
                    aiLevel: levelAtSend.rawValue,
                    personaID: personaAtSend?.id
                )
                guard isRequestContextValid(requestContext) else { releaseStaleRequest(requestContext, assistantID: assistantID); return }
                historyStore.updateRetentionDays(result.historyRetentionDays)
                applyUsage(result.usage)
                lastDecision = result.decision
                updateAssistantMessage(
                    id: assistantID,
                    text: result.text,
                    isStreaming: false,
                    imageData: result.imageData
                )
                let terminalPhase = resolvedTerminalPhase(for: result.decision)
                if terminalPhase != .blocked, terminalPhase != .retryable, let savedResult = historyStore.saveEntry(
                    userKey: requestContext.userKeyAtSend,
                    source: .bot,
                    sessionID: requestContext.sessionIDAtSend,
                    prompt: trimmedPrompt,
                    response: result.text,
                    imageData: result.imageData
                ) {
                    syncSavedEntryToRemote(savedResult)
                    transientTurn = nil
                }
                refreshConversationMetadata(preferredSessionID: requestContext.sessionIDAtSend)
                draft = terminalPhase.draftAfterResponse(current: draft, submitted: trimmedPrompt)
                phase = terminalPhase
                clearActiveRequestIfNeeded(requestContext)
            } catch {
                if error is CancellationError || Task.isCancelled {
                    clearActiveRequestIfNeeded(requestContext)
                    return
                }
                guard isRequestContextValid(requestContext) else { releaseStaleRequest(requestContext, assistantID: assistantID); return }
                let assistantText = userFacingErrorMessage(for: error)
                lastDecision = decision(for: error)
                if draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { draft = trimmedPrompt }
                phase = resolvedTerminalPhase(for: lastDecision)
                updateAssistantMessage(id: assistantID, text: assistantText, isStreaming: false)
                refreshConversationMetadata(preferredSessionID: requestContext.sessionIDAtSend)
                showUserToast(userFacingErrorMessage(for: error), style: .error)
                clearActiveRequestIfNeeded(requestContext)
            }
        }
    }

    func resetConversation() {
        startNewConversation()
    }

    func startNewConversation() {
        guard !phase.isBusy, !titleStore.state.isPending else { return }
        keepDraftBeforeLeaving()
        invalidateConversation(cancelActiveRequest: true)
        messages = []
        lastDecision = nil
        // Kein Verlauf voller leerer „Neuer Chat“-Einträge (Owner 04.12.): Ein Chat behält den Standardtitel nur,
        // solange er nie eine Nachricht hatte (die erste Frage benennt ihn). Ein solcher leerer Chat wird
        // wiederverwendet statt bei jedem Start einen weiteren anzulegen; neu angelegte bleiben lokal, bis die
        // erste Nachricht gespeichert ist (das Speichern synchronisiert die Sitzung mit).
        let newSession = historyStore.sessionRecords(for: currentUserKey, source: .bot).first {
            $0.title == AIScriptHistoryStore.defaultSessionTitle &&
                conversationDrafts[$0.id] == nil &&
                historyStore.entries(for: currentUserKey, source: .bot, sessionID: $0.id).isEmpty
        } ?? historyStore.createSession(
            userKey: currentUserKey,
            source: .bot,
            title: AIScriptHistoryStore.defaultSessionTitle
        )
        currentSessionID = newSession.id
        loadConversationDraft(newSession.id)
        historyWindow.selectSession(newSession.id)
        refreshConversationMetadata(preferredSessionID: newSession.id)
        phase = draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? .idle : .typing
    }

    @discardableResult
    func openConversation(_ sessionID: UUID) -> Bool {
        guard !phase.isBusy, !isHistoryActionBusy, sessions.contains(where: { $0.id == sessionID }),
              historyStore.sessionSummaries(for: currentUserKey, source: .bot).contains(where: { $0.id == sessionID }) else { return false }
        if currentSessionID == sessionID { return true }
        keepDraftBeforeLeaving()
        invalidateConversation(cancelActiveRequest: true)
        lastDecision = nil
        restoreConversationState(preferredSessionID: sessionID)
        loadConversationDraft(sessionID)
        return currentSessionID == sessionID
    }

    func refreshActiveConversation() {
        guard !phase.isBusy, !isHistoryActionBusy else { return }
        invalidateConversation(cancelActiveRequest: true)
        lastDecision = nil
        restoreConversationState(preferredSessionID: currentSessionID)
        historyWindow.reload()
    }

    func renameActiveConversation(_ title: String, expectedTitle: String, expectedSessionID: UUID, epoch: String) async -> AIConversationTitleWriteResult? {
        guard !isHistoryActionBusy, titleEpoch == epoch, let target = titleTarget,
              target.sessionID == expectedSessionID,
              sessions.contains(where: { $0.id == target.sessionID }) else { return nil }
        titleStore.activate(target)
        let result = await titleStore.rename(target: target, expectedTitle: expectedTitle, title: title,
            online: NetworkStatusMonitor.shared.isOnline)
        guard titleTarget == target else { return nil }
        if case .confirmed(let receipt) = result {
            historyStore.applyServerTitle(userKey: currentUserKey, source: .bot, sessionID: target.sessionID, receipt: receipt)
            refreshConversationMetadata(preferredSessionID: target.sessionID)
        } else if case .conflict(let receipt?) = result {
            // Show the verified cloud title without accepting or overwriting the edited draft.
            historyStore.applyServerTitle(userKey: currentUserKey, source: .bot, sessionID: target.sessionID, receipt: receipt)
            refreshConversationMetadata(preferredSessionID: target.sessionID)
        }
        return result
    }

    @discardableResult
    func deleteActiveConversation() -> Bool {
        guard !isHistoryActionBusy, let currentSessionID,
              sessions.contains(where: { $0.id == currentSessionID }) else { return false }
        return deleteConversation(currentSessionID)
    }

    /// Löscht einen beliebigen Chat aus dem Verlauf; der offene Chat bleibt offen, wenn ein anderer gelöscht wird.
    @discardableResult
    func deleteConversation(_ sessionID: UUID) -> Bool {
        guard !isHistoryActionBusy, sessions.contains(where: { $0.id == sessionID }) else { return false }
        let isActive = sessionID == currentSessionID
        conversationDrafts.removeValue(forKey: sessionID)
        if isActive { invalidateConversation(cancelActiveRequest: true) }
        historyWindow.excludeSession(sessionID)
        historyStore.deleteSession(userKey: currentUserKey, source: .bot, sessionID: sessionID)
        if isActive {
            transientTurn = nil
            draft = ""
            messages = []
            lastDecision = nil
            restoreConversationState()
            if let currentSessionID { loadConversationDraft(currentSessionID) }
        } else {
            refreshConversationMetadata(preferredSessionID: currentSessionID)
        }
        deleteSessionFromRemote(sessionID)
        return true
    }

    /// „Alle Chats löschen“ (Owner 04.12.): lokal sofort, in der Cloud auch die nicht geladenen Chats.
    @discardableResult
    func deleteAllConversations() -> Bool {
        guard !isHistoryActionBusy else { return false }
        invalidateConversation(cancelActiveRequest: true)
        conversationDrafts.removeAll()
        transientTurn = nil
        draft = ""
        for session in historyStore.sessionRecords(for: currentUserKey, source: .bot) {
            historyWindow.excludeSession(session.id)
            historyStore.deleteSession(userKey: currentUserKey, source: .bot, sessionID: session.id)
        }
        messages = []
        lastDecision = nil
        restoreConversationState()
        guard let currentUserID else { return true }
        let userKey = currentUserKey
        Task { @MainActor [weak self] in
            guard let self else { return }
            do {
                try await syncService.deleteAllSessions(userID: currentUserID, source: .bot)
            } catch {
                guard self.currentUserID == currentUserID, self.currentUserKey == userKey else { return }
                historyWindow.reload()
                showUserToast(AppLocalized.text("ai.history.delete_error", fallback: "Chat deletion could not be confirmed. Please reload your history."), style: .error)
            }
        }
        return true
    }

    private func updateAssistantMessage(id: UUID, text: String, isStreaming: Bool, imageData: Data? = nil) {
        guard let index = messages.firstIndex(where: { $0.id == id }) else { return }
        messages[index].text = text
        messages[index].isStreaming = isStreaming
        messages[index].imageData = imageData ?? messages[index].imageData
    }

    private func stageTurn(prompt: String, mode: AIComposerMode) -> UUID {
        let previous = transientTurn
        if let previous { messages.removeAll { previous.contains($0.id) } }
        let same = previous?.prompt == prompt && previous?.mode == mode
        let turn = GodaiTransientTurn(prompt: prompt, mode: mode,
            userID: (same ? previous?.userID : nil) ?? UUID(),
            assistantID: (same ? previous?.assistantID : nil) ?? UUID())
        transientTurn = turn
        messages.append(AIChatMessage(id: turn.userID, role: .user, text: prompt))
        messages.append(AIChatMessage(id: turn.assistantID, role: .assistant, text: "", isStreaming: true))
        return turn.assistantID
    }

    private func keepDraftBeforeLeaving() {
        if let currentSessionID {
            conversationDrafts[currentSessionID] = draft.isEmpty ? nil : .init(text: draft, mode: composerMode)
        }
        transientTurn = nil
    }

    private func loadConversationDraft(_ sessionID: UUID) {
        let saved = conversationDrafts.removeValue(forKey: sessionID)
        draft = saved?.text ?? ""
        if let saved { composerMode = saved.mode }
        phase = draft.isEmpty ? .idle : .typing
    }

    private func makeRequestContext() -> InFlightRequestContext {
        InFlightRequestContext(
            requestID: UUID(),
            conversationRevision: conversationRevision,
            userKeyAtSend: currentUserKey,
            sessionIDAtSend: currentSessionID,
            aiLevelAtSend: selectedLevel
        )
    }

    private func isRequestContextValid(_ context: InFlightRequestContext) -> Bool {
        activeRequestContext == context &&
        context.conversationRevision == conversationRevision &&
        context.userKeyAtSend == currentUserKey &&
        context.sessionIDAtSend == currentSessionID &&
        context.aiLevelAtSend == selectedLevel
    }

    /// The context drifted (level, session) while this request was still the active one: never leave the composer busy.
    private func releaseStaleRequest(_ context: InFlightRequestContext, assistantID: UUID) {
        guard activeRequestContext == context else { return }
        if let text = messages.first(where: { $0.id == assistantID })?.text {
            updateAssistantMessage(id: assistantID, text: text, isStreaming: false)
        }
        clearActiveRequestIfNeeded(context)
        if phase.isBusy {
            if draft.isEmpty, let transientTurn { draft = transientTurn.prompt }
            phase = .retryable
        }
    }

    private func clearActiveRequestIfNeeded(_ context: InFlightRequestContext) {
        guard activeRequestContext == context else { return }
        #if DEBUG
        finishTextTiming(.cancelled)
        #endif
        activeRequestContext = nil
        activeRequestTask = nil
    }

    private func invalidateConversation(cancelActiveRequest: Bool) {
        if cancelActiveRequest {
            #if DEBUG
            finishTextTiming(.cancelled)
            #endif
            activeRequestTask?.cancel()
            activeRequestTask = nil
            activeRequestContext = nil
        }
        conversationRevision += 1
        titleStore.activate(titleTarget)
    }

    #if DEBUG
    private func finishTextTiming(_ outcome: GodaiTextDebugTiming.Outcome) {
        let timing = activeTextTiming
        activeTextTiming = nil
        timing?.finish(outcome)
    }
    #endif

    private func buildPrompt(for userPrompt: String, history: [String]) throws -> String {
        try AITextContextBuilder.build(userPrompt: userPrompt, historyMessages: history)
    }

    private func restoreConversationState(preferredSessionID: UUID? = nil) {
        let session = historyStore.ensureSession(
            userKey: currentUserKey,
            source: .bot,
            preferredSessionID: preferredSessionID
        )
        currentSessionID = session.id
        historyWindow.selectSession(session.id)
        refreshConversationMetadata(preferredSessionID: session.id)
        let restoredEntries = historyStore.entries(
            for: currentUserKey,
            source: .bot,
            sessionID: session.id
        ).reversed()
        let provisional = messages.filter { transientTurn?.contains($0.id) == true }
        messages = restoredEntries.flatMap { entry in
            [
                AIChatMessage(id: entry.id, role: .user, text: entry.prompt),
                AIChatMessage(
                    id: AIHistoryMessageID.assistant(for: entry.id),
                    role: .assistant,
                    text: entry.response,
                    imageData: historyStore.imageData(for: entry)
                )
            ]
        } + provisional
        if provisional.isEmpty {
            phase = draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? .idle : .typing
        }
    }

    @discardableResult
    private func refreshConversationMetadata(preferredSessionID: UUID? = nil) -> UUID {
        let session = historyStore.ensureSession(
            userKey: currentUserKey,
            source: .bot,
            preferredSessionID: preferredSessionID ?? currentSessionID
        )
        currentSessionID = session.id
        activeSessionID = session.id
        activeSessionTitle = session.title
        sessions = historyStore.sessionSummaries(for: currentUserKey, source: .bot)
        titleStore.activate(titleTarget)
        return session.id
    }

    func bindTitleEpoch(_ epoch: String) {
        guard titleEpoch != epoch else { return }
        titleEpoch = epoch
        titleStore.activate(titleTarget)
    }
    private var titleTarget: AIConversationTitleTarget? {
        guard let currentUserID, let currentSessionID else { return nil }
        return .init(userID: currentUserID, source: "bot", sessionID: currentSessionID,
            epoch: titleEpoch, conversationRevision: conversationRevision)
    }

    private func buildHistoryContext() -> [String] {
        let relevantMessages = messages.filter { transientTurn?.contains($0.id) != true }.suffix(12)

        return relevantMessages
            .map { message in
                let prefix = message.role == .user ? "Nutzer" : "Bot"
                return "\(prefix): \(message.text)"
            }
    }

    private func normalizedUserKey(for userKey: String?) -> String? {
        let trimmed = userKey?.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed?.isEmpty == false ? trimmed : nil
    }

    private func buildVisualPrompt(for userPrompt: String) -> String {
        let referenceContext = AIVisualReferenceLibraryStore.promptContext()?
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard let referenceContext, !referenceContext.isEmpty else {
            return userPrompt
        }

        return """
        \(referenceContext)

        \(userPrompt)
        """
    }

    private func showUserToast(_ message: String, style: ToastStyle) {
        toastMessage = message
        toastStyle = style
        showToast = true
    }

    private func prepareRemoteHistoryIfNeeded() {
        remoteHydrationTask?.cancel()
        guard let currentUserID else { return }

        let source: AIScriptHistorySource = .bot
        let userID = currentUserID
        let userKey = currentUserKey
        let retentionDays = currentHistoryRetentionDays

        let localSessions = historyStore.sessionRecords(for: userKey, source: source)
        let localEntries = historyStore.entries(for: userKey, source: source)

        remoteHydrationTask = Task { @MainActor [weak self] in
            guard let self else { return }
            do {
                try await syncService.migrateLocalHistoryIfRemoteEmpty(
                    userID: userID,
                    source: source,
                    localSessions: localSessions,
                    localEntries: localEntries
                )
                try? await syncService.pruneHistory(
                    userID: userID,
                    source: source,
                    retentionDays: retentionDays
                )
                // Bounded listeners already observe migration writes. Do not restart them after maintenance.
            } catch {
                // Keep local history as fallback when remote sync is unavailable.
            }
        }
    }

    private func startRemoteHistoryObservation() {
        let userID = currentUserID
        let userKey = currentUserKey
        historyWindow.activate(userID: userID, source: .bot) { [weak self] snapshot in
            guard let self, self.currentUserID == userID, self.currentUserKey == userKey else { return }
            self.applyRemoteSnapshot(snapshot, userKey: userKey)
        }
    }

    private func applyRemoteSnapshot(_ snapshot: AIScriptHistoryRemoteSnapshot, userKey: String?) {
        let overrides = snapshot.sessions.compactMap { session -> (UUID, AIConversationTitleReceipt)? in
            titleStore.remoteTitle(sessionID: session.id, source: "bot", title: session.title,
                updatedAt: session.updatedAt, trusted: !historyWindow.isCached).map { (session.id, $0) }
        }
        historyStore.mergeRemotePage(
            userKey: userKey,
            source: .bot,
            sessions: snapshot.sessions,
            entries: snapshot.entries
        )
        for (id, receipt) in overrides { historyStore.applyServerTitle(userKey: userKey, source: .bot, sessionID: id, receipt: receipt) }

        if phase.isBusy {
            refreshConversationMetadata(preferredSessionID: currentSessionID)
        } else {
            restoreConversationState(preferredSessionID: currentSessionID)
        }
    }

    private func syncSessionToRemote(_ session: AIScriptHistorySession) {
        guard let currentUserID else { return }
        let retentionDays = currentHistoryRetentionDays
        Task { @MainActor in
            do {
                try await syncService.upsertSession(userID: currentUserID, session: session)
                try? await syncService.pruneHistory(userID: currentUserID, source: .bot, retentionDays: retentionDays)
            } catch {
                // Local cache stays authoritative until the next successful sync.
            }
        }
    }

    private func syncSavedEntryToRemote(_ saveResult: AIScriptHistorySaveResult) {
        guard let currentUserID else { return }
        let retentionDays = currentHistoryRetentionDays
        Task { @MainActor in
            do {
                try await syncService.upsertSession(userID: currentUserID, session: saveResult.session, expectedAutoTitle: saveResult.expectedAutoTitle)
                try await syncService.upsertEntry(userID: currentUserID, entry: saveResult.entry)
                try? await syncService.pruneHistory(userID: currentUserID, source: .bot, retentionDays: retentionDays)
            } catch {
                // Local cache stays authoritative until the next successful sync.
            }
        }
    }

    private func deleteSessionFromRemote(_ sessionID: UUID) {
        guard let currentUserID else { return }
        let userKey = currentUserKey
        Task { @MainActor [weak self] in
            guard let self else { return }
            do {
                try await syncService.deleteSession(userID: currentUserID, sessionID: sessionID)
            } catch {
                guard self.currentUserID == currentUserID, self.currentUserKey == userKey else { return }
                historyWindow.allowSession(sessionID)
                historyWindow.reload()
                showUserToast(AppLocalized.text("ai.history.delete_error", fallback: "Chat deletion could not be confirmed. Please reload your history."), style: .error)
            }
        }
    }

    private func pruneRemoteHistoryIfNeeded() {
        guard let currentUserID else { return }
        let retentionDays = currentHistoryRetentionDays
        Task { @MainActor in
            try? await syncService.pruneHistory(
                userID: currentUserID,
                source: .bot,
                retentionDays: retentionDays
            )
        }
    }

    func showToastMessage(_ message: String, style: ToastStyle) {
        showUserToast(message, style: style)
    }

    private func applyUsage(_ usage: AIUsageSnapshot?) {
        guard let usage else { return }
        revenueUsage = RevenueUsageState(
            planTitle: currentPlanTitle,
            remaining: max(usage.remainingForKind, 0),
            limit: max(usage.limitForKind, 0),
            warningLevel: usage.warningLevel,
            userFacingReason: usage.userFacingReason,
            suggestedUpgrade: usage.suggestedUpgrade,
            resetHint: usage.resetHint,
            retryAfterSeconds: usage.retryAfterSeconds,
            lowerCostOption: usage.lowerCostOption,
            unit: usage.usageUnit,
            period: usage.creditPeriod
        )
    }

    private func resolvedTerminalPhase(for decision: AIBotDecision?) -> BotInteractionPhase {
        guard let decision else { return .complete }
        if decision.ownerDiagnosticActive {
            return .ownerDiagnostic
        }

        switch decision.state {
        case "faq_answer":
            return .faqAnswer
        case "degraded":
            return .degraded
        case "blocked":
            return .blocked
        case "retryable":
            return .retryable
        default:
            return .complete
        }
    }

    private func decision(for error: Error) -> AIBotDecision {
        let nsError = error as NSError
        let description = userFacingErrorMessage(for: error)

        if nsError.domain == FunctionsErrorDomain,
           let code = FunctionsErrorCode(rawValue: nsError.code) {
            switch code {
            case .unavailable, .deadlineExceeded, .internal:
                return AIBotDecision(
                    state: "retryable",
                    route: composerMode == .visual ? "visual" : "assistant",
                    topic: "",
                    summary: "Antwort ist aktuell retrybar.",
                    promptVersion: "",
                    qualityMode: "",
                    faqMode: "",
                    ownerMode: "",
                    answerLength: "",
                    personalityStyle: "",
                    loggingLevel: "",
                    diagnosticsMode: "",
                    ownerDiagnosticActive: false,
                    selectedModel: "",
                    selectedProvider: "",
                    fallbackActivated: false,
                    fallbackReason: "",
                    responseLimited: false,
                    responseLimitReason: "",
                    blocked: false,
                    blockReason: "",
                    retryable: true,
                    retryReason: description,
                    trace: [description]
                )
            default:
                return AIBotDecision(
                    state: "blocked",
                    route: composerMode == .visual ? "visual" : "assistant",
                    topic: "",
                    summary: "Antwort wurde blockiert oder gestoppt.",
                    promptVersion: "",
                    qualityMode: "",
                    faqMode: "",
                    ownerMode: "",
                    answerLength: "",
                    personalityStyle: "",
                    loggingLevel: "",
                    diagnosticsMode: "",
                    ownerDiagnosticActive: false,
                    selectedModel: "",
                    selectedProvider: "",
                    fallbackActivated: false,
                    fallbackReason: "",
                    responseLimited: false,
                    responseLimitReason: "",
                    blocked: true,
                    blockReason: description,
                    retryable: false,
                    retryReason: "",
                    trace: [description]
                )
            }
        }

        return AIBotDecision(
            state: "retryable",
            route: composerMode == .visual ? "visual" : "assistant",
            topic: "",
            summary: "Antwort ist aktuell retrybar.",
            promptVersion: "",
            qualityMode: "",
            faqMode: "",
            ownerMode: "",
            answerLength: "",
            personalityStyle: "",
            loggingLevel: "",
            diagnosticsMode: "",
            ownerDiagnosticActive: false,
            selectedModel: "",
            selectedProvider: "",
            fallbackActivated: false,
            fallbackReason: "",
            responseLimited: false,
            responseLimitReason: "",
            blocked: false,
            blockReason: "",
            retryable: true,
            retryReason: description,
            trace: [description]
        )
    }

    private func userFacingErrorMessage(for error: Error) -> String {
        if let personaError = error as? AIPersonaError { return personaError.localizedDescription }
        if let key = AICallableErrorMessage.localizationKey(for: error) {
            return AppLocalized.text(key, fallback: "Die KI-Anfrage konnte nicht abgeschlossen werden.")
        }
        if let serviceError = error as? AIChatServiceError {
            return serviceError.errorDescription ?? "Der Skydown Bot ist gerade kurz pausiert."
        }

        let nsError = error as NSError

        if nsError.domain == FunctionsErrorDomain,
           let code = FunctionsErrorCode(rawValue: nsError.code) {
            switch code {
            case .notFound, .unimplemented:
                return "Dieser Bot-Bereich wird gerade vorbereitet."
            case .unavailable:
                return "Der Skydown Bot ist gerade kurz nicht erreichbar."
            case .deadlineExceeded:
                return "Die Antwort dauert gerade länger als gewohnt."
            case .resourceExhausted:
                return AIExperienceLevel.resourceExhaustedUserMessage(from: error)
            case .failedPrecondition:
                if nsError.localizedDescription.localizedCaseInsensitiveContains("App Check") {
                    return "Der Sicherheitscheck läuft noch. Bitte kurz erneut versuchen."
                }
                return "Die KI ist gerade noch nicht voll bereit. Bitte in einem Moment erneut versuchen."
            case .permissionDenied:
                return AIExperienceLevel.unavailableMessage
            case .unauthenticated:
                return "Bitte melde dich erneut an und versuch es noch einmal."
            case .invalidArgument:
                return "Die Anfrage braucht noch etwas mehr Kontext."
            case .internal:
                if nsError.localizedDescription.localizedCaseInsensitiveContains("server responded with an error") {
                    return "Der Visual-Server antwortet gerade unruhig. Bitte kurz erneut versuchen."
                }
                return "Der Visual-Server antwortet gerade unruhig. Bitte kurz erneut versuchen."
            default:
                break
            }
        }

        if nsError.localizedDescription.localizedCaseInsensitiveContains("server responded with an error") {
            return "Der Visual-Server antwortet gerade unruhig. Bitte kurz erneut versuchen."
        }

        return "Der Skydown Bot ist gerade kurz pausiert. Bitte in einem Moment erneut versuchen."
    }
}
