package com.nash.skyos.ui.viewmodel
import com.nash.skyos.ui.model.forAccountChange

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.google.firebase.firestore.ListenerRegistration
import com.google.firebase.functions.FirebaseFunctionsException
import com.nash.skyos.R
import com.nash.skyos.data.AiConversationHistorySession
import com.nash.skyos.data.AiConversationHistorySource
import com.nash.skyos.data.AiConversationHistoryStore
import com.nash.skyos.data.AiConversationHistorySaveResult
import com.nash.skyos.data.AiConversationSyncRepository
import com.nash.skyos.data.AiVisualReferenceLibraryPreferences
import com.nash.skyos.data.AppContainer
import com.nash.skyos.data.AppFeatureFlagsStore
import com.nash.skyos.data.AppTextResolver
import com.nash.skyos.ui.model.AiComposerMode
import com.nash.skyos.ui.model.AiExperienceLevel
import com.nash.skyos.ui.model.AiMessage
import com.nash.skyos.ui.model.AiMessageRole
import com.nash.skyos.ui.model.AiTextMode
import com.nash.skyos.ui.model.AiUiState
import com.nash.skyos.ui.model.BotInteractionPhase
import com.skydown.shared.model.User
import com.skydown.shared.model.UserQuotaPlan
import com.skydown.shared.model.UserRole
import com.skydown.shared.model.resolvedAiHistoryRetentionDays
import com.skydown.shared.model.resolvedQuotaPlan
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.Job
import com.nash.skyos.data.AiTextContextBuilder
import com.nash.skyos.data.AiTextService
import com.nash.skyos.data.AiCallableErrorMessage
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.collect
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

class AiViewModel(
    private val aiChatClient: AiTextService = AppContainer.aiChatClient,
) : ViewModel() {
    private val aiImageClient = AppContainer.aiImageClient
    private val syncRepository = AiConversationSyncRepository()
    private val _uiState = MutableStateFlow(AiUiState())
    val uiState: StateFlow<AiUiState> = _uiState.asStateFlow()

    private var currentUserId: String? = null
    private var currentUserKey: String? = null
    private var currentQuotaPlan: UserQuotaPlan = UserQuotaPlan.Free
    private var currentHistoryRetentionDays: Int = UserRole.User.defaultAiHistoryRetentionDays
    private var currentSessionId: String? = null
    private var conversationRevision = 0
    private var activeRequestJob: Job? = null
    private var remoteHydrationJob: Job? = null
    private var remoteHistoryListener: ListenerRegistration? = null
    private var activeRequestContext: InFlightRequestContext? = null
    private var activeTextTiming: AiTextTiming? = null
    private var transientTurn: com.nash.skyos.ui.model.GodaiTransientTurn? = null
    private val conversationDrafts = mutableMapOf<String, com.nash.skyos.ui.model.GodaiConversationDraft>()
    /** Freigegebene Person für Bilder (Owner 05.12.2026); nur im Bild-Modus wirksam. */
    val personaSelection = AiPersonaSelectionController(viewModelScope)
    /** Seitenleiste: Projekt/Assistent des Chats, mit dem eine Frage gesendet wird. */
    var workspaceSelectionProvider: ((String) -> com.nash.skyos.data.AiWorkspaceSelection?)? = null

    private data class InFlightRequestContext(
        val requestId: String,
        val conversationRevision: Int,
        val userKeyAtSend: String?,
        val sessionIdAtSend: String,
        val aiLevelAtSend: AiExperienceLevel,
    )

    init {
        viewModelScope.launch {
            AppContainer.aiEnabled.collect { isEnabled ->
                _uiState.update { it.copy(isAiEnabled = isEnabled) }
            }
        }

        viewModelScope.launch {
            AppContainer.currentUser.collect { user ->
                currentHistoryRetentionDays =
                    user?.resolvedAiHistoryRetentionDays ?: UserRole.User.defaultAiHistoryRetentionDays
                AiConversationHistoryStore.updateRetentionDays(currentHistoryRetentionDays)
                val userKey = normalizeUserKey(user)
                val userId = user?.id?.takeIf { it.isNotBlank() }
                personaSelection.configure(userId)
                val quotaPlan = user?.resolvedQuotaPlan ?: UserQuotaPlan.Free
                currentQuotaPlan = quotaPlan
                val planLabel = when (quotaPlan) {
                    UserQuotaPlan.Studio -> "Creator"
                    UserQuotaPlan.Creator -> "Pro"
                    UserQuotaPlan.InternalTeam -> "Team"
                    UserQuotaPlan.OwnerUnlimited -> "Owner"
                    UserQuotaPlan.Free -> "Free"
                }
                _uiState.update {
                    it.copy(
                        planLabel = planLabel,
                        godaiTier = com.nash.skyos.ui.model.AiGodaiTier.from(quotaPlan),
                        selectedLevel = if (it.selectedLevel.isAvailableFor(quotaPlan)) {
                            it.selectedLevel
                        } else {
                            AiExperienceLevel.Standard
                        },
                    )
                }
                if (userKey != currentUserKey || userId != currentUserId) {
                    invalidateConversation(cancelActiveRequest = true)
                    conversationDrafts.clear()
                    transientTurn = null
                    _uiState.update { it.forAccountChange(advanceRevision = currentUserKey != null) }
                    remoteHistoryListener?.remove()
                    remoteHistoryListener = null
                    currentUserId = userId
                    currentUserKey = userKey
                    currentSessionId = null
                    restoreHistory()
                    hydrateRemoteHistoryIfNeeded()
                    startRemoteHistoryObservation()
                    // After app relaunch (new process) or account switch: empty composer; past threads stay in the history sheet.
                    if (!userId.isNullOrBlank()) {
                        startNewConversation()
                    }
                } else {
                    refreshSessionState()
                    pruneRemoteHistoryIfNeeded()
                }
            }
        }
    }

    fun updateDraft(draft: String) {
        _uiState.update { state ->
            state.copy(
                draft = draft,
                botPhase = when {
                    state.botPhase.isBusy -> state.botPhase
                    draft.trim().isBlank() && state.botPhase == BotInteractionPhase.Typing -> BotInteractionPhase.Idle
                    draft.trim().isNotBlank() -> BotInteractionPhase.Typing
                    else -> state.botPhase
                },
            )
        }
    }

    fun updateComposerMode(mode: AiComposerMode) {
        _uiState.update { it.copy(composerMode = mode) }
    }

    fun updateTextMode(mode: AiTextMode) {
        _uiState.update { it.copy(textMode = mode) }
    }

    fun updateLevel(level: AiExperienceLevel) {
        _uiState.update { state ->
            if (state.botPhase.isBusy || !level.isAvailableFor(currentQuotaPlan)) {
                state
            } else {
                state.copy(selectedLevel = level)
            }
        }
    }

    fun sendDraft() {
        when (_uiState.value.composerMode) {
            AiComposerMode.Text -> sendPrompt(_uiState.value.draft)
            AiComposerMode.Visual -> generateVisual(_uiState.value.draft)
        }
    }

    fun sendDraftInNewConversation(): Boolean = submitComposerDraft(inNewConversation = true)

    fun submitComposerDraft(inNewConversation: Boolean): Boolean {
        val prompt = _uiState.value.draft
        val trimmedPrompt = prompt.trim()
        if (!isAiRequestAllowed()) return false
        if (trimmedPrompt.isBlank() || _uiState.value.botPhase.isBusy) return false
        val levelAtSend = _uiState.value.selectedLevel
        if (!levelAtSend.isAvailableFor(currentQuotaPlan)) {
            _uiState.update { it.copy(errorMessage = AppTextResolver.string(R.string.ai_level_unavailable)) }
            return false
        }
        if (inNewConversation) startNewConversation()
        when (_uiState.value.composerMode) {
            AiComposerMode.Text -> sendPrompt(prompt)
            AiComposerMode.Visual -> generateVisual(prompt)
        }
        return true
    }

    fun sendTextFollowUp() {
        sendPrompt(_uiState.value.draft)
    }

    fun stopResponse() {
        if (!_uiState.value.botPhase.isBusy) return
        invalidateConversation(cancelActiveRequest = true)
        val notice = AppTextResolver.string(R.string.ai_response_stopped)
        _uiState.update { state ->
            val keptDraft = state.draft.ifBlank { transientTurn?.prompt.orEmpty() }
            state.copy(draft = keptDraft,
                composerMode = if (state.draft.isBlank()) transientTurn?.mode ?: state.composerMode else state.composerMode,
                botPhase = if (keptDraft.isBlank()) BotInteractionPhase.Idle else BotInteractionPhase.Typing,
                messages = state.messages.map { message ->
                if (!message.isStreaming) message else message.copy(
                    text = if (message.text.isBlank()) notice else "${message.text}\n\n[$notice]",
                    isStreaming = false,
                )
            })
        }
    }

    fun canSendTextFollowUp(): Boolean =
        _uiState.value.draft.isNotBlank() &&
            !_uiState.value.botPhase.isBusy &&
            _uiState.value.selectedLevel.isAvailableFor(currentQuotaPlan)

    fun sendPrompt(prompt: String) {
        val trimmedPrompt = prompt.trim()
        if (!isAiRequestAllowed()) return
        if (trimmedPrompt.isBlank() || _uiState.value.botPhase.isBusy) return
        if (trimmedPrompt.length > AiTextContextBuilder.MaximumUserCharacters) {
            _uiState.update { it.copy(errorMessage = AppTextResolver.string(R.string.ai_prompt_too_long)) }
            return
        }

        val levelAtSend = _uiState.value.selectedLevel
        if (!levelAtSend.isAvailableFor(currentQuotaPlan)) {
            _uiState.update { it.copy(errorMessage = AppTextResolver.string(R.string.ai_level_unavailable)) }
            return
        }

        val timing = AiTextTiming.start { aiChatClient.delivery }
        val activeSessionId = refreshSessionState()
        val history = buildHistoryContext()
        val textModeAtSend = _uiState.value.textMode.rawValue
        val requestContext = makeRequestContext(levelAtSend, activeSessionId)
        val workspaceAtSend = workspaceSelectionProvider?.invoke(activeSessionId)

        val assistantMessageId = stageTurn(trimmedPrompt, AiComposerMode.Text, BotInteractionPhase.Sending)

        timing?.feedback()
        activeTextTiming = timing
        activeRequestContext = requestContext
        activeRequestJob?.cancel()
        activeRequestJob = viewModelScope.launch {
            try {
                val result = aiChatClient.generateText(
                    prompt = buildPrompt(trimmedPrompt, history),
                    mode = textModeAtSend,
                    aiLevel = levelAtSend.rawValue,
                    workspace = workspaceAtSend,
                    onPartial = { partial ->
                        if (isRequestContextActive(requestContext) && partial.isNotBlank()) {
                            val streaming = aiChatClient.delivery.isStreamingUpdate(partial)
                            if (streaming) _uiState.update { it.copy(botPhase = BotInteractionPhase.Streaming) }
                            updateAssistantMessage(messageId = assistantMessageId, text = partial, isStreaming = streaming)
                            if (streaming) timing?.firstText(AiTextTiming.Source.Delta)
                        }
                    },
                )
                if (!isRequestContextActive(requestContext)) { releaseStaleRequest(requestContext, assistantMessageId); return@launch }

                AiConversationHistoryStore.updateRetentionDays(result.historyRetentionDays)
                val terminalPhase = resolveTerminalPhase(result.decision)
                val savedResult = if (terminalPhase == BotInteractionPhase.Blocked || terminalPhase == BotInteractionPhase.Retryable) null
                else AiConversationHistoryStore.saveEntry(
                    userKey = requestContext.userKeyAtSend,
                    source = AiConversationHistorySource.Bot,
                    sessionId = requestContext.sessionIdAtSend,
                    prompt = trimmedPrompt,
                    response = result.text,
                )
                savedResult?.let { syncSavedEntryToRemote(it); transientTurn = null }
                refreshSessionState(requestContext.sessionIdAtSend)
                updateAssistantMessage(
                    messageId = assistantMessageId,
                    text = result.text,
                    isStreaming = false,
                )
                if (terminalPhase != BotInteractionPhase.Blocked && terminalPhase != BotInteractionPhase.Retryable &&
                    result.text.isNotBlank()
                ) timing?.firstText(AiTextTiming.Source.Final)
                _uiState.update {
                    it.copy(
                        usageSnapshot = result.usage,
                        lastDecision = result.decision,
                        botPhase = terminalPhase,
                        draft = terminalPhase.draftAfterResponse(it.draft, trimmedPrompt),
                    )
                }
                timing?.finish(when (terminalPhase) {
                    BotInteractionPhase.Blocked -> AiTextTiming.Outcome.Blocked
                    BotInteractionPhase.Retryable -> AiTextTiming.Outcome.Retryable
                    else -> AiTextTiming.Outcome.Completed
                })
            } catch (error: Throwable) {
                if (error is CancellationException) {
                    timing?.finish(AiTextTiming.Outcome.Cancelled)
                    clearActiveRequestIfNeeded(requestContext)
                    return@launch
                }
                if (!isRequestContextActive(requestContext)) { releaseStaleRequest(requestContext, assistantMessageId); return@launch }

                // A half-streamed answer stays; only a short note follows (Owner 04.12.: „stabil, keine Wartezeiten“).
                val partial = _uiState.value.messages.firstOrNull { it.id == assistantMessageId }?.text?.trim().orEmpty()
                val assistantText = if (partial.isEmpty()) userFacingErrorMessage(error)
                    else partial + "\n\n" + AppTextResolver.string(R.string.ai_reply_interrupted)
                val decision = decisionFor(error)
                refreshSessionState(requestContext.sessionIdAtSend)
                updateAssistantMessage(
                    messageId = assistantMessageId,
                    text = assistantText,
                    isStreaming = false,
                )
                _uiState.update {
                    it.copy(
                        botPhase = resolveTerminalPhase(decision),
                        errorMessage = if (partial.isEmpty()) assistantText else null,
                        draft = it.draft.ifBlank { trimmedPrompt },
                        lastDecision = decision,
                    )
                }
                timing?.finish(when {
                    decision.retryable -> AiTextTiming.Outcome.Retryable
                    error is FirebaseFunctionsException && decision.blocked -> AiTextTiming.Outcome.Blocked
                    else -> AiTextTiming.Outcome.Failed
                })
            }
            clearActiveRequestIfNeeded(requestContext)
        }
    }

    fun generateVisual(prompt: String) {
        val trimmedPrompt = prompt.trim()
        if (!isAiRequestAllowed()) return
        if (trimmedPrompt.isBlank() || _uiState.value.botPhase.isBusy) return

        val levelAtSend = _uiState.value.selectedLevel
        if (!levelAtSend.isAvailableFor(currentQuotaPlan)) {
            _uiState.update { it.copy(errorMessage = AppTextResolver.string(R.string.ai_level_unavailable)) }
            return
        }

        val activeSessionId = refreshSessionState()
        val personaAtSend = personaSelection.state.value.selected
        val requestContext = makeRequestContext(levelAtSend, activeSessionId)
        val visualPromptAtSend = if (personaAtSend == null) buildVisualPrompt(trimmedPrompt) else trimmedPrompt
        val assistantMessageId = stageTurn(trimmedPrompt, AiComposerMode.Visual, BotInteractionPhase.ToolPending)

        activeRequestContext = requestContext
        activeRequestJob?.cancel()
        activeRequestJob = viewModelScope.launch {
            try {
                // Mit Person geht nur die Szene mit; das Gesicht kommt serverseitig aus der freigegebenen Referenz.
                val result = aiImageClient.generateVisual(
                    prompt = visualPromptAtSend,
                    aiLevel = levelAtSend.rawValue,
                    personaId = personaAtSend?.id,
                )
                if (!isRequestContextActive(requestContext)) { releaseStaleRequest(requestContext, assistantMessageId); return@launch }

                AiConversationHistoryStore.updateRetentionDays(result.historyRetentionDays)
                val terminalPhase = resolveTerminalPhase(result.decision)
                val savedResult = if (terminalPhase == BotInteractionPhase.Blocked || terminalPhase == BotInteractionPhase.Retryable) null
                else AiConversationHistoryStore.saveEntry(
                    userKey = requestContext.userKeyAtSend,
                    source = AiConversationHistorySource.Bot,
                    sessionId = requestContext.sessionIdAtSend,
                    prompt = trimmedPrompt,
                    response = result.text,
                    imageBytes = result.imageBytes,
                    imageMimeType = result.mimeType,
                )
                savedResult?.let { syncSavedEntryToRemote(it); transientTurn = null }
                refreshSessionState(requestContext.sessionIdAtSend)
                updateAssistantMessage(
                    messageId = assistantMessageId,
                    text = result.text,
                    isStreaming = false,
                    imageBytes = result.imageBytes,
                    imageMimeType = result.mimeType,
                )
                _uiState.update {
                    it.copy(
                        usageSnapshot = result.usage,
                        lastDecision = result.decision,
                        botPhase = terminalPhase,
                        draft = terminalPhase.draftAfterResponse(it.draft, trimmedPrompt),
                    )
                }
            } catch (error: Throwable) {
                if (error is CancellationException) {
                    clearActiveRequestIfNeeded(requestContext)
                    return@launch
                }
                if (!isRequestContextActive(requestContext)) { releaseStaleRequest(requestContext, assistantMessageId); return@launch }

                val assistantText = userFacingErrorMessage(error)
                val decision = decisionFor(error)
                refreshSessionState(requestContext.sessionIdAtSend)
                updateAssistantMessage(
                    messageId = assistantMessageId,
                    text = assistantText,
                    isStreaming = false,
                )
                _uiState.update {
                    it.copy(
                        botPhase = resolveTerminalPhase(decision),
                        errorMessage = assistantText,
                        draft = it.draft.ifBlank { trimmedPrompt },
                        lastDecision = decision,
                    )
                }
            }
            clearActiveRequestIfNeeded(requestContext)
        }
    }

    fun resetConversation() {
        startNewConversation()
    }

    fun startNewConversation() {
        if (_uiState.value.botPhase.isBusy) return
        keepDraftBeforeLeaving()
        invalidateConversation(cancelActiveRequest = true)
        // Kein Verlauf voller leerer „Neuer Chat“-Einträge (Owner 04.12., wie iOS): ein nie benutzter Chat wird
        // wiederverwendet; neue bleiben lokal, bis die erste Nachricht gespeichert ist (das synchronisiert mit).
        val source = AiConversationHistorySource.Bot
        val newSession = AiConversationHistoryStore.sessionsFor(currentUserKey, source).firstOrNull {
            it.title == AiConversationHistorySession.DEFAULT_SESSION_TITLE &&
                conversationDrafts[it.id] == null &&
                AiConversationHistoryStore.entriesForSession(currentUserKey, source, it.id).isEmpty()
        } ?: AiConversationHistoryStore.createSession(userKey = currentUserKey, source = source)
        currentSessionId = newSession.id
        loadConversationDraft(newSession.id)
        refreshSessionState(newSession.id)
        _uiState.update { currentState ->
            currentState.copy(
                messages = emptyList(),
                botPhase = if (currentState.draft.isBlank()) BotInteractionPhase.Idle else BotInteractionPhase.Typing,
                errorMessage = null,
                lastDecision = null,
            )
        }
    }

    fun openConversation(sessionId: String): Boolean {
        if (_uiState.value.botPhase.isBusy || _uiState.value.sessions.none { it.sessionId == sessionId }) return false
        if (AiConversationHistoryStore.sessionsFor(currentUserKey, AiConversationHistorySource.Bot).none { it.id == sessionId }) return false
        if (sessionId == currentSessionId) return true
        keepDraftBeforeLeaving()
        invalidateConversation(cancelActiveRequest = true)
        currentSessionId = sessionId
        restoreHistory(sessionId)
        loadConversationDraft(sessionId)
        return currentSessionId == sessionId
    }

    fun refreshActiveConversation() {
        if (_uiState.value.botPhase.isBusy) return
        invalidateConversation(cancelActiveRequest = true)
        restoreHistory(currentSessionId)
    }

    fun renameActiveConversation(title: String): Boolean {
        val normalized = title.trim()
        val sessionId = currentSessionId ?: return false
        if (_uiState.value.botPhase.isBusy || normalized.isEmpty() || _uiState.value.sessions.none { it.sessionId == sessionId }) return false
        val renamed = runCatching { AiConversationHistoryStore.renameSession(
            userKey = currentUserKey,
            source = AiConversationHistorySource.Bot,
            sessionId = sessionId,
            title = normalized,
        ) }.getOrNull() ?: return false
        refreshSessionState()
        syncSessionToRemote(renamed)
        return _uiState.value.activeSessionId == sessionId && _uiState.value.activeSessionTitle == renamed.title
    }

    fun deleteActiveConversation(): Boolean {
        val sessionId = currentSessionId ?: return false
        if (_uiState.value.botPhase.isBusy || _uiState.value.sessions.none { it.sessionId == sessionId }) return false
        return deleteConversation(sessionId)
    }

    /** Löscht einen beliebigen Chat; der offene bleibt offen, wenn ein anderer gelöscht wird. */
    fun deleteConversation(sessionId: String): Boolean {
        if (_uiState.value.botPhase.isBusy || _uiState.value.sessions.none { it.sessionId == sessionId }) return false
        val isActive = sessionId == currentSessionId
        conversationDrafts.remove(sessionId)
        if (isActive) invalidateConversation(cancelActiveRequest = true)
        AiConversationHistoryStore.deleteSession(
            userKey = currentUserKey,
            source = AiConversationHistorySource.Bot,
            sessionId = sessionId,
        )
        deleteSessionFromRemote(sessionId)
        if (isActive) {
            transientTurn = null
            _uiState.update { it.copy(draft = "") }
            currentSessionId = null
            restoreHistory()
            currentSessionId?.let(::loadConversationDraft)
        } else {
            refreshSessionState()
        }
        return true
    }

    /** „Alle Chats löschen“ (Owner 04.12.): lokal sofort, in der Cloud auch die nicht geladenen Chats. */
    fun deleteAllConversations(): Boolean {
        if (_uiState.value.botPhase.isBusy) return false
        invalidateConversation(cancelActiveRequest = true)
        conversationDrafts.clear()
        transientTurn = null
        _uiState.update { it.copy(draft = "") }
        val source = AiConversationHistorySource.Bot
        AiConversationHistoryStore.sessionsFor(currentUserKey, source).forEach {
            AiConversationHistoryStore.deleteSession(userKey = currentUserKey, source = source, sessionId = it.id)
        }
        currentSessionId = null
        restoreHistory()
        val userId = currentUserId ?: return true
        val userKey = currentUserKey
        viewModelScope.launch {
            val failed = runCatching { syncRepository.deleteAllSessions(userId, source) }.isFailure
            if (failed && currentUserId == userId && currentUserKey == userKey) {
                _uiState.update { it.copy(errorMessage = AppTextResolver.string(R.string.ai_history_delete_error)) }
            }
        }
        return true
    }

    fun refreshAvailability() {
        viewModelScope.launch {
            AppFeatureFlagsStore.refresh()
        }
    }

    fun dismissError() {
        _uiState.update { it.copy(errorMessage = null) }
    }

    override fun onCleared() {
        activeTextTiming?.finish(AiTextTiming.Outcome.Cancelled)
        activeTextTiming = null
        remoteHistoryListener?.remove()
        remoteHistoryListener = null
        super.onCleared()
    }

    private fun refreshSessionState(preferredSessionId: String? = currentSessionId): String {
        val activeSession = AiConversationHistoryStore.ensureSession(
            userKey = currentUserKey,
            source = AiConversationHistorySource.Bot,
            preferredSessionId = preferredSessionId,
        )
        currentSessionId = activeSession.id
        val sessions = AiConversationHistoryStore.sessionSnapshotsFor(
            userKey = currentUserKey,
            source = AiConversationHistorySource.Bot,
        )
        val activeSnapshot = sessions.firstOrNull { it.sessionId == activeSession.id }
        _uiState.update {
            it.copy(
                sessions = sessions,
                activeSessionId = activeSession.id,
                activeSessionTitle = activeSnapshot?.title ?: activeSession.title,
            )
        }
        return activeSession.id
    }

    private fun makeRequestContext(
        levelAtSend: AiExperienceLevel,
        sessionIdAtSend: String,
    ): InFlightRequestContext = InFlightRequestContext(
        requestId = java.util.UUID.randomUUID().toString(),
        conversationRevision = conversationRevision,
        userKeyAtSend = currentUserKey,
        sessionIdAtSend = sessionIdAtSend,
        aiLevelAtSend = levelAtSend,
    )

    private fun stageTurn(prompt: String, mode: AiComposerMode, phase: BotInteractionPhase): String {
        val previous = transientTurn
        val same = previous?.takeIf { it.prompt == prompt && it.mode == mode }
        val turn = com.nash.skyos.ui.model.GodaiTransientTurn(prompt, mode,
            same?.user ?: AiMessage(role = AiMessageRole.User, text = prompt),
            same?.assistant ?: AiMessage(role = AiMessageRole.Assistant, text = "", isStreaming = true))
        transientTurn = turn
        _uiState.update { state ->
            state.copy(draft = "", botPhase = phase, errorMessage = null, lastDecision = null,
                messages = state.messages.filter { previous?.contains(it.id) != true } + turn.user + turn.assistant)
        }
        return turn.assistant.id
    }

    private fun keepDraftBeforeLeaving() {
        currentSessionId?.let { id ->
            val state = _uiState.value
            if (state.draft.isEmpty()) conversationDrafts.remove(id)
            else conversationDrafts[id] = com.nash.skyos.ui.model.GodaiConversationDraft(state.draft, state.composerMode)
        }
        transientTurn = null
    }

    private fun loadConversationDraft(sessionId: String) {
        val saved = conversationDrafts.remove(sessionId)
        _uiState.update { it.copy(draft = saved?.text.orEmpty(), composerMode = saved?.mode ?: it.composerMode,
            botPhase = if (saved?.text.isNullOrEmpty()) BotInteractionPhase.Idle else BotInteractionPhase.Typing) }
    }

    private fun isRequestContextActive(context: InFlightRequestContext): Boolean =
        activeRequestContext == context &&
            context.conversationRevision == conversationRevision &&
            context.userKeyAtSend == currentUserKey &&
            context.sessionIdAtSend == currentSessionId &&
            context.aiLevelAtSend == _uiState.value.selectedLevel

    /** The context drifted (level, session) while this request was still active: never leave the composer busy. */
    private fun releaseStaleRequest(context: InFlightRequestContext, assistantMessageId: String) {
        if (activeRequestContext != context) return
        activeTextTiming?.finish(AiTextTiming.Outcome.Cancelled)
        clearActiveRequestIfNeeded(context)
        _uiState.update { state ->
            state.copy(messages = state.messages.map { if (it.id == assistantMessageId) it.copy(isStreaming = false) else it },
                draft = state.draft.ifBlank { transientTurn?.prompt.orEmpty() },
                botPhase = if (state.botPhase.isBusy) BotInteractionPhase.Retryable else state.botPhase)
        }
    }

    private fun clearActiveRequestIfNeeded(context: InFlightRequestContext) {
        if (activeRequestContext == context) {
            activeTextTiming = null
            activeRequestContext = null
            activeRequestJob = null
        }
    }

    private fun invalidateConversation(cancelActiveRequest: Boolean) {
        if (cancelActiveRequest) {
            activeTextTiming?.finish(AiTextTiming.Outcome.Cancelled)
            activeTextTiming = null
            activeRequestJob?.cancel()
            activeRequestJob = null
            remoteHydrationJob?.cancel()
            remoteHydrationJob = null
            activeRequestContext = null
        }
        conversationRevision += 1
    }

    private fun updateAssistantMessage(
        messageId: String,
        text: String,
        isStreaming: Boolean,
        imageBytes: ByteArray? = null,
        imageMimeType: String? = null,
    ) {
        _uiState.update { state ->
            state.copy(
                messages = state.messages.map { message ->
                    if (message.id == messageId) {
                        message.copy(
                            text = text,
                            isStreaming = isStreaming,
                            imageBytes = imageBytes ?: message.imageBytes,
                            imageMimeType = imageMimeType ?: message.imageMimeType,
                        )
                    } else {
                        message
                    }
                },
            )
        }
    }

    private fun buildPrompt(userPrompt: String, history: List<String>): String {
        return AiTextContextBuilder.build(userPrompt, history)
    }

    private fun restoreHistory(preferredSessionId: String? = currentSessionId) {
        refreshSessionState(preferredSessionId)
        val restoredMessages = AiConversationHistoryStore.entriesForSession(
            userKey = currentUserKey,
            source = AiConversationHistorySource.Bot,
            sessionId = currentSessionId,
        ).flatMap { entry ->
            // Stable IDs: a history snapshot must not recreate every row and re-trigger scrolling.
            listOf(
                AiMessage(id = "${entry.id}:prompt", role = AiMessageRole.User, text = entry.prompt),
                AiMessage(
                    id = "${entry.id}:reply",
                    role = AiMessageRole.Assistant,
                    text = entry.response,
                    imageBytes = AiConversationHistoryStore.imageBytesFor(entry),
                    imageMimeType = entry.imageMimeType.takeIf { it.isNotBlank() },
                ),
            )
        }

        _uiState.update { currentState ->
            val provisional = currentState.messages.filter { transientTurn?.contains(it.id) == true }
            if (provisional.isNotEmpty()) return@update currentState.copy(messages = restoredMessages + provisional)
            currentState.copy(
                messages = restoredMessages,
                botPhase = if (restoredMessages.isEmpty() && currentState.draft.isNotBlank()) {
                    BotInteractionPhase.Typing
                } else {
                    BotInteractionPhase.Idle
                },
                errorMessage = null,
                lastDecision = null,
            )
        }
    }

    private fun buildHistoryContext(): List<String> {
        val relevantMessages = _uiState.value.messages.filter { transientTurn?.contains(it.id) != true }.takeLast(12)

        return relevantMessages.map { message ->
            val prefix = if (message.role == AiMessageRole.User) "Nutzer" else "Bot"
            "$prefix: ${message.text}"
        }
    }

    private fun normalizeUserKey(user: User?): String? {
        return user?.id?.takeIf { it.isNotBlank() }
            ?: user?.email?.takeIf { it.isNotBlank() }
    }

    private fun hydrateRemoteHistoryIfNeeded() {
        remoteHydrationJob?.cancel()
        val userId = currentUserId ?: return
        val userKey = currentUserKey
        val localSessions = AiConversationHistoryStore.sessionsFor(
            userKey = userKey,
            source = AiConversationHistorySource.Bot,
        )
        val localEntries = AiConversationHistoryStore.entriesFor(
            userKey = userKey,
            source = AiConversationHistorySource.Bot,
        )
        remoteHydrationJob = viewModelScope.launch {
            runCatching {
                // The migration already returns the remote state; refetch only when pruning deleted documents.
                val snapshot = syncRepository.migrateLocalHistoryIfRemoteEmpty(
                    userId = userId,
                    source = AiConversationHistorySource.Bot,
                    localSessions = localSessions,
                    localEntries = localEntries,
                )
                val pruned = syncRepository.pruneHistory(
                    userId = userId,
                    source = AiConversationHistorySource.Bot,
                    retentionDays = currentHistoryRetentionDays,
                )
                if (pruned) syncRepository.fetchSnapshot(userId, AiConversationHistorySource.Bot) else snapshot
            }.onSuccess { snapshot ->
                if (currentUserId != userId || currentUserKey != userKey) {
                    return@onSuccess
                }
                AiConversationHistoryStore.replaceRemoteState(
                    userKey = userKey,
                    source = AiConversationHistorySource.Bot,
                    sessions = snapshot.sessions,
                    entries = snapshot.entries,
                )
                if (_uiState.value.botPhase.isBusy) refreshSessionState(currentSessionId)
                else restoreHistory(currentSessionId)
            }
        }
    }

    private fun startRemoteHistoryObservation() {
        remoteHistoryListener?.remove()
        val userId = currentUserId ?: return
        val userKey = currentUserKey
        remoteHistoryListener = syncRepository.observeSnapshot(
            userId = userId,
            source = AiConversationHistorySource.Bot,
        ) { result ->
            result.onSuccess { snapshot ->
                viewModelScope.launch {
                    if (currentUserId != userId || currentUserKey != userKey) {
                        return@launch
                    }
                    applyRemoteSnapshot(snapshot, userKey)
                }
            }
        }
    }

    private fun applyRemoteSnapshot(
        snapshot: com.nash.skyos.data.AiConversationRemoteSnapshot,
        userKey: String?,
    ) {
        AiConversationHistoryStore.replaceRemoteState(
            userKey = userKey,
            source = AiConversationHistorySource.Bot,
            sessions = snapshot.sessions,
            entries = snapshot.entries,
        )

        if (_uiState.value.botPhase.isBusy) {
            refreshSessionState(currentSessionId)
        } else {
            restoreHistory(currentSessionId)
        }
    }

    private fun syncSessionToRemote(session: com.nash.skyos.data.AiConversationHistorySession) {
        val userId = currentUserId ?: return
        viewModelScope.launch {
            runCatching {
                syncRepository.upsertSession(userId, session)
                syncRepository.pruneHistory(
                    userId = userId,
                    source = AiConversationHistorySource.Bot,
                    retentionDays = currentHistoryRetentionDays,
                )
            }
        }
    }

    private fun syncSavedEntryToRemote(saveResult: AiConversationHistorySaveResult) {
        val userId = currentUserId ?: return
        viewModelScope.launch {
            runCatching {
                syncRepository.upsertSession(userId, saveResult.session)
                syncRepository.upsertEntry(userId, saveResult.entry)
                syncRepository.pruneHistory(
                    userId = userId,
                    source = AiConversationHistorySource.Bot,
                    retentionDays = currentHistoryRetentionDays,
                )
            }
        }
    }

    private fun deleteSessionFromRemote(sessionId: String) {
        val userId = currentUserId ?: return
        viewModelScope.launch {
            runCatching {
                syncRepository.deleteSession(userId, sessionId)
            }
        }
    }

    private fun pruneRemoteHistoryIfNeeded() {
        val userId = currentUserId ?: return
        viewModelScope.launch {
            runCatching {
                syncRepository.pruneHistory(
                    userId = userId,
                    source = AiConversationHistorySource.Bot,
                    retentionDays = currentHistoryRetentionDays,
                )
            }
        }
    }

    private fun buildVisualPrompt(userPrompt: String): String {
        val referenceContext = AiVisualReferenceLibraryPreferences.promptContext()?.trim()
        return if (referenceContext.isNullOrBlank()) {
            userPrompt
        } else {
            """
                $referenceContext

                $userPrompt
            """.trimIndent()
        }
    }

    private fun userFacingErrorMessage(error: Throwable): String {
        if (error is com.nash.skyos.data.AiPersonaException) return error.message.orEmpty()
        if (error is FirebaseFunctionsException) {
            AiCallableErrorMessage.resourceFor(error.code.name)?.let { return AppTextResolver.string(it) }
        }
        return when (error) {
        is FirebaseFunctionsException -> when (error.code) {
            FirebaseFunctionsException.Code.NOT_FOUND,
            FirebaseFunctionsException.Code.UNIMPLEMENTED,
            -> "Dieser Bot-Bereich wird gerade vorbereitet."
            FirebaseFunctionsException.Code.RESOURCE_EXHAUSTED ->
                AppTextResolver.string(R.string.ai_level_limit_reached)
            FirebaseFunctionsException.Code.FAILED_PRECONDITION ->
                if (error.localizedMessage?.contains("App Check", ignoreCase = true) == true) {
                    "Der Sicherheitscheck läuft noch. Bitte kurz erneut versuchen."
                } else {
                    error.localizedMessage?.takeIf { it.isNotBlank() } ?: "Die KI ist noch nicht voll bereit."
                }
            FirebaseFunctionsException.Code.INVALID_ARGUMENT ->
                "Die Anfrage braucht noch etwas mehr Kontext."
            else ->
                "Der Skydown Bot ist gerade kurz pausiert."
        }
        else -> {
            val message = error.message?.takeIf { it.isNotBlank() }
            if (message?.contains("server responded with an error", ignoreCase = true) == true) {
                "Der Visual-Server antwortet gerade unruhig. Bitte kurz erneut versuchen."
            } else {
                message ?: "Der Skydown Bot ist gerade kurz pausiert."
            }
        }
        }
    }

    private fun resolveTerminalPhase(decision: com.nash.skyos.data.AiBotDecision?): BotInteractionPhase {
        if (decision?.ownerDiagnosticActive == true) {
            return BotInteractionPhase.OwnerDiagnostic
        }
        return when (decision?.state) {
            "faq_answer" -> BotInteractionPhase.FaqAnswer
            "degraded" -> BotInteractionPhase.Degraded
            "blocked" -> BotInteractionPhase.Blocked
            "retryable" -> BotInteractionPhase.Retryable
            else -> BotInteractionPhase.Complete
        }
    }

    private fun decisionFor(error: Throwable): com.nash.skyos.data.AiBotDecision {
        val description = userFacingErrorMessage(error)
        val isRetryable = error is FirebaseFunctionsException && when (error.code) {
            FirebaseFunctionsException.Code.UNAVAILABLE,
            FirebaseFunctionsException.Code.DEADLINE_EXCEEDED,
            FirebaseFunctionsException.Code.INTERNAL,
            -> true

            else -> false
        }

        return com.nash.skyos.data.AiBotDecision(
            state = if (isRetryable) "retryable" else "blocked",
            route = if (_uiState.value.composerMode == AiComposerMode.Visual) "visual" else "assistant",
            topic = "",
            summary = if (isRetryable) "Antwort ist aktuell retrybar." else "Antwort wurde blockiert oder gestoppt.",
            promptVersion = "",
            qualityMode = "",
            faqMode = "",
            ownerMode = "",
            answerLength = "",
            personalityStyle = "",
            loggingLevel = "",
            diagnosticsMode = "",
            ownerDiagnosticActive = false,
            selectedModel = "",
            selectedProvider = "",
            fallbackActivated = false,
            fallbackReason = "",
            responseLimited = false,
            responseLimitReason = "",
            blocked = !isRetryable,
            blockReason = if (isRetryable) "" else description,
            retryable = isRetryable,
            retryReason = if (isRetryable) description else "",
            trace = listOf(description),
        )
    }

    private fun AiExperienceLevel.isAvailableFor(plan: UserQuotaPlan): Boolean = when (this) {
        AiExperienceLevel.Standard,
        AiExperienceLevel.Advanced,
        -> true
        AiExperienceLevel.Pro -> plan != UserQuotaPlan.Free
    }

    private fun isAiRequestAllowed(): Boolean {
        val currentUser = AppContainer.currentUser.value
        if (!AppFeatureFlagsStore.allowsAiAccess(currentUser)) {
            _uiState.update { it.copy(errorMessage = AppFeatureFlagsStore.accessDeniedMessage(currentUser)) }
            return false
        }
        if (!_uiState.value.isAiEnabled) {
            _uiState.update { it.copy(errorMessage = "Der Skydown Bot ist gerade pausiert.") }
            return false
        }
        return true
    }
}
