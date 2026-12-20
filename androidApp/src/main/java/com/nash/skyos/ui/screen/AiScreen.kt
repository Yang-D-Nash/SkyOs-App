package com.nash.skyos.ui.screen
import androidx.compose.material.icons.filled.Edit
import androidx.compose.material.icons.filled.MusicNote
import androidx.compose.material.icons.filled.PlayCircle
import androidx.compose.material.icons.filled.Image
import androidx.compose.material.icons.filled.Bolt
import androidx.compose.material.icons.filled.Layers
import androidx.compose.foundation.layout.heightIn
import androidx.compose.material.icons.automirrored.filled.KeyboardArrowRight
import com.nash.skyos.ui.component.SkydownAnimatedIcon
import com.nash.skyos.ui.component.rememberSkydownSheetState
import androidx.compose.foundation.layout.wrapContentWidth
import com.nash.skyos.ui.component.SkydownHeroRegistry
import com.nash.skyos.ui.component.SkydownHapticKind
import com.nash.skyos.ui.component.performSkydownHaptic
import com.nash.skyos.ui.component.SkydownHeroSourceId
import com.nash.skyos.ui.component.SkydownHeroStage
import com.nash.skyos.ui.component.rememberSkydownHeroStageState
import com.nash.skyos.ui.component.skydownHeroSource
import com.nash.skyos.ui.component.AiMembershipSheet

import android.Manifest
import android.content.pm.PackageManager
import android.os.Build
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.text.selection.SelectionContainer
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.WindowInsetsSides
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.ime
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.only
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.layout.union
import androidx.compose.foundation.layout.windowInsetsPadding
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Mic
import androidx.compose.material.icons.automirrored.filled.Send
import androidx.compose.material.icons.automirrored.filled.MenuOpen
import androidx.compose.material.icons.automirrored.filled.HelpOutline
import androidx.compose.material.icons.filled.AutoAwesome
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.Check
import androidx.compose.material.icons.filled.ContentCopy
import androidx.compose.material.icons.filled.Lock
import androidx.compose.material.icons.filled.Settings
import androidx.compose.material.icons.filled.Stop
import androidx.compose.material.icons.filled.Delete
import androidx.compose.material.icons.filled.EditNote
import androidx.compose.material.icons.filled.Info
import androidx.compose.material.icons.filled.MoreHoriz
import androidx.compose.material.icons.filled.Refresh
import androidx.compose.material.icons.filled.School
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.runtime.snapshotFlow
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.ui.graphics.luminance
import androidx.compose.ui.graphics.compositeOver
import androidx.compose.ui.draw.shadow
import androidx.compose.foundation.layout.offset
import androidx.compose.material.icons.filled.Share
import androidx.compose.material.icons.filled.OpenInFull
import androidx.compose.material.icons.filled.Download
import com.nash.skyos.ui.theme.skydownSecondaryBackground
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.input.nestedscroll.nestedScroll
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalView
import androidx.compose.ui.platform.LocalSoftwareKeyboardController
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import androidx.core.content.ContextCompat
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import coil3.compose.AsyncImage
import com.nash.skyos.ui.component.BrandActionButton
import com.nash.skyos.ui.component.BrandStatusChip
import com.nash.skyos.ui.component.SkydownCard
import com.nash.skyos.ui.component.AiConversationSessionStrip
import com.nash.skyos.ui.component.AiConversationSessionsSheet
import com.nash.skyos.ui.component.AiConversationRenameDraftSaver
import com.nash.skyos.ui.component.SkydownPremiumIconAction
import com.nash.skyos.ui.component.SkydownPremiumSheetDragHandle
import com.nash.skyos.ui.component.SkydownPremiumSwitch
import com.nash.skyos.ui.component.SkydownPremiumTextField
import com.nash.skyos.ui.component.SkydownTopBarTitle
import com.nash.skyos.ui.component.SkydownUiTokens
import com.nash.skyos.ui.component.SkydownWorldSectionHeader
import com.nash.skyos.ui.component.SkydownAtmosphereWorld
import com.nash.skyos.ui.component.ToastHost
import com.nash.skyos.ui.component.ToastType
import com.nash.skyos.ui.component.rememberIsCompactAppLayout
import com.nash.skyos.ui.component.rememberSkydownReduceMotion
import com.nash.skyos.ui.component.rememberUsesCompactVisualDensity
import com.nash.skyos.ui.component.skydownAtmosphereBackground
import com.nash.skyos.ui.component.skydownPremiumSheetContainerColor
import com.nash.skyos.ui.component.skydownPremiumSheetContentColor
import com.nash.skyos.ui.component.skydownPremiumSheetScrimColor
import com.nash.skyos.ui.component.skydownPremiumSheetShape
import com.nash.skyos.ui.component.skydownTopBarColors
import com.nash.skyos.ui.model.BotInteractionPhase
import com.nash.skyos.ui.model.AiConversationActionContext
import com.nash.skyos.ui.model.AiConversationRenameDraft
import com.nash.skyos.ui.model.AiComposerMode
import com.nash.skyos.ui.model.AiExperienceLevel
import com.nash.skyos.ui.model.AiMessage
import com.nash.skyos.ui.model.AiMessageRole
import com.nash.skyos.ui.model.AiTextMode
import com.nash.skyos.ui.model.aiStarterResources
import com.nash.skyos.ui.model.AiVisualPrompt
import com.nash.skyos.ui.viewmodel.AiViewModel
import com.nash.skyos.data.AiMembershipCoordinator
import com.nash.skyos.data.AppContainer
import com.nash.skyos.data.MembershipOpenReason
import com.nash.skyos.R
import kotlinx.coroutines.delay

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun AiScreen(
    viewModel: AiViewModel = viewModel(),
    showTopBar: Boolean = true,
    onAgentPrompt: ((String) -> Unit)? = null,
    onOpenWorkflows: (() -> Unit)? = null,
    onOpenCoWriter: (() -> Unit)? = null,
) {
    val uiState by viewModel.uiState.collectAsStateWithLifecycle()
    val personaState by viewModel.personaSelection.state.collectAsStateWithLifecycle()
    // Phase 9: ein Chat – Router-Vorschlag pro Entwurf; Text nach Antippen des Chips (iOS: AIView.sendRouted).
    var intentOverride by remember { mutableStateOf<com.nash.skyos.ui.model.AiChatIntent?>(null) }
    if (uiState.draft.isBlank() && intentOverride != null) intentOverride = null
    val routedIntent = intentOverride ?: com.nash.skyos.ui.model.AiIntentRouter.intent(uiState.draft, onAgentPrompt != null)
    val baseCompactLayout = rememberIsCompactAppLayout()
    val compactVisualDensity = rememberUsesCompactVisualDensity()
    val compactLayout = baseCompactLayout || compactVisualDensity
    val contentMaxWidth = if (compactLayout) 620.dp else 1040.dp
    val listState = rememberLazyListState()
    val reduceMotion = rememberSkydownReduceMotion()
    val conversationEndItemIndex = if (uiState.messages.isEmpty()) 0 else uiState.messages.size + 1
    val lastMessageRenderSignature = uiState.messages.lastOrNull()?.let { message ->
        "${message.id}:${message.text.length}:${message.imageBytes?.size ?: 0}:${message.isStreaming}"
    }
    val scrollBehavior = TopAppBarDefaults.enterAlwaysScrollBehavior()
    val focusManager = LocalFocusManager.current
    val keyboardController = LocalSoftwareKeyboardController.current
    val context = LocalContext.current
    val membershipCoordinator = remember(context) { AiMembershipCoordinator(context.applicationContext) }
    val membershipActivity = androidx.activity.compose.LocalActivity.current
    androidx.compose.runtime.DisposableEffect(membershipCoordinator) { onDispose { membershipCoordinator.dispose() } }
    val membershipState by membershipCoordinator.uiState.collectAsStateWithLifecycle()
    val presentationUserID = com.nash.skyos.ui.component.LocalSessionUser.current?.id
    // Seitenleiste mit Projekten und eigenen Assistenten (Owner 04.12.2026; iOS: AIView + AIWorkspaceSidebar).
    val workspaceViewModel: com.nash.skyos.ui.viewmodel.AiWorkspaceViewModel = viewModel()
    val workspaceState by workspaceViewModel.uiState.collectAsStateWithLifecycle()
    var showSidebar by rememberSaveable { mutableStateOf(false) }
    var workspaceEditor by remember { mutableStateOf<com.nash.skyos.ui.component.AiWorkspaceEditorTarget?>(null) }
    var showKnowledge by rememberSaveable { mutableStateOf(false) }
    androidx.compose.runtime.LaunchedEffect(presentationUserID) {
        viewModel.workspaceSelectionProvider = workspaceViewModel::selection
        workspaceViewModel.configure(presentationUserID)
        showSidebar = false; workspaceEditor = null
    }
    fun startWorkspaceChat(projectId: String?, assistantId: String?) {
        viewModel.startNewConversation()
        viewModel.uiState.value.activeSessionId?.let { workspaceViewModel.attachNewSession(it, projectId, assistantId) }
    }
    val presentationEpoch by com.nash.skyos.data.AppSessionStore.sessionGeneration.collectAsStateWithLifecycle()
    val usagePresentationContext = Triple(uiState.accountRevision, presentationUserID, presentationEpoch)
    fun currentUsageContext() = Triple(viewModel.uiState.value.accountRevision,
        AppContainer.currentUser.value?.id, com.nash.skyos.data.AppSessionStore.sessionGeneration.value)
    var localFeedbackMessage by remember { mutableStateOf<String?>(null) }
    var localFeedbackType by remember { mutableStateOf(ToastType.Info) }
    val imageSavedFeedback = stringResource(R.string.ai_feedback_image_saved)
    val imageSaveFailedFeedback = stringResource(R.string.ai_feedback_image_save_failed)
    val storageDeniedFeedback = stringResource(R.string.ai_feedback_storage_permission_denied)
    var pendingImageSave by remember { mutableStateOf<Pair<ByteArray, String?>?>(null) }
    var showPromptComposer by rememberSaveable { mutableStateOf(false) }
    var pendingWelcomeStarter by remember { mutableStateOf<String?>(null) }
    com.nash.skyos.ui.component.PromptStarterConfirmation(
        candidate = pendingWelcomeStarter, canReplace = !uiState.botPhase.isBusy,
        onReplace = { text ->
            viewModel.updateComposerMode(AiComposerMode.Text)
            viewModel.updateTextMode(AiTextMode.General)
            viewModel.updateDraft(text)
        }, onDismiss = { pendingWelcomeStarter = null },
    )
    var showAppFAQ by rememberSaveable { mutableStateOf(false) }
    var showsHelpMenu by remember { mutableStateOf(false) }
    var showsAccessNotice by rememberSaveable { mutableStateOf(false) }
    var promptComposerAwaitingResult by rememberSaveable { mutableStateOf(false) }
    var promptComposerSession by remember { mutableStateOf<AiConversationActionContext?>(null) }
    var showSessionsSheet by rememberSaveable { mutableStateOf(false) }
    var showUsageDetails by rememberSaveable { mutableStateOf(false) }
    var usageSheetContext by remember { mutableStateOf<Triple<Long, String?, Long>?>(null) }
    LaunchedEffect(usagePresentationContext) {
        if (usageSheetContext != usagePresentationContext) {
            showUsageDetails = false
            usageSheetContext = null
        }
    }
    var pendingDeleteContext by remember { mutableStateOf<AiConversationActionContext?>(null) }
    var renameEditor by rememberSaveable(stateSaver = AiConversationRenameDraftSaver) { mutableStateOf(AiConversationRenameDraft()) }
    val historyActionContext = AiConversationActionContext("bot:${uiState.accountRevision}", uiState.activeSessionId)
    val renameDraft = renameEditor.synchronizing(historyActionContext, uiState.activeSessionTitle).text
    LaunchedEffect(uiState.accountRevision) {
        if (uiState.accountRevision > 0) {
            pendingWelcomeStarter = null; pendingImageSave = null; localFeedbackMessage = null
            renameEditor = AiConversationRenameDraft(); showPromptComposer = false; showSessionsSheet = false; promptComposerAwaitingResult = false
            showUsageDetails = false; usageSheetContext = null; pendingDeleteContext = null
            promptComposerSession = null
        }
    }
    LaunchedEffect(showPromptComposer) {
        if (!showPromptComposer) promptComposerSession = null
    }
    val promptSheetState = rememberSkydownSheetState(skipPartiallyExpanded = true)
    val activeSessionSummary = uiState.sessions.firstOrNull { it.sessionId == uiState.activeSessionId }
    val activeSessionSubtitle = when (activeSessionSummary?.promptCount ?: 0) {
        0 -> stringResource(R.string.ai_session_count_new)
        1 -> stringResource(R.string.ai_session_count_one)
        else -> stringResource(R.string.ai_session_count_many, activeSessionSummary?.promptCount ?: 0)
    }
    LaunchedEffect(uiState.botPhase, promptComposerAwaitingResult) {
        if (
            promptComposerAwaitingResult &&
            !uiState.botPhase.isBusy &&
            uiState.botPhase != BotInteractionPhase.Idle &&
            uiState.botPhase != BotInteractionPhase.Typing
        ) {
            promptComposerAwaitingResult = false
            if (uiState.botPhase.presentsCompletedAnswer) showPromptComposer = false
        }
    }

    val showLocalFeedback: (String, ToastType) -> Unit = { message, type ->
        localFeedbackMessage = message
        localFeedbackType = type
    }
    val saveGeneratedImage: (ByteArray, String?) -> Unit = { imageBytes, mimeType ->
        saveAiImage(context, imageBytes, mimeType)
            .onSuccess {
                showLocalFeedback(imageSavedFeedback, ToastType.Success)
            }
            .onFailure {
                showLocalFeedback(imageSaveFailedFeedback, ToastType.Error)
            }
    }
    val legacyImageWritePermissionLauncher = rememberLauncherForActivityResult(
        ActivityResultContracts.RequestPermission(),
    ) { isGranted ->
        val pending = pendingImageSave
        pendingImageSave = null
        if (isGranted && pending != null) {
            saveGeneratedImage(pending.first, pending.second)
        } else {
            showLocalFeedback(storageDeniedFeedback, ToastType.Error)
        }
    }
    val requestGeneratedImageSave: (ByteArray, String?) -> Unit = { imageBytes, mimeType ->
        val needsLegacyWritePermission = Build.VERSION.SDK_INT <= Build.VERSION_CODES.P &&
            ContextCompat.checkSelfPermission(
                context,
                Manifest.permission.WRITE_EXTERNAL_STORAGE,
            ) != PackageManager.PERMISSION_GRANTED

        if (needsLegacyWritePermission) {
            pendingImageSave = imageBytes to mimeType
            legacyImageWritePermissionLauncher.launch(Manifest.permission.WRITE_EXTERNAL_STORAGE)
        } else {
            saveGeneratedImage(imageBytes, mimeType)
        }
    }

    val dismissKeyboard: () -> Unit = {
        focusManager.clearFocus(force = true)
        keyboardController?.hide()
        Unit
    }
    var hasAutoUpgradePrompted by rememberSaveable(uiState.accountRevision) { mutableStateOf(false) }
    LaunchedEffect(historyActionContext) {
        if (pendingDeleteContext != historyActionContext) pendingDeleteContext = null
    }

    // Premium-Audit 04.12. (iOS gleich): nur folgen, wenn man unten ist; eigene neue Nachricht holt immer nach unten;
    // während des Streamens ohne Animation, damit sich keine Scroll-Animationen pro Textstück stapeln.
    var followsLatestMessage by remember { mutableStateOf(true) }
    LaunchedEffect(listState) {
        snapshotFlow {
            val info = listState.layoutInfo
            val last = info.visibleItemsInfo.lastOrNull()
            last == null || last.index >= info.totalItemsCount - 2
        }.collect { followsLatestMessage = it }
    }
    LaunchedEffect(conversationEndItemIndex, lastMessageRenderSignature, uiState.isAiEnabled, reduceMotion) {
        // Sending appends the user turn and its assistant placeholder together.
        if (uiState.botPhase == BotInteractionPhase.Sending &&
            uiState.messages.lastOrNull()?.let { it.isStreaming && it.text.isEmpty() } == true
        ) followsLatestMessage = true
        if (uiState.isAiEnabled && uiState.messages.isNotEmpty() && followsLatestMessage) {
            if (reduceMotion || uiState.messages.lastOrNull()?.isStreaming == true) {
                listState.scrollToItem(conversationEndItemIndex)
            } else {
                listState.animateScrollToItem(conversationEndItemIndex)
            }
        }
    }

    LaunchedEffect(Unit) {
        viewModel.refreshAvailability()
    }

    LaunchedEffect(uiState.errorMessage) {
        val message = uiState.errorMessage
        if (!message.isNullOrBlank()) {
            if (
                message.contains("Abo", ignoreCase = true) ||
                message.contains("Membership", ignoreCase = true) ||
                message.contains("Pro oder Creator", ignoreCase = true)
            ) {
                membershipCoordinator.trackUpgradeAfterDeny("ai_chat")
                membershipCoordinator.openMembership(MembershipOpenReason.FeatureLocked, surface = "ai_chat")
            }
            delay(3500)
            viewModel.dismissError()
        }
    }

    LaunchedEffect(localFeedbackMessage) {
        if (!localFeedbackMessage.isNullOrBlank()) {
            delay(3000)
            localFeedbackMessage = null
        }
    }

    LaunchedEffect(uiState.activeSessionId, uiState.activeSessionTitle) {
        renameEditor = renameEditor.synchronizing(historyActionContext, uiState.activeSessionTitle)
    }

    LaunchedEffect(uiState.usageSnapshot?.warningLevel) {
        if (!hasAutoUpgradePrompted && uiState.usageSnapshot?.warningLevel == "critical") {
            hasAutoUpgradePrompted = true
            membershipCoordinator.openMembership(MembershipOpenReason.CriticalUsage, surface = "ai_chat")
        }
    }

    if (showAppFAQ) com.nash.skyos.ui.help.AppFAQDialog(onDismiss = { showAppFAQ = false })
    if (showsAccessNotice) com.nash.skyos.ui.component.AiAccessNoticeSheet(onDismiss = { showsAccessNotice = false })
    Box(Modifier.fillMaxSize()) {
    Scaffold(
        modifier = if (showTopBar) {
            Modifier
                .fillMaxSize()
                .nestedScroll(scrollBehavior.nestedScrollConnection)
        } else {
            Modifier.fillMaxSize()
        },
        containerColor = Color.Transparent,
        contentWindowInsets = WindowInsets(0, 0, 0, 0),
        topBar = if (showTopBar) {
            {
                TopAppBar(
                    title = {
                        SkydownTopBarTitle(
                            title = stringResource(R.string.ai_topbar_title),
                            subtitle = stringResource(R.string.ai_topbar_subtitle),
                        )
                    },
                    colors = skydownTopBarColors(),
                    actions = {
                        androidx.compose.material3.TextButton(onClick = { showAppFAQ = true }) { Text(stringResource(R.string.ai_workspace_help)) }
                    },
                    scrollBehavior = scrollBehavior,
                )
            }
        } else {
            {}
        },
        bottomBar = {
            if (uiState.isAiEnabled) {
                Column(Modifier.fillMaxWidth()
                    .imePadding().navigationBarsPadding(), horizontalAlignment = Alignment.CenterHorizontally) {
                    uiState.usageSnapshot?.let { usage ->
                        AiQuotaExceptionNotice(usage, Modifier.widthIn(max = contentMaxWidth).fillMaxWidth()
                            .padding(horizontal = SkydownUiTokens.screenHorizontalPadding))
                    }
                    if (routedIntent == com.nash.skyos.ui.model.AiChatIntent.Image &&
                        com.nash.skyos.ui.viewmodel.AiPersonaSelectionController.AVAILABLE
                    ) {
                        com.nash.skyos.ui.component.AiPersonaInlineBar(
                            state = personaState, draft = uiState.draft,
                            onSelect = viewModel.personaSelection::select,
                            onDismissSuggestions = viewModel.personaSelection::dismissSuggestions,
                            modifier = Modifier.widthIn(max = contentMaxWidth).fillMaxWidth()
                                .padding(horizontal = SkydownUiTokens.screenHorizontalPadding).padding(top = 8.dp),
                        )
                    }
                    if (routedIntent != com.nash.skyos.ui.model.AiChatIntent.Text) {
                        com.nash.skyos.ui.component.AiIntentChip(routedIntent,
                            onRevertToText = { intentOverride = com.nash.skyos.ui.model.AiChatIntent.Text },
                            modifier = Modifier.widthIn(max = contentMaxWidth).fillMaxWidth()
                                .padding(horizontal = SkydownUiTokens.screenHorizontalPadding).padding(top = 8.dp)
                                .wrapContentWidth(Alignment.Start))
                    }
                    AiThreadFollowUpBar(
                        draft = uiState.draft,
                        isWorking = uiState.botPhase.isBusy,
                        canSend = viewModel.canSendTextFollowUp(),
                        onDraftChanged = viewModel::updateDraft,
                        onOpenFullComposer = { showPromptComposer = true },
                        onStop = viewModel::stopResponse,
                        onSend = {
                            val intent = routedIntent
                            intentOverride = null
                            when (intent) {
                                com.nash.skyos.ui.model.AiChatIntent.Text -> viewModel.sendTextFollowUp()
                                com.nash.skyos.ui.model.AiChatIntent.Image -> viewModel.generateVisual(uiState.draft)
                                is com.nash.skyos.ui.model.AiChatIntent.Agent -> {
                                    val prompt = uiState.draft
                                    viewModel.updateDraft("")
                                    onAgentPrompt?.invoke(prompt)
                                }
                            }
                            dismissKeyboard()
                        },
                        modifier = Modifier.widthIn(max = contentMaxWidth).fillMaxWidth()
                            .padding(horizontal = SkydownUiTokens.screenHorizontalPadding).padding(top = 12.dp, bottom = 4.dp),
                    )
                    uiState.usageSnapshot?.let { usage ->
                        androidx.compose.material3.TextButton(
                            onClick = {
                                if (usagePresentationContext == currentUsageContext()) {
                                    usageSheetContext = usagePresentationContext
                                    showUsageDetails = true
                                }
                            },
                            modifier = Modifier.testTag("ai.usage.inline"),
                        ) {
                            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                com.nash.skyos.ui.component.AiUsageQuota.remainingFraction(usage.remainingForKind, usage.limitForKind, usage.usageUnit)
                                    ?.let { com.nash.skyos.ui.component.AiUsageRing(it, usage.warningLevel) }
                                val percent = com.nash.skyos.ui.component.AiUsageQuota.remainingPercent(usage.remainingForKind, usage.limitForKind, usage.usageUnit)
                                Text(usageSummary(usage) + (percent?.let { " · $it %" } ?: ""), style = MaterialTheme.typography.labelMedium,
                                    color = MaterialTheme.colorScheme.onSurfaceVariant, maxLines = 1)
                            }
                        }
                    }
                    com.nash.skyos.ui.component.AiPrivacyHintLine(
                        draft = uiState.draft,
                        modifier = Modifier.widthIn(max = contentMaxWidth).fillMaxWidth()
                            .padding(horizontal = SkydownUiTokens.screenHorizontalPadding).padding(bottom = 8.dp),
                    )
                }
            }
        },
    ) { innerPadding ->
        val sessionHeaderTopPadding = innerPadding.calculateTopPadding() + if (showTopBar) 2.dp else 0.dp
        val sessionHeaderReservedHeight = 64.dp

        Box(
            modifier = Modifier
                .fillMaxSize()
                .testTag("ai.screen.root")
                .then(if (showTopBar) Modifier.skydownAtmosphereBackground(
                    world = SkydownAtmosphereWorld.Intelligence) else Modifier)
        ) {
            Box(
                modifier = Modifier.fillMaxSize(),
                contentAlignment = Alignment.TopCenter,
            ) {
                if (uiState.isAiEnabled && uiState.messages.isEmpty()) {
                    Box(
                        modifier = Modifier
                            .widthIn(max = contentMaxWidth)
                            .fillMaxWidth()
                            .fillMaxHeight()
                            .padding(
                                start = SkydownUiTokens.screenHorizontalPadding,
                                top = sessionHeaderTopPadding + sessionHeaderReservedHeight,
                                end = SkydownUiTokens.screenHorizontalPadding,
                                bottom = innerPadding.calculateBottomPadding() + 16.dp,
                            ),
                    ) {
                        AiWelcomePanel(allowsAgent = onAgentPrompt != null, onOpenWorkflows = onOpenWorkflows, onOpenCoWriter = onOpenCoWriter, banner = {
                            com.nash.skyos.ui.component.AiWorkspaceChatBanner(
                                project = workspaceState.project(uiState.activeSessionId),
                                assistant = workspaceState.assistant(uiState.activeSessionId),
                                onStarter = { starter ->
                                    if (!uiState.botPhase.isBusy) {
                                        viewModel.updateComposerMode(AiComposerMode.Text)
                                        viewModel.updateTextMode(AiTextMode.General)
                                        viewModel.updateDraft(starter)
                                    }
                                })
                        }, status = {
                            if (!showPromptComposer) com.nash.skyos.ui.component.AiRequestStatusCard(uiState.botPhase)
                        }) { prompt ->
                            if (!uiState.botPhase.isBusy) {
                                if (uiState.draft.isBlank()) {
                                    viewModel.updateComposerMode(AiComposerMode.Text)
                                    viewModel.updateTextMode(AiTextMode.General)
                                    viewModel.updateDraft(prompt)
                                } else pendingWelcomeStarter = prompt
                            }
                        }
                    }
                } else {
                    LazyColumn(
                        state = listState,
                        modifier = Modifier
                            .testTag("ai.message.list")
                            .widthIn(max = contentMaxWidth)
                            .fillMaxWidth()
                            .fillMaxHeight(),
                        contentPadding = PaddingValues(
                            start = SkydownUiTokens.screenHorizontalPadding,
                            top = if (showTopBar) {
                                innerPadding.calculateTopPadding() + if (uiState.isAiEnabled) sessionHeaderReservedHeight else 0.dp
                            } else {
                                if (uiState.isAiEnabled) sessionHeaderReservedHeight else 0.dp
                            },
                            end = SkydownUiTokens.screenHorizontalPadding,
                            bottom = innerPadding.calculateBottomPadding() + 16.dp,
                        ),
                        verticalArrangement = Arrangement.spacedBy(if (compactLayout) SkydownUiTokens.stackSpacingMicro else SkydownUiTokens.stackSpacingPill),
                    ) {
                        if (!uiState.isAiEnabled) {
                            item {
                                AiDisabledCard()
                            }
                        } else {
                            items(uiState.messages, key = { it.id }) { message ->
                                AiMessageBubble(
                                    message = message,
                                    compactLayout = compactLayout,
                                    tier = uiState.godaiTier,
                                    onSaveImage = requestGeneratedImageSave,
                                    onFeedback = { messageText, type ->
                                        showLocalFeedback(messageText, type)
                                    },
                                )
                            }

                            item(key = "ai.request.feedback") {
                                if (!showPromptComposer) com.nash.skyos.ui.component.AiRequestStatusCard(uiState.botPhase)
                            }
                            item(key = "ai.conversation.end") {
                                Spacer(modifier = Modifier.height(2.dp))
                            }
                        }
                    }
                }

                if (uiState.isAiEnabled) {
                    Box(
                        modifier = Modifier
                            .align(Alignment.TopCenter)
                            .widthIn(max = contentMaxWidth)
                            .fillMaxWidth()
                            .padding(
                                start = SkydownUiTokens.screenHorizontalPadding,
                                top = sessionHeaderTopPadding,
                                end = SkydownUiTokens.screenHorizontalPadding,
                                bottom = 10.dp,
                            ),
                    ) {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                        SkydownPremiumIconAction(icon = Icons.AutoMirrored.Filled.MenuOpen,
                            contentDescription = stringResource(R.string.ai_sidebar_open),
                            onClick = { showSidebar = true },
                            enabled = !uiState.botPhase.isBusy,
                            accent = MaterialTheme.colorScheme.primary, size = 44.dp,
                            modifier = Modifier.testTag("ai.sidebar.open"))
                        AiConversationSessionStrip(
                            title = uiState.activeSessionTitle,
                            subtitle = activeSessionSubtitle,
                            accent = MaterialTheme.colorScheme.primary,
                            enabled = !uiState.botPhase.isBusy,
                            canDelete = uiState.activeSessionId != null,
                            showsManagementActions = false,
                            compact = true,
                            contextKey = "${com.nash.skyos.ui.component.LocalSessionUser.current?.id}:${uiState.activeSessionId}",
                            modifier = Modifier.weight(1f),
                            onOpenSessions = { showSessionsSheet = true },
                            onRefreshChat = viewModel::refreshActiveConversation,
                            onDeleteChat = { pendingDeleteContext = historyActionContext },
                        )
                        // Wie ChatGPT/Claude/Gemini und iOS (Owner 04.12.): Umschalter, „Neuer Chat“ und genau ein „…“-Menü.
                        SkydownPremiumIconAction(icon = Icons.Default.EditNote,
                            contentDescription = stringResource(R.string.ai_sessions_new),
                            onClick = { startWorkspaceChat(null, null) },
                            enabled = !uiState.botPhase.isBusy &&
                                (uiState.messages.isNotEmpty() || workspaceState.assignment(uiState.activeSessionId) != null),
                            accent = MaterialTheme.colorScheme.primary, size = 44.dp,
                            modifier = Modifier.testTag("ai.chat.new"))
                        Box {
                            SkydownPremiumIconAction(icon = Icons.Default.MoreHoriz,
                                contentDescription = stringResource(R.string.ai_workspace_actions), onClick = { showsHelpMenu = true },
                                accent = MaterialTheme.colorScheme.primary, size = 44.dp)
                            androidx.compose.material3.DropdownMenu(expanded = showsHelpMenu, onDismissRequest = { showsHelpMenu = false }) {
                                androidx.compose.material3.DropdownMenuItem(text = { Text(stringResource(R.string.ai_session_refresh)) },
                                    leadingIcon = { Icon(Icons.Default.Refresh, null) }, enabled = !uiState.botPhase.isBusy,
                                    onClick = { showsHelpMenu = false; viewModel.refreshActiveConversation() })
                                androidx.compose.material3.DropdownMenuItem(
                                    text = { Text(stringResource(R.string.ai_sessions_delete_all), color = MaterialTheme.colorScheme.error) },
                                    leadingIcon = { Icon(Icons.Default.Delete, null, tint = MaterialTheme.colorScheme.error) },
                                    enabled = !uiState.botPhase.isBusy && uiState.sessions.any { it.promptCount > 0 || it.preview.isNotBlank() },
                                    onClick = { showsHelpMenu = false; pendingDeleteContext = historyActionContext })
                                androidx.compose.material3.HorizontalDivider()
                                androidx.compose.material3.DropdownMenuItem(text = { Text(stringResource(R.string.ai_workspace_usage_details)) },
                                    leadingIcon = { Icon(Icons.Default.Info, null) },
                                    modifier = Modifier.testTag("ai.usage.details"),
                                    onClick = {
                                        showsHelpMenu = false
                                        if (usagePresentationContext == currentUsageContext()) {
                                            usageSheetContext = usagePresentationContext
                                            showUsageDetails = true
                                        }
                                    })
                                if (!showTopBar) {
                                    androidx.compose.material3.DropdownMenuItem(text = { Text(stringResource(R.string.ai_workspace_help)) },
                                        leadingIcon = { Icon(Icons.AutoMirrored.Filled.HelpOutline, null) },
                                        onClick = { showsHelpMenu = false; showAppFAQ = true })
                                    androidx.compose.material3.DropdownMenuItem(text = { Text(stringResource(R.string.guided_tools_tour_practice_the_ai_chat)) },
                                        leadingIcon = { Icon(Icons.Default.School, null) },
                                        onClick = { showsHelpMenu = false; com.nash.skyos.ui.help.GuidedToolsTour.start() },
                                        modifier = Modifier.testTag("tour.start"))
                                    androidx.compose.material3.DropdownMenuItem(text = { Text(stringResource(R.string.ai_hub_access_details)) },
                                        leadingIcon = { Icon(Icons.Default.Info, null) },
                                        onClick = { showsHelpMenu = false; showsAccessNotice = true })
                                }
                            }
                        }
                        }
                    }
                }
            }

            ToastHost(
                message = localFeedbackMessage ?: uiState.errorMessage,
                type = if (localFeedbackMessage != null) localFeedbackType else ToastType.Error,
                modifier = Modifier
                    .align(Alignment.BottomCenter)
                    .padding(bottom = innerPadding.calculateBottomPadding() + 12.dp),
            )

            if (showPromptComposer) {
                val continuesConversation = promptComposerSession == historyActionContext
                ModalBottomSheet(
                    onDismissRequest = {
                        promptComposerAwaitingResult = false
                        showPromptComposer = false
                    },
                    sheetState = promptSheetState,
                    shape = skydownPremiumSheetShape(),
                    containerColor = skydownPremiumSheetContainerColor(),
                    contentColor = skydownPremiumSheetContentColor(),
                    scrimColor = skydownPremiumSheetScrimColor(),
                    tonalElevation = 0.dp,
                    dragHandle = { SkydownPremiumSheetDragHandle() },
                ) {
                    AiPromptComposerSheet(
                        draft = uiState.draft,
                        composerMode = uiState.composerMode,
                        textMode = uiState.textMode,
                        selectedLevel = uiState.selectedLevel,
                        botPhase = uiState.botPhase,
                        continuesConversation = continuesConversation,
                        quickPrompts = aiStarterResources(uiState.textMode).map { stringResource(it) },
                        visualPrompts = uiState.visualPrompts,
                        personaSlot = {
                            if (com.nash.skyos.ui.viewmodel.AiPersonaSelectionController.AVAILABLE) com.nash.skyos.ui.component.AiPersonaPickerSection(
                                state = personaState, draft = uiState.draft, enabled = !uiState.botPhase.isBusy,
                                onReload = viewModel.personaSelection::reload,
                                onSelect = viewModel.personaSelection::select,
                                onDismissSuggestions = viewModel.personaSelection::dismissSuggestions,
                            )
                        },
                        onDismiss = {
                            promptComposerAwaitingResult = false
                            showPromptComposer = false
                        },
                        onDraftChanged = viewModel::updateDraft,
                        onComposerModeChange = viewModel::updateComposerMode,
                        onTextModeChange = viewModel::updateTextMode,
                        onLevelChange = viewModel::updateLevel,
                        onStop = {
                            promptComposerAwaitingResult = false
                            viewModel.stopResponse()
                            showPromptComposer = false
                        },
                        onSend = {
                            val current = viewModel.uiState.value
                            if (historyActionContext == AiConversationActionContext("bot:${current.accountRevision}", current.activeSessionId)) {
                                val didStart = viewModel.submitComposerDraft(inNewConversation = !continuesConversation)
                                val submitted = viewModel.uiState.value
                                promptComposerAwaitingResult = didStart && submitted.botPhase.isBusy
                                if (promptComposerAwaitingResult) {
                                    promptComposerSession = AiConversationActionContext("bot:${submitted.accountRevision}", submitted.activeSessionId)
                                    dismissKeyboard()
                                }
                                if (didStart && submitted.botPhase.presentsCompletedAnswer) showPromptComposer = false
                            }
                        },
                    )
                }
            }

            if (showSessionsSheet) {
                AiConversationSessionsSheet(
                    title = stringResource(R.string.ai_sessions_title),
                    contextKey = "bot:${uiState.accountRevision}",
                    sessions = uiState.sessions,
                    activeSessionId = uiState.activeSessionId,
                    renameDraft = renameDraft,
                    accent = MaterialTheme.colorScheme.primary,
                    enabled = !uiState.botPhase.isBusy,
                    onRenameDraftChanged = { renameEditor = renameEditor.synchronizing(historyActionContext, uiState.activeSessionTitle).editing(it) },
                    onDismiss = { showSessionsSheet = false },
                    onSelectSession = { sessionId ->
                        if (viewModel.openConversation(sessionId)) showSessionsSheet = false
                    },
                    onRenameActiveSession = {
                        val latest = viewModel.uiState.value
                        val current = AiConversationActionContext("bot:${latest.accountRevision}", latest.activeSessionId)
                        if (!historyActionContext.allows(current, latest.botPhase.isBusy)) false else {
                            val editor = renameEditor.synchronizing(current, latest.activeSessionTitle)
                            val applied = viewModel.renameActiveConversation(editor.text)
                            if (applied) renameEditor = editor.acceptingLocalTitle(viewModel.uiState.value.activeSessionTitle, editor.text, current)
                            applied
                        }
                    },
                    onDeleteActiveSession = { },
                    onDeleteSession = { viewModel.deleteConversation(it) },
                    onDeleteAllSessions = { viewModel.deleteAllConversations() },
                )
            }
        }

        if (showUsageDetails && usageSheetContext == usagePresentationContext) {
            ModalBottomSheet(onDismissRequest = { showUsageDetails = false },
                shape = skydownPremiumSheetShape(), containerColor = skydownPremiumSheetContainerColor(),
                contentColor = skydownPremiumSheetContentColor(), scrimColor = skydownPremiumSheetScrimColor()) {
                Column(Modifier.fillMaxWidth().verticalScroll(rememberScrollState()).padding(20.dp),
                    verticalArrangement = Arrangement.spacedBy(12.dp)) {
                    Text(stringResource(R.string.ai_workspace_usage_details), style = MaterialTheme.typography.titleLarge)
                    uiState.usageSnapshot?.let { usage ->
                        AiRevenueUsageCard(usage, uiState.planLabel)
                    }
                    BrandActionButton(text = stringResource(R.string.ai_membership_title_short),
                        onClick = {
                            if (usageSheetContext == currentUsageContext()) {
                                showUsageDetails = false
                                membershipCoordinator.openMembership(MembershipOpenReason.Manual, surface = "ai_usage_details")
                            }
                        },
                        accent = MaterialTheme.colorScheme.primary)
                }
            }
        }
        // Im „…“-Menü steht „Alle Chats löschen“ (Owner 04.12.); einzelne Chats löscht man im Verlauf.
        pendingDeleteContext?.let { pending ->
            com.nash.skyos.ui.component.AiConversationDeleteAllDialog(enabled = pending.allows(historyActionContext, uiState.botPhase.isBusy),
                onConfirm = {
                    val latest = viewModel.uiState.value
                    val current = AiConversationActionContext("bot:${latest.accountRevision}", latest.activeSessionId)
                    if (pending.allows(current, latest.botPhase.isBusy)) viewModel.deleteAllConversations()
                    pendingDeleteContext = null
                }, onDismiss = { pendingDeleteContext = null })
        }

        if (membershipState.isOpen) {
            AiMembershipSheet(
                state = membershipState,
                onDismiss = { membershipCoordinator.closeMembership() },
                onToggleAnnual = { membershipCoordinator.setAnnualOption(it) },
                onUpgradeCreator = {
                    val activity = membershipActivity ?: run { membershipCoordinator.hostUnavailable(); return@AiMembershipSheet }
                    membershipCoordinator.purchaseSelectedPlan(activity, "Creator") {
                        AppContainer.refreshCurrentUser()
                    }
                },
                onUpgradeStudio = {
                    val activity = membershipActivity ?: run { membershipCoordinator.hostUnavailable(); return@AiMembershipSheet }
                    membershipCoordinator.purchaseSelectedPlan(activity, "Studio") {
                        AppContainer.refreshCurrentUser()
                    }
                },
                onRestore = {
                    membershipCoordinator.restore()
                },
                onManage = { membershipActivity?.let(membershipCoordinator::manageSubscriptions) ?: membershipCoordinator.hostUnavailable() },
                onReload = membershipCoordinator::reloadProducts,
            )
        }
    }
    com.nash.skyos.ui.component.AiWorkspaceDrawer(visible = showSidebar, onDismiss = { showSidebar = false }) {
        com.nash.skyos.ui.component.AiWorkspaceSidebar(
            state = workspaceState,
            sessions = uiState.sessions,
            activeSessionId = uiState.activeSessionId,
            isBusy = uiState.botPhase.isBusy,
            onNewChat = ::startWorkspaceChat,
            onOpenSession = { viewModel.openConversation(it) },
            onDeleteSession = { viewModel.deleteConversation(it) },
            onOpenCoWriter = onOpenCoWriter,
            onSelectProject = workspaceViewModel::selectProject,
            onMoveToProject = workspaceViewModel::moveToProject,
            onEditProject = { workspaceEditor = com.nash.skyos.ui.component.AiWorkspaceEditorTarget.Project(it) },
            onEditAssistant = { workspaceEditor = com.nash.skyos.ui.component.AiWorkspaceEditorTarget.Assistant(it) },
            onDeleteProject = workspaceViewModel::deleteProject,
            onDeleteAssistant = workspaceViewModel::deleteAssistant,
            onDismissError = workspaceViewModel::dismissError,
            onClose = { showSidebar = false },
            onOpenKnowledge = { showKnowledge = true },
        )
    }
    androidx.activity.compose.BackHandler(enabled = showSidebar) { showSidebar = false }
    }
    if (showKnowledge) com.nash.skyos.ui.component.AiKnowledgeSheet(
        workspace = workspaceState,
        chatCount = uiState.sessions.count { it.promptCount > 0 },
        onEditProject = { workspaceEditor = com.nash.skyos.ui.component.AiWorkspaceEditorTarget.Project(it) },
        onEditAssistant = { workspaceEditor = com.nash.skyos.ui.component.AiWorkspaceEditorTarget.Assistant(it) },
        onDeleteAllChats = { viewModel.deleteAllConversations() },
        onClose = { showKnowledge = false },
    )
    workspaceEditor?.let { target ->
        com.nash.skyos.ui.component.AiWorkspaceEditorSheet(
            target = target,
            isSaving = workspaceState.isSaving,
            errorMessage = workspaceState.errorMessage,
            onDismiss = { workspaceEditor = null; workspaceViewModel.dismissError() },
            onSaveProject = { existing, name, instructions, icon ->
                workspaceViewModel.saveProject(existing, name, instructions, icon) { workspaceEditor = null }
            },
            onSaveAssistant = { existing, name, instructions, icon, starters ->
                workspaceViewModel.saveAssistant(existing, name, instructions, icon, starters) { workspaceEditor = null }
            },
        )
    }
}

private fun aiLevelSubtitleResId(level: AiExperienceLevel): Int = when (level) {
    AiExperienceLevel.Standard -> R.string.ai_level_standard_subtitle
    AiExperienceLevel.Advanced -> R.string.ai_level_advanced_subtitle
    AiExperienceLevel.Pro -> R.string.ai_level_pro_subtitle
}


@Composable
private fun AiWelcomePanel(
    allowsAgent: Boolean = false,
    onOpenWorkflows: (() -> Unit)? = null,
    onOpenCoWriter: (() -> Unit)? = null,
    banner: @Composable () -> Unit = {},
    status: @Composable () -> Unit = {},
    onSelect: (String) -> Unit,
) {
    Column(
        modifier = Modifier.fillMaxSize().verticalScroll(rememberScrollState()).testTag("ai.welcome"),
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.screenSectionSpacing),
    ) {
        banner()
        SkydownWorldSectionHeader(
            section = "Skydown AI",
            title = stringResource(R.string.ai_welcome_title),
            message = stringResource(R.string.ai_welcome_subtitle),
            world = SkydownAtmosphereWorld.Intelligence,
        ) {
            // Startvorschläge sofort sichtbar als Chips (Owner 04.12., wie iOS) statt in einer Klappe. Chips brechen
            // nur als Ganzes in die nächste Zeile um, nie ihr Text.
            @OptIn(androidx.compose.foundation.layout.ExperimentalLayoutApi::class)
            androidx.compose.foundation.layout.FlowRow(Modifier.fillMaxWidth().testTag("ai.welcome.starters"),
                horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill)) {
                AiWelcomeChip(R.string.ai_welcome_copy, R.string.ai_welcome_copy_prompt, Icons.Default.Edit, onSelect)
                AiWelcomeChip(R.string.ai_welcome_release, R.string.ai_welcome_release_prompt, Icons.Default.MusicNote, onSelect)
                AiWelcomeChip(R.string.ai_welcome_video, R.string.ai_welcome_video_prompt, Icons.Default.PlayCircle, onSelect)
                AiWelcomeChip(R.string.ai_welcome_image, R.string.ai_welcome_image_prompt, Icons.Default.Image, onSelect)
                if (allowsAgent) AiWelcomeChip(R.string.ai_welcome_reminder, R.string.ai_welcome_reminder_prompt, Icons.Default.Bolt, onSelect)
            }
            // Co-Writer und Automationen als ruhige Zeilen statt dominanter Knöpfe (Owner 04.12.).
            Column {
                if (onOpenCoWriter != null) AiWelcomeQuietRow(stringResource(R.string.ai_welcome_cowriter), Icons.Default.Mic,
                    onOpenCoWriter, Modifier.testTag("ai.welcome.cowriter"))
                if (onOpenWorkflows != null) AiWelcomeQuietRow(stringResource(R.string.ai_welcome_workflows), Icons.Default.Layers,
                    onOpenWorkflows, Modifier.testTag("ai.welcome.workflows"))
            }
        }
        status()
        Spacer(Modifier.height(24.dp))
    }
}

@Composable
private fun AiWelcomeChip(title: Int, prompt: Int, icon: androidx.compose.ui.graphics.vector.ImageVector, onSelect: (String) -> Unit) {
    val promptText = stringResource(prompt)
    androidx.compose.material3.AssistChip(onClick = { onSelect(promptText) },
        label = { Text(stringResource(title), maxLines = 1, softWrap = false) },
        leadingIcon = { Icon(icon, null, Modifier.size(18.dp)) },
        modifier = Modifier.heightIn(min = 44.dp),
        shape = androidx.compose.foundation.shape.CircleShape)
}

@Composable
private fun AiWelcomeQuietRow(title: String, icon: androidx.compose.ui.graphics.vector.ImageVector, onClick: () -> Unit,
    modifier: Modifier = Modifier) {
    Row(modifier.fillMaxWidth().heightIn(min = 48.dp).clickable(role = androidx.compose.ui.semantics.Role.Button, onClick = onClick),
        verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(12.dp)) {
        Icon(icon, null, tint = MaterialTheme.colorScheme.tertiary)
        Text(title, style = MaterialTheme.typography.bodyLarge, modifier = Modifier.weight(1f))
        Icon(Icons.AutoMirrored.Filled.KeyboardArrowRight, null, tint = MaterialTheme.colorScheme.onSurfaceVariant)
    }
}

@Composable
private fun AiThreadFollowUpBar(
    draft: String,
    isWorking: Boolean,
    canSend: Boolean,
    onDraftChanged: (String) -> Unit,
    onOpenFullComposer: () -> Unit,
    onSend: () -> Unit,
    onStop: () -> Unit,
    modifier: Modifier = Modifier,
) {
    val focusManager = LocalFocusManager.current
    val keyboardController = LocalSoftwareKeyboardController.current
    val dictation = com.nash.skyos.ui.component.rememberAiDictationController()
    val currentDraft by androidx.compose.runtime.rememberUpdatedState(draft)
    val currentOnDraftChanged by androidx.compose.runtime.rememberUpdatedState(onDraftChanged)
    val startDictation: () -> Unit = {
        // Entwurf vor dem Diktat bleibt stehen; das Live-Transkript wird dahinter gesetzt und bleibt editierbar (iOS gleich).
        val base = currentDraft.trim()
        dictation.start { transcript -> currentOnDraftChanged(if (base.isEmpty()) transcript else "$base $transcript") }
    }
    val submit: () -> Unit = {
        if (canSend && !isWorking) {
            dictation.cancel()
            focusManager.clearFocus(force = true)
            keyboardController?.hide()
            onSend()
        }
    }
    // Ein Composer wie bei ChatGPT, Claude und Gemini (Stand 2026, wie iOS): Text oben, Werkzeuge darunter, eine Fläche.
    val composerShape = androidx.compose.foundation.shape.RoundedCornerShape(SkydownUiTokens.elevatedPanelRadius)
    val promptLabel = stringResource(R.string.ai_composer_prompt)
    Column(
        modifier.fillMaxWidth().clip(composerShape)
            .background(MaterialTheme.colorScheme.surfaceContainerHigh.copy(alpha = 0.92f))
            .border(SkydownUiTokens.elevationHairline, MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.35f), composerShape)
            .padding(horizontal = 6.dp).padding(top = 4.dp),
    ) {
        androidx.compose.foundation.text.BasicTextField(
            value = draft,
            onValueChange = onDraftChanged,
            modifier = Modifier.fillMaxWidth().padding(start = 10.dp, end = 10.dp, top = 10.dp, bottom = 4.dp)
                .testTag("ai.thread.followup.field").semantics { contentDescription = promptLabel },
            textStyle = MaterialTheme.typography.bodyLarge.copy(color = MaterialTheme.colorScheme.onSurface),
            cursorBrush = androidx.compose.ui.graphics.SolidColor(MaterialTheme.colorScheme.primary),
            minLines = 1,
            maxLines = 4,
            keyboardOptions = KeyboardOptions(imeAction = if (isWorking) ImeAction.Default else ImeAction.Send),
            keyboardActions = KeyboardActions(onSend = { submit() }),
            decorationBox = { innerField ->
                Box {
                    if (draft.isEmpty()) Text(
                        stringResource(if (isWorking) R.string.ai_thread_next_draft_placeholder else R.string.ai_thread_followup_placeholder),
                        style = MaterialTheme.typography.bodyLarge, color = MaterialTheme.colorScheme.onSurfaceVariant, maxLines = 1,
                    )
                    innerField()
                }
            },
        )
        run {
            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp), verticalAlignment = Alignment.Bottom) {
                SkydownPremiumIconAction(
                    icon = Icons.Filled.Settings,
                    contentDescription = stringResource(R.string.ai_thread_open_full_composer_a11y),
                    onClick = {
                        if (!isWorking) {
                            focusManager.clearFocus(force = true)
                            keyboardController?.hide()
                            onOpenFullComposer()
                        }
                    },
                    enabled = !isWorking,
                    modifier = Modifier.testTag("ai.composer.open"),
                    accent = MaterialTheme.colorScheme.primary,
                    size = 48.dp,
                    iconSize = 19.dp,
                )
                Spacer(Modifier.weight(1f))
                com.nash.skyos.ui.component.AiDictationButton(controller = dictation, onStart = startDictation)
                SkydownPremiumIconAction(
                    icon = if (isWorking) Icons.Filled.Stop else Icons.AutoMirrored.Filled.Send,
                    contentDescription = stringResource(if (isWorking) R.string.ai_response_stop else R.string.ai_thread_send_a11y),
                    onClick = if (isWorking) onStop else submit,
                    accent = MaterialTheme.colorScheme.primary,
                    enabled = isWorking || canSend,
                    size = 48.dp,
                    iconSize = 19.dp,
                )
            }
        }
    }
}


@OptIn(ExperimentalLayoutApi::class)
@Composable
private fun AiPromptComposerSheet(
    draft: String,
    composerMode: AiComposerMode,
    textMode: AiTextMode,
    selectedLevel: AiExperienceLevel,
    botPhase: BotInteractionPhase,
    continuesConversation: Boolean,
    quickPrompts: List<String>,
    visualPrompts: List<AiVisualPrompt>,
    personaSlot: @Composable () -> Unit = {},
    onDismiss: () -> Unit,
    onDraftChanged: (String) -> Unit,
    onComposerModeChange: (AiComposerMode) -> Unit,
    onTextModeChange: (AiTextMode) -> Unit,
    onLevelChange: (AiExperienceLevel) -> Unit,
    onSend: () -> Unit,
    onStop: () -> Unit,
) {
    val composerAccent = if (composerMode == AiComposerMode.Visual) {
        MaterialTheme.colorScheme.secondary
    } else {
        MaterialTheme.colorScheme.primary
    }
    var pendingStarter by remember { mutableStateOf<String?>(null) }
    val selectStarter: (String) -> Unit = { text ->
        if (!botPhase.isBusy) {
            if (draft.isBlank()) onDraftChanged(text) else pendingStarter = text
        }
    }
    com.nash.skyos.ui.component.PromptStarterConfirmation(
        candidate = pendingStarter, canReplace = !botPhase.isBusy,
        onReplace = onDraftChanged, onDismiss = { pendingStarter = null },
    )
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .fillMaxHeight(0.92f)
            .skydownAtmosphereBackground(world = SkydownAtmosphereWorld.Intelligence)
            .verticalScroll(rememberScrollState())
            .windowInsetsPadding(WindowInsets.ime.union(WindowInsets.navigationBars).only(WindowInsetsSides.Bottom))
            .padding(horizontal = 18.dp)
            .padding(top = 8.dp, bottom = 28.dp),
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingRelaxed),
    ) {
        com.nash.skyos.ui.component.PromptStageHeader(
            title = stringResource(if (continuesConversation) R.string.ai_composer_prompt else R.string.ai_composer_new_request_title),
            subtitle = stringResource(if (continuesConversation) R.string.ai_composer_new_request_subtitle else R.string.ai_composer_new_chat_hint),
            icon = if (composerMode == AiComposerMode.Visual) Icons.Default.AutoAwesome else Icons.AutoMirrored.Filled.Send,
            accent = composerAccent, onDismiss = onDismiss,
        )

        com.nash.skyos.ui.component.AiRequestStatusCard(botPhase)

        Text(
            text = stringResource(R.string.ai_composer_prompt),
            style = MaterialTheme.typography.labelSmall,
            fontWeight = FontWeight.Black,
            color = composerAccent,
        )

        SkydownPremiumTextField(
            value = draft,
            onValueChange = onDraftChanged,
            label = stringResource(R.string.ai_composer_prompt),
            modifier = Modifier.fillMaxWidth(),
            placeholderContent = {
                Text(
                    if (composerMode == AiComposerMode.Text) {
                        stringResource(textMode.placeholderRes)
                    } else {
                        stringResource(R.string.ai_composer_visual_placeholder)
                    },
                )
            },
            singleLine = false,
            minLines = 4,
            maxLines = 9,
            cornerRadius = SkydownUiTokens.heroCornerRadius,
            accent = composerAccent,
            enabled = !botPhase.isBusy,
            keyboardOptions = KeyboardOptions(imeAction = ImeAction.Send),
            keyboardActions = KeyboardActions(onSend = {
                if (draft.isNotBlank() && !botPhase.isBusy) {
                    onSend()
                }
            }),
        )

        if (composerMode == AiComposerMode.Visual) personaSlot()

        com.nash.skyos.ui.component.PromptOptionalSection(
            title = stringResource(R.string.ai_composer_options),
            summary = if (composerMode == AiComposerMode.Visual) {
                stringResource(R.string.ai_composer_summary_visual, stringResource(R.string.ai_chip_visual), selectedLevel.title)
            } else {
                stringResource(R.string.ai_composer_summary_text, stringResource(R.string.ai_chip_text),
                    stringResource(textMode.titleRes), selectedLevel.title)
            },
            accent = composerAccent,
        ) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill),
            ) {
                BrandActionButton(
                    text = stringResource(R.string.ai_chip_text),
                    onClick = { onComposerModeChange(AiComposerMode.Text) },
                    enabled = !botPhase.isBusy,
                    accent = MaterialTheme.colorScheme.primary,
                    filled = composerMode == AiComposerMode.Text,
                    compact = true,
                    modifier = Modifier.weight(1f),
                )
                BrandActionButton(
                    text = stringResource(R.string.ai_chip_visual),
                    onClick = { onComposerModeChange(AiComposerMode.Visual) },
                    enabled = !botPhase.isBusy,
                    accent = MaterialTheme.colorScheme.secondary,
                    filled = composerMode == AiComposerMode.Visual,
                    compact = true,
                    modifier = Modifier.weight(1f),
                )
            }

            if (composerMode == AiComposerMode.Text) {
                FlowRow(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
                    verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
                ) {
                    AiTextMode.entries.forEach { mode ->
                        val isSelected = mode == textMode
                        BrandStatusChip(
                            text = stringResource(mode.titleRes),
                            accent = if (isSelected) composerAccent else MaterialTheme.colorScheme.onSurface.copy(alpha = 0.72f),
                            isActive = isSelected,
                            onClick = if (botPhase.isBusy) null else ({ onTextModeChange(mode) }),
                        )
                    }
                }
            }

            FlowRow(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
                verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
            ) {
                AiExperienceLevel.entries.forEach { level ->
                    val isSelected = level == selectedLevel
                    BrandStatusChip(
                        text = level.title,
                        accent = if (isSelected) composerAccent else MaterialTheme.colorScheme.onSurface.copy(alpha = 0.72f),
                        isActive = isSelected,
                        onClick = if (botPhase.isBusy) null else ({ onLevelChange(level) }),
                    )
                }
            }

            Text(
                text = stringResource(aiLevelSubtitleResId(selectedLevel)),
                style = MaterialTheme.typography.labelSmall,
                fontWeight = FontWeight.SemiBold,
                color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.66f),
                maxLines = 2,
                overflow = TextOverflow.Ellipsis,
            )
        }

        com.nash.skyos.ui.component.PromptOptionalSection(
            title = stringResource(R.string.ai_prompt_library_title),
            summary = stringResource(R.string.ai_prompt_library_subtitle),
            accent = composerAccent,
        ) {
            if (composerMode == AiComposerMode.Text) {
                QuickPromptCard(
                    prompts = quickPrompts,
                    compactLayout = true,
                    onPromptSelected = selectStarter,
                )
            } else {
                VisualPromptCard(
                    prompts = visualPrompts,
                    compactLayout = true,
                    onPromptSelected = selectStarter,
                )
            }
        }

        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill, Alignment.End),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            val retrying = continuesConversation && botPhase == BotInteractionPhase.Retryable
            BrandActionButton(
                text = stringResource(when {
                    botPhase.isBusy -> R.string.ai_response_stop
                    retrying -> R.string.ai_decision_state_retry
                    composerMode == AiComposerMode.Text -> R.string.ai_action_send
                    else -> R.string.ai_action_render
                }),
                onClick = if (botPhase.isBusy) onStop else onSend,
                accent = composerAccent,
                icon = when {
                    botPhase.isBusy -> Icons.Filled.Stop
                    retrying -> Icons.Filled.Refresh
                    else -> Icons.AutoMirrored.Filled.Send
                },
                filled = true,
                compact = false,
                modifier = Modifier.fillMaxWidth(),
                enabled = botPhase.isBusy || draft.isNotBlank(),
            )
        }
    }
}

@Composable
private fun AiQuotaExceptionNotice(usage: com.nash.skyos.data.AiUsageSnapshot, modifier: Modifier = Modifier) {
    val warning = when (usage.warningLevel) {
        "critical" -> stringResource(R.string.ai_warning_critical)
        "high" -> stringResource(R.string.ai_warning_high)
        else -> ""
    }
    val retry = if (usage.retryAfterSeconds > 0) stringResource(R.string.ai_retry_in_seconds, usage.retryAfterSeconds) else ""
    if (warning.isBlank() && usage.userFacingReason.isBlank() && retry.isBlank() && usage.lowerCostOption.isBlank()) return
    val text = listOf(warning, usage.userFacingReason, retry, usage.lowerCostOption, usage.resetHint)
        .map(String::trim).filter(String::isNotBlank).joinToString("\n")
    SelectionContainer(modifier.clip(RoundedCornerShape(12.dp))
        .background(MaterialTheme.colorScheme.primary.copy(alpha = 0.08f)).padding(10.dp)) {
        Text(text, style = MaterialTheme.typography.labelSmall, color = MaterialTheme.colorScheme.onSurface,
            modifier = Modifier.fillMaxWidth().testTag("ai.usage.exception"))
    }
}

@Composable
private fun usageSummary(usage: com.nash.skyos.data.AiUsageSnapshot): String =
    if (usage.usageUnit == "unlimited") {
        stringResource(R.string.ai_credits_unlimited)
    } else if (usage.usageUnit == "credits") {
        stringResource(
            if (usage.creditPeriod == "month") R.string.ai_credits_remaining_month_format else R.string.ai_credits_remaining_format,
            usage.remainingForKind,
            usage.limitForKind,
        )
    } else {
        stringResource(
            R.string.ai_usage_remaining_of_limit,
            usage.remainingForKind,
            usage.limitForKind,
            stringResource(R.string.ai_available),
        )
    }

@Composable
private fun AiRevenueUsageCard(
    usage: com.nash.skyos.data.AiUsageSnapshot?,
    planLabel: String,
) {
    SkydownCard(
        contentPadding = PaddingValues(horizontal = 12.dp, vertical = 10.dp),
        appearance = com.nash.skyos.ui.component.SkydownPanelAppearance.Quiet,
    ) {
        Text(
            text = stringResource(R.string.ai_membership_title_short),
            style = MaterialTheme.typography.labelSmall,
            color = MaterialTheme.colorScheme.tertiary,
        )
        Text(
            text = if (usage == null) "${stringResource(R.string.membership_current_plan)}: $planLabel · ${stringResource(R.string.ai_membership_tiers)}" else "${stringResource(R.string.membership_current_plan)}: $planLabel",
            style = MaterialTheme.typography.titleSmall,
            fontWeight = FontWeight.Bold,
            color = MaterialTheme.colorScheme.onSurface,
            modifier = Modifier.padding(top = 4.dp),
        )
        if (usage == null) {
            Text(
                text = stringResource(R.string.ai_membership_caption),
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.75f),
                modifier = Modifier.padding(top = 6.dp),
            )
            return@SkydownCard
        }

        val fraction = com.nash.skyos.ui.component.AiUsageQuota.remainingFraction(usage.remainingForKind, usage.limitForKind, usage.usageUnit)
        Row(Modifier.padding(top = 10.dp).semantics(mergeDescendants = true) {}, verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(14.dp)) {
            if (fraction != null) com.nash.skyos.ui.component.AiUsageRing(fraction, usage.warningLevel,
                size = 64.dp, strokeWidth = 6.dp, showsPercent = true)
            Column {
                if (fraction != null) Text("${usage.remainingForKind}", style = MaterialTheme.typography.titleLarge,
                    fontWeight = FontWeight.Bold, color = MaterialTheme.colorScheme.onSurface)
                Text(
                    text = usageSummary(usage),
                    style = MaterialTheme.typography.labelSmall,
                    color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.68f),
                    maxLines = 1,
                )
            }
        }
        if (usage.warningLevel != "ok") {
            Text(
                text = if (usage.warningLevel == "critical") {
                    stringResource(R.string.ai_warning_critical)
                } else {
                    stringResource(R.string.ai_warning_high)
                },
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.8f),
                modifier = Modifier
                    .padding(top = 6.dp)
                    .clip(RoundedCornerShape(SkydownUiTokens.cardCornerRadius))
                    .background(MaterialTheme.colorScheme.tertiary.copy(alpha = 0.08f))
                    .padding(horizontal = 10.dp, vertical = 7.dp),
            )
        }
        if (usage.userFacingReason.isNotBlank()) {
            Text(
                text = usage.userFacingReason,
                style = MaterialTheme.typography.labelSmall,
                color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.74f),
                modifier = Modifier.padding(top = 4.dp),
            )
        }
        if (usage.lowerCostOption.isNotBlank()) {
            Text(
                text = usage.lowerCostOption,
                style = MaterialTheme.typography.labelSmall,
                color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.66f),
                modifier = Modifier.padding(top = 2.dp),
            )
        }
        if (usage.retryAfterSeconds > 0) {
            Text(
                text = stringResource(R.string.ai_retry_in_seconds, usage.retryAfterSeconds),
                style = MaterialTheme.typography.labelSmall,
                color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.64f),
                modifier = Modifier
                    .padding(top = 3.dp)
                    .clip(RoundedCornerShape(SkydownUiTokens.cardCornerRadius))
                    .background(MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.55f))
                    .padding(horizontal = 10.dp, vertical = 7.dp),
            )
        }
        if (usage.suggestedUpgrade.isNotBlank()) {
            Text(
                text = stringResource(R.string.ai_next_step_value, usage.suggestedUpgrade.uppercase()),
                style = MaterialTheme.typography.labelMedium,
                color = MaterialTheme.colorScheme.tertiary,
                modifier = Modifier.padding(top = 4.dp),
            )
        }
        if (usage.resetHint.isNotBlank()) {
            Text(
                text = usage.resetHint,
                style = MaterialTheme.typography.labelSmall,
                color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.64f),
                modifier = Modifier.padding(top = 4.dp),
            )
        }
    }
}



@Composable
private fun AiDisabledCard() {
    val shape = RoundedCornerShape(SkydownUiTokens.elevatedPanelRadius)
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .clip(shape)
            .background(MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.62f))
            .border(
                width = 1.dp,
                color = MaterialTheme.colorScheme.primary.copy(alpha = 0.18f),
                shape = shape,
            )
            .padding(horizontal = 12.dp, vertical = 10.dp),
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
    ) {
        Row(
            horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Icon(
                imageVector = Icons.Default.Lock,
                contentDescription = null,
                tint = MaterialTheme.colorScheme.primary,
                modifier = Modifier.size(14.dp),
            )
            Text(
                text = stringResource(R.string.ai_disabled_title),
                style = MaterialTheme.typography.labelLarge,
                fontWeight = FontWeight.Bold,
                color = MaterialTheme.colorScheme.onSurface,
            )
            Spacer(modifier = Modifier.weight(1f))
            BrandStatusChip(
                text = stringResource(R.string.ai_overview_tag_idle),
                accent = MaterialTheme.colorScheme.primary,
                isActive = true,
            )
        }
        Text(
            text = stringResource(R.string.ai_disabled_subtitle),
            style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.72f),
        )
    }
}

@Composable
private fun QuickPromptCard(
    prompts: List<String>,
    onPromptSelected: (String) -> Unit,
    compactLayout: Boolean,
) {
    Column(verticalArrangement = Arrangement.spacedBy(if (compactLayout) SkydownUiTokens.stackSpacingMicro else SkydownUiTokens.stackSpacingPill)) {
        Row(
            horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            BrandStatusChip(
                text = stringResource(R.string.ai_chip_text),
                accent = MaterialTheme.colorScheme.primary,
                isActive = true,
            )
            Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingHairline)) {
                Text(
                    text = stringResource(R.string.ai_prompt_library_title),
                    style = MaterialTheme.typography.titleSmall,
                    fontWeight = FontWeight.Bold,
                )
                Text(
                    text = stringResource(R.string.ai_prompt_library_subtitle),
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.72f),
                )
            }
        }
        LazyRow(
            horizontalArrangement = Arrangement.spacedBy(if (compactLayout) SkydownUiTokens.stackSpacingDense else SkydownUiTokens.stackSpacingMicro),
            contentPadding = PaddingValues(end = 4.dp),
        ) {
            items(prompts) { prompt ->
                AiPromptActionCard(
                    eyebrow = stringResource(R.string.ai_prompt_eyebrow_curated),
                    text = prompt,
                    accent = MaterialTheme.colorScheme.primary,
                    compactLayout = compactLayout,
                    onClick = { onPromptSelected(prompt) },
                )
            }
        }
    }
}

@Composable
private fun VisualPromptCard(
    prompts: List<AiVisualPrompt>,
    onPromptSelected: (String) -> Unit,
    compactLayout: Boolean,
) {
    Column(
        modifier = Modifier.testTag("ai.visual.prompt.card"),
        verticalArrangement = Arrangement.spacedBy(if (compactLayout) SkydownUiTokens.stackSpacingMicro else SkydownUiTokens.stackSpacingPill),
    ) {
        Row(
            horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            BrandStatusChip(
                text = stringResource(R.string.ai_chip_visual),
                accent = MaterialTheme.colorScheme.tertiary,
                isActive = true,
            )
            Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingHairline)) {
                Text(
                    text = stringResource(R.string.ai_visual_deck_title),
                    style = MaterialTheme.typography.titleSmall,
                    fontWeight = FontWeight.Bold,
                )
                Text(
                    text = stringResource(R.string.ai_visual_deck_subtitle),
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.72f),
                )
            }
        }
        LazyRow(
            horizontalArrangement = Arrangement.spacedBy(if (compactLayout) SkydownUiTokens.stackSpacingDense else SkydownUiTokens.stackSpacingMicro),
            contentPadding = PaddingValues(end = 4.dp),
        ) {
            items(prompts, key = { it.label }) { prompt ->
                AiPromptActionCard(
                    eyebrow = stringResource(R.string.ai_prompt_eyebrow_shot),
                    text = prompt.label,
                    detail = stringResource(R.string.prompt_starter_draft),
                    accent = MaterialTheme.colorScheme.tertiary,
                    compactLayout = compactLayout,
                    modifier = Modifier.testTag("ai.visual.prompt.button"),
                    onClick = { onPromptSelected(prompt.prompt) },
                )
            }
        }
    }
}

@Composable
private fun AiPromptActionCard(
    eyebrow: String,
    text: String,
    accent: Color,
    compactLayout: Boolean,
    modifier: Modifier = Modifier,
    detail: String? = null,
    onClick: () -> Unit,
) {
    val shape = RoundedCornerShape(SkydownUiTokens.elevatedPanelRadius)

    Box(
        modifier = modifier
            .widthIn(min = if (detail == null) 208.dp else 176.dp, max = if (detail == null) 248.dp else 214.dp)
            .clip(shape)
            .background(
                Brush.linearGradient(
                    colors = listOf(
                        MaterialTheme.colorScheme.surface,
                        MaterialTheme.colorScheme.surface,
                    ),
                ),
            )
            .border(
                width = 1.dp,
                brush = Brush.linearGradient(
                    colors = listOf(
                        Color.White.copy(alpha = 0.16f),
                        accent.copy(alpha = 0.24f),
                        MaterialTheme.colorScheme.outline.copy(alpha = 0.12f),
                    ),
                ),
                shape = shape,
            ),
    ) {
        Column(
            modifier = Modifier.padding(
                horizontal = if (compactLayout) 12.dp else 14.dp,
                vertical = if (compactLayout) 11.dp else 12.dp,
            ),
            verticalArrangement = Arrangement.spacedBy(if (compactLayout) SkydownUiTokens.stackSpacingDense else SkydownUiTokens.stackSpacingMicro),
        ) {
            Text(
                text = eyebrow,
                style = MaterialTheme.typography.labelSmall,
                color = accent.copy(alpha = 0.88f),
                fontWeight = FontWeight.Bold,
                maxLines = 1,
            )
            Text(
                text = text,
                style = if (detail == null) MaterialTheme.typography.bodyMedium else MaterialTheme.typography.titleSmall,
                color = MaterialTheme.colorScheme.onSurface,
                fontWeight = if (detail == null) FontWeight.Medium else FontWeight.Bold,
                maxLines = if (detail == null) 3 else 1,
                overflow = TextOverflow.Ellipsis,
            )
            if (!detail.isNullOrBlank()) {
                Text(
                    text = detail,
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.70f),
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis,
                )
            }
            BrandActionButton(
                text = stringResource(R.string.prompt_starter_apply),
                onClick = onClick,
                accent = accent,
                filled = false,
                compact = true,
                modifier = Modifier.fillMaxWidth(),
            )
        }
    }
}

@Composable
private fun AiReplyCopyAction(message: AiMessage) {
    val context = LocalContext.current
    val view = LocalView.current
    val copiedText = stringResource(R.string.ai_feedback_copied)
    var copied by remember(message.id) { mutableStateOf(false) }
    var copyFeedbackGeneration by remember(message.id) { mutableIntStateOf(0) }
    LaunchedEffect(message.id, copyFeedbackGeneration) {
        if (copied) {
            delay(1_400)
            copied = false
        }
    }
    val label = if (copied) copiedText else stringResource(R.string.ai_action_copy)
    AiReplyIconAction(label, if (copied) Icons.Default.Check else Icons.Default.ContentCopy,
        Modifier.semantics { if (copied) liveRegion = LiveRegionMode.Polite }) {
        copyAiText(context, "Skydown Bot", message.text)
        copied = true
        copyFeedbackGeneration++
        view.performSkydownHaptic(SkydownHapticKind.Success)
    }
}

/** Icon-only reply action; the label lives in the long-press tooltip and accessibility (labels never wrap). */
@Composable
private fun AiReplyIconAction(label: String, icon: androidx.compose.ui.graphics.vector.ImageVector,
    modifier: Modifier = Modifier, onClick: () -> Unit) {
    com.nash.skyos.ui.component.SkydownIconLabelTooltip(label) {
        androidx.compose.material3.IconButton(onClick = onClick, modifier = modifier.size(40.dp)) {
            SkydownAnimatedIcon(icon, contentDescription = label, modifier = Modifier.size(17.dp),
                tint = MaterialTheme.colorScheme.onSurfaceVariant)
        }
    }
}

@OptIn(ExperimentalLayoutApi::class)
@Composable
fun AiMessageBubble(
    message: AiMessage,
    compactLayout: Boolean,
    onSaveImage: (ByteArray, String?) -> Unit,
    onFeedback: (String, ToastType) -> Unit,
    tier: com.nash.skyos.ui.model.AiGodaiTier = com.nash.skyos.ui.model.AiGodaiTier.Chi,
) {
    val context = LocalContext.current
    val generatedVisualContentDescription = stringResource(R.string.ai_generated_visual_cd)
    val feedbackShareOpenedText = stringResource(R.string.ai_feedback_share_opened)
    val isUser = message.role == AiMessageRole.User
    val replyActivity = com.nash.skyos.ui.model.AiReplyActivityPresentation.resolve(
        assistant = !isUser, streaming = message.isStreaming, hasText = message.text.isNotBlank(), progressRecord = false)
    val visualHeroRegistry = remember(message.id) { SkydownHeroRegistry() }
    var showGeneratedVisualViewer by remember(message.id, message.imageBytes) { mutableStateOf(false) }
    val generatedImageBytes = message.imageBytes?.takeIf { it.isNotEmpty() }
    val scheme = MaterialTheme.colorScheme
    val dark = scheme.background.luminance() < 0.5f
    val ownSurface = scheme.primary.compositeOver(scheme.skydownSecondaryBackground().copy(alpha = 1f))
        .convert(androidx.compose.ui.graphics.colorspace.ColorSpaces.Srgb)
    val ownInk = if (com.nash.skyos.ui.component.SkydownActionTokens.labelUsesWhite(ownSurface.red, ownSurface.green, ownSurface.blue))
        Color.White else Color.Black
    val userShape = RoundedCornerShape(topStart = 22.dp, topEnd = 22.dp, bottomEnd = 7.dp, bottomStart = 22.dp)
    val visualShape = RoundedCornerShape(20.dp)
    val largeType = androidx.compose.ui.platform.LocalDensity.current.fontScale >= 1.5f

    Row(
        modifier = Modifier.fillMaxWidth().padding(top = if (isUser) 10.dp else 14.dp,
            start = if (isUser) (if (largeType) 12.dp else 56.dp) else 0.dp),
        horizontalArrangement = if (isUser) Arrangement.End else Arrangement.Start,
    ) {
        Column(
            modifier = Modifier
                .widthIn(max = if (isUser) 320.dp else 680.dp)
                .then(if (isUser) Modifier else Modifier.fillMaxWidth())
                .testTag("ai.message.bubble"),
            horizontalAlignment = if (isUser) Alignment.End else Alignment.Start,
            verticalArrangement = Arrangement.spacedBy(8.dp),
        ) {
            if (!isUser) Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                Box(Modifier.size(22.dp).clip(CircleShape)
                    .background(Brush.linearGradient(listOf(scheme.primary, scheme.tertiary))),
                    contentAlignment = Alignment.Center) {
                    Icon(Icons.Default.AutoAwesome, null, Modifier.size(12.dp), tint = if (dark) Color.Black else Color.White)
                }
                Row(Modifier.semantics(mergeDescendants = true) {
                    contentDescription = "${com.nash.skyos.ui.model.AiGodaiTier.systemName} ${tier.label}"
                }, verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(5.dp)) {
                    Text(tier.label, style = MaterialTheme.typography.labelMedium,
                        fontWeight = FontWeight.SemiBold, color = scheme.onSurfaceVariant, maxLines = 1)
                    Text(tier.kanji, style = MaterialTheme.typography.labelSmall,
                        color = scheme.onSurfaceVariant.copy(alpha = 0.6f), maxLines = 1)
                }
            }

            if (replyActivity.isPlaceholder) {
                com.nash.skyos.ui.component.AiReplyActivityIndicator(replyActivity,
                    stringResource(R.string.ai_streaming_reply), MaterialTheme.colorScheme.primary)
            } else {
                if (isUser) {
                    if (message.text.isNotEmpty()) SelectionContainer {
                        Text(
                            text = message.text,
                            style = MaterialTheme.typography.bodyLarge,
                            color = ownInk,
                            modifier = Modifier
                                .shadow(8.dp, userShape, clip = false, ambientColor = scheme.primary,
                                    spotColor = scheme.primary.copy(alpha = 0.5f))
                                .clip(userShape)
                                .background(ownSurface)
                                .background(Brush.verticalGradient(0f to Color.White.copy(alpha = if (dark) 0.14f else 0.22f), 0.5f to Color.Transparent))
                                .padding(horizontal = 15.dp, vertical = 10.dp),
                        )
                    }
                } else {
                    com.nash.skyos.ui.component.AiMarkdownText(message.text)
                }

                if (replyActivity == com.nash.skyos.ui.model.AiReplyActivityPresentation.Partial)
                    com.nash.skyos.ui.component.AiReplyActivityIndicator(replyActivity, "", MaterialTheme.colorScheme.primary)
                if (generatedImageBytes != null) {
                    // Wie iOS (scaledToFit, max. 340 pt): ganzes Bild im Originalformat, nichts abgeschnitten.
                    val aspect = remember(generatedImageBytes) { aiImageAspectRatio(generatedImageBytes) }
                    Box(
                        modifier = Modifier
                            .widthIn(max = 340.dp * aspect)
                            .fillMaxWidth()
                            .aspectRatio(aspect)
                            .shadow(12.dp, visualShape, clip = false)
                            .clip(visualShape)
                            .skydownHeroSource(SkydownHeroSourceId.aiVisual, visualHeroRegistry)
                            .testTag("ai.message.visual")
                            .clickable { showGeneratedVisualViewer = true }
                            .semantics(mergeDescendants = true) {
                                contentDescription = generatedVisualContentDescription
                            },
                    ) {
                        AsyncImage(
                            model = generatedImageBytes,
                            contentDescription = null,
                            contentScale = ContentScale.Fit,
                            modifier = Modifier.fillMaxSize(),
                        )
                    }
                }

                if (showGeneratedVisualViewer && generatedImageBytes != null) {
                    AiGeneratedVisualViewerDialog(
                        imageBytes = generatedImageBytes,
                        heroRegistry = visualHeroRegistry,
                        onDismiss = { showGeneratedVisualViewer = false },
                        onSaveImage = {
                            onSaveImage(generatedImageBytes, message.imageMimeType)
                        },
                    )
                }

                if (!isUser && !message.isStreaming) {
                    Row(Modifier.offset(x = (-8).dp), horizontalArrangement = Arrangement.spacedBy(0.dp)) {
                        AiReplyCopyAction(message)
                        AiReplyIconAction(stringResource(R.string.ai_action_share), Icons.Default.Share) {
                            val title = com.nash.skyos.ui.model.AiGodaiTier.systemName
                            if (generatedImageBytes != null) {
                                shareAiImage(context, title, message.text, generatedImageBytes, message.imageMimeType)
                            } else {
                                shareAiText(context, title, message.text)
                            }
                            onFeedback(feedbackShareOpenedText, ToastType.Info)
                        }
                        if (generatedImageBytes != null) {
                            AiReplyIconAction(stringResource(R.string.ai_action_fullscreen), Icons.Default.OpenInFull,
                                Modifier.testTag("ai.message.fullscreen")) { showGeneratedVisualViewer = true }
                            AiReplyIconAction(stringResource(R.string.ai_action_save), Icons.Default.Download,
                                Modifier.testTag("ai.message.save")) { onSaveImage(generatedImageBytes, message.imageMimeType) }
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun AiGeneratedVisualViewerDialog(
    imageBytes: ByteArray,
    heroRegistry: SkydownHeroRegistry,
    onDismiss: () -> Unit,
    onSaveImage: () -> Unit,
) {
    val hero = rememberSkydownHeroStageState(SkydownHeroSourceId.aiVisual, heroRegistry, onDismiss)
    Dialog(
        onDismissRequest = hero::close,
        properties = DialogProperties(usePlatformDefaultWidth = false),
    ) {
        SkydownHeroStage(hero) {
            Box(
                modifier = Modifier
                    .fillMaxSize()
                    .testTag("ai.generated_visual.fullscreen")
                    .background(MaterialTheme.colorScheme.scrim.copy(alpha = 0.94f)),
            ) {
                AsyncImage(
                    model = imageBytes,
                    contentDescription = stringResource(R.string.ai_generated_visual_fullscreen_cd),
                    contentScale = ContentScale.Fit,
                    modifier = Modifier
                        .fillMaxSize()
                        .padding(horizontal = 16.dp, vertical = 62.dp),
                )

                Row(
                    modifier = Modifier
                        .align(Alignment.TopCenter)
                        .fillMaxWidth()
                        .statusBarsPadding()
                        .padding(horizontal = 18.dp, vertical = 18.dp),
                    horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingComfortable),
                    verticalAlignment = Alignment.Top,
                ) {
                    Text(
                        text = stringResource(R.string.ai_generated_visual_fullscreen_title),
                        style = MaterialTheme.typography.titleMedium,
                        fontWeight = FontWeight.Bold,
                        color = MaterialTheme.colorScheme.onPrimary,
                        modifier = Modifier.weight(1f),
                    )

                    BrandActionButton(
                        text = stringResource(R.string.ai_generated_visual_close),
                        onClick = hero::close,
                        accent = MaterialTheme.colorScheme.onPrimary,
                        icon = Icons.Default.Close,
                        filled = false,
                        compact = true,
                    )
                }

                BrandActionButton(
                    text = stringResource(R.string.ai_action_save),
                    onClick = onSaveImage,
                    accent = MaterialTheme.colorScheme.onPrimary,
                    filled = false,
                    compact = true,
                    modifier = Modifier
                        .align(Alignment.BottomCenter)
                        .navigationBarsPadding()
                        .padding(horizontal = 18.dp, vertical = 18.dp),
                )
            }
        }
    }
}

/** Seitenverhältnis eines generierten Bildes (nur Kopfdaten dekodiert), begrenzt auf 1:4 bis 4:1. */
internal fun aiImageAspectRatio(bytes: ByteArray): Float {
    val options = android.graphics.BitmapFactory.Options().apply { inJustDecodeBounds = true }
    android.graphics.BitmapFactory.decodeByteArray(bytes, 0, bytes.size, options)
    if (options.outWidth <= 0 || options.outHeight <= 0) return 1f
    return (options.outWidth.toFloat() / options.outHeight).coerceIn(0.25f, 4f)
}
