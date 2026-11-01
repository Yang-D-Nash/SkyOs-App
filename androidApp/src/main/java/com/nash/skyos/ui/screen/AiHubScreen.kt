package com.nash.skyos.ui.screen
import androidx.compose.foundation.layout.heightIn
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.contentDescription

import com.nash.skyos.ui.help.guidedToolsTarget

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.AutoAwesome
import androidx.compose.material.icons.filled.Bolt
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.AccountTree
import androidx.compose.material.icons.filled.ExpandMore
import androidx.compose.material.icons.filled.ExpandLess
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.nash.skyos.R
import com.nash.skyos.data.AiAccessMode
import com.nash.skyos.data.AppFeatureFlagsStore
import com.nash.skyos.ui.component.AppTopBarSessionActions
import com.nash.skyos.ui.component.BrandActionButton
import com.nash.skyos.ui.component.LocalSessionUser
import com.nash.skyos.ui.component.SkydownCard
import com.nash.skyos.ui.component.SkydownPremiumIconAction
import com.nash.skyos.ui.component.SkydownTopBarTitle
import com.nash.skyos.ui.component.SkydownUiTokens
import com.nash.skyos.ui.component.rememberSkydownScreenSectionSpacing
import com.nash.skyos.ui.component.rememberUsesCompactVisualDensity
import com.nash.skyos.ui.component.skydownContentPadding
import com.nash.skyos.ui.component.skydownAtmosphereBackground
import com.nash.skyos.ui.component.SkydownAtmosphereWorld
import com.nash.skyos.ui.component.skydownTopBarColors
import com.nash.skyos.ui.theme.SkydownPanelTitleTextStyle
import com.nash.skyos.ui.theme.skydownAccentMystic
import com.nash.skyos.ui.theme.skydownAccentHighlight

private enum class AiHubMode {
    Bot,
    Agent,
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun AiHubScreen(
    immersiveMode: Boolean = false,
    showsWorkflowWorkspace: Boolean,
    pendingAgentPrefillPrompt: String? = null,
    onConsumePendingAgentPrefillPrompt: () -> Unit = {},
    onToggleWorkflow: () -> Unit,
    onHideWorkflow: () -> Unit,
    onExitImmersive: (() -> Unit)? = null,
    onOpenLogin: () -> Unit = {},
    onGuestSignIn: (() -> Unit)? = null,
    onOpenCart: () -> Unit = {},
    onOpenProfile: () -> Unit = {},
    onOpenSettings: () -> Unit,
    onOpenAutomationSettings: () -> Unit = onOpenSettings,
    onOpenHomeProductivityFromAgent: (String) -> Unit = {},
) {
    var mode by rememberSaveable { mutableStateOf(AiHubMode.Bot) }
    LaunchedEffect(com.nash.skyos.ui.help.GuidedToolsTour.step) {
        when (com.nash.skyos.ui.help.GuidedToolsTour.step) {
            3 -> { mode = AiHubMode.Bot; onHideWorkflow() }
            4 -> { mode = AiHubMode.Agent; onHideWorkflow() }
            5 -> if (!showsWorkflowWorkspace) onToggleWorkflow()
            else -> Unit
        }
    }
    androidx.compose.runtime.DisposableEffect(LocalSessionUser.current?.id) {
        onDispose { com.nash.skyos.ui.help.GuidedToolsTour.step = -1 }
    }
    val compactVisualDensity = rememberUsesCompactVisualDensity()
    val workspaceMaxWidth = if (compactVisualDensity) Dp.Unspecified else 1040.dp
    val currentUser = LocalSessionUser.current
    var showsAccessDetails by rememberSaveable(currentUser?.id) { mutableStateOf(false) }
    val aiAccessMode by AppFeatureFlagsStore.aiAccessMode.collectAsStateWithLifecycle()
    val hasAiAccess = AppFeatureFlagsStore.allowsAiAccess(
        user = currentUser,
        accessMode = aiAccessMode,
    )
    val sectionSpacing = rememberSkydownScreenSectionSpacing()
    val botModeTitle = stringResource(R.string.ai_hub_mode_core_ai)
    val agentModeTitle = stringResource(R.string.ai_hub_mode_agent)
    val botModeSubtitle = stringResource(R.string.ai_hub_mode_core_ai_subtitle)
    val agentModeSubtitle = stringResource(R.string.ai_hub_mode_agent_subtitle)

    LaunchedEffect(pendingAgentPrefillPrompt, currentUser?.id, hasAiAccess) {
        val trimmed = pendingAgentPrefillPrompt?.trim().orEmpty()
        if (trimmed.isNotEmpty() && currentUser != null && hasAiAccess) {
            onHideWorkflow()
            mode = AiHubMode.Agent
        }
    }

    Scaffold(
        containerColor = MaterialTheme.colorScheme.background,
        contentWindowInsets = WindowInsets(0, 0, 0, 0),
        topBar = {
            TopAppBar(
                title = {
                    SkydownTopBarTitle(
                        title = stringResource(R.string.tabs_tools),
                        subtitle = stringResource(R.string.ai_hub_topbar_subtitle),
                        accent = MaterialTheme.colorScheme.tertiary,
                    )
                },
                navigationIcon = if (immersiveMode && onExitImmersive != null) {
                    {
                        SkydownPremiumIconAction(
                            icon = Icons.AutoMirrored.Filled.ArrowBack,
                            contentDescription = stringResource(R.string.common_back),
                            onClick = onExitImmersive,
                            modifier = Modifier.padding(start = 4.dp),
                            accent = MaterialTheme.colorScheme.tertiary,
                            size = 40.dp,
                            iconSize = 19.dp,
                        )
                    }
                } else {
                    {}
                },
                actions = {
                    AppTopBarSessionActions(
                        onOpenCart = onOpenCart,
                        onOpenProfile = onOpenProfile,
                        onOpenSettings = onOpenSettings,
                        onGuestSignIn = onGuestSignIn,
                        dense = compactVisualDensity,
                    )
                },
                colors = skydownTopBarColors(),
            )
        },
    ) { innerPadding ->
        Box(
            modifier = Modifier
                .fillMaxSize()
                .skydownAtmosphereBackground(world = SkydownAtmosphereWorld.Intelligence),
        ) {
            Column(
                modifier = Modifier
                    .fillMaxSize()
                    .padding(skydownContentPadding(innerPadding))
                    .testTag("ai.hub.root"),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.spacedBy(sectionSpacing),
            ) {
                    com.nash.skyos.ui.help.GuidedToolsCoach()
                    if (currentUser == null) {
                    val aiLoginTitle = if (aiAccessMode == AiAccessMode.AdminOnly) {
                        stringResource(R.string.auth_ai_login_title_staff)
                    } else {
                        stringResource(R.string.auth_ai_login_title)
                    }
                    val aiLoginMessage = if (aiAccessMode == AiAccessMode.SignedIn) {
                        stringResource(R.string.auth_ai_login_hint_signed_in)
                    } else {
                        AppFeatureFlagsStore.accessDeniedMessage(
                            user = currentUser,
                            accessMode = aiAccessMode,
                        )
                    }
                    AiHubLoginCard(
                        title = aiLoginTitle,
                        message = aiLoginMessage,
                        ctaLabel = stringResource(R.string.auth_continue_with_account),
                        onOpenLogin = onOpenLogin,
                        modifier = Modifier
                            .widthIn(max = workspaceMaxWidth)
                            .fillMaxWidth(),
                    )
                } else if (!hasAiAccess) {
                    AiHubRestrictedCard(
                        message = AppFeatureFlagsStore.accessDeniedMessage(
                            user = currentUser,
                            accessMode = aiAccessMode,
                        ),
                        onOpenSettings = onOpenSettings,
                        modifier = Modifier
                            .widthIn(max = workspaceMaxWidth)
                            .fillMaxWidth(),
                    )
                } else {
                    AiHubCompactHeader(
                        mode = mode,
                        showsWorkflowWorkspace = showsWorkflowWorkspace,
                                workflowTitle = if (showsWorkflowWorkspace) {
                                    stringResource(R.string.ai_hub_workflow_return_intelligence)
                                } else {
                                    stringResource(R.string.ai_hub_workflow_automation_studio)
                                },
                                modeTitle = { selectedMode ->
                                    if (selectedMode == AiHubMode.Bot) botModeTitle else agentModeTitle
                                },
                                modeSubtitle = { selectedMode ->
                                    if (selectedMode == AiHubMode.Bot) botModeSubtitle else agentModeSubtitle
                                },
                        onSelectMode = { selectedMode ->
                            onHideWorkflow()
                            mode = selectedMode
                        },
                        onToggleWorkflow = onToggleWorkflow,
                        modifier = Modifier
                            .widthIn(max = workspaceMaxWidth)
                            .fillMaxWidth()
                            .padding(top = 8.dp),
                    )

                    androidx.compose.material3.TextButton(onClick = { showsAccessDetails = !showsAccessDetails },
                        modifier = Modifier.widthIn(max = workspaceMaxWidth).fillMaxWidth()) {
                        Text(stringResource(R.string.ai_hub_access_details), Modifier.weight(1f), style = MaterialTheme.typography.labelSmall)
                        Icon(if (showsAccessDetails) Icons.Default.ExpandLess else Icons.Default.ExpandMore, null)
                    }
                    if (showsAccessDetails) Text(
                        text = stringResource(R.string.ai_legal_disclosure_short),
                        style = MaterialTheme.typography.labelSmall,
                        fontWeight = FontWeight.Medium,
                        color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.65f),
                        modifier = Modifier
                            .widthIn(max = workspaceMaxWidth)
                            .fillMaxWidth()
                            .padding(top = 4.dp),
                    )

                    Box(
                        modifier = Modifier
                            .fillMaxWidth()
                            .weight(1f),
                        contentAlignment = Alignment.TopCenter,
                    ) {
                        Box(
                            modifier = Modifier
                                .widthIn(max = workspaceMaxWidth)
                                .fillMaxWidth()
                                .fillMaxHeight(),
                        ) {
                            if (com.nash.skyos.ui.help.GuidedToolsTour.step >= 0) {
                                androidx.compose.runtime.key(com.nash.skyos.ui.help.GuidedToolsTour.request) {
                                    com.nash.skyos.ui.help.GuidedToolsPractice()
                                }
                            } else if (showsWorkflowWorkspace) {
                                WorkflowWorkspaceCard(
                                    onOpenSettings = onOpenAutomationSettings,
                                    onClose = onHideWorkflow,
                                    modifier = Modifier,
                                )
                            } else {
                                when (mode) {
                                    AiHubMode.Bot -> AiScreen(
                                        showTopBar = false,
                                    )
                                    AiHubMode.Agent -> AgentScreen(
                                        showTopBar = false,
                                        prefilledPrompt = pendingAgentPrefillPrompt,
                                        onConsumePrefilledPrompt = onConsumePendingAgentPrefillPrompt,
                                        onOpenHomeProductivity = onOpenHomeProductivityFromAgent,
                                    )
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun AiHubLoginCard(
    title: String,
    message: String,
    ctaLabel: String,
    onOpenLogin: () -> Unit,
    modifier: Modifier = Modifier,
) {
    val accent = MaterialTheme.colorScheme.primary
    SkydownCard(
        modifier = modifier,
        contentPadding = PaddingValues(SkydownUiTokens.cardPadding),
        appearance = com.nash.skyos.ui.component.SkydownPanelAppearance.Quiet,
    ) {
        Text(
            text = title,
            style = SkydownPanelTitleTextStyle,
        )
        Text(
            text = message,
            modifier = Modifier.padding(top = 8.dp),
            color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.72f),
        )
        BrandActionButton(
            text = ctaLabel,
            onClick = onOpenLogin,
            accent = accent,
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = 12.dp),
        )
    }
}

@Composable
private fun AiHubRestrictedCard(
    message: String,
    onOpenSettings: () -> Unit,
    modifier: Modifier = Modifier,
) {
    val accent = MaterialTheme.colorScheme.tertiary
    SkydownCard(
        modifier = modifier,
        contentPadding = PaddingValues(SkydownUiTokens.cardPadding),
        appearance = com.nash.skyos.ui.component.SkydownPanelAppearance.Quiet,
    ) {
        Text(
            text = stringResource(R.string.ai_hub_restricted_title),
            style = SkydownPanelTitleTextStyle,
        )
        Text(
            text = message,
            modifier = Modifier.padding(top = 8.dp),
            color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.72f),
        )
        BrandActionButton(
            text = stringResource(R.string.app_topbar_settings_label),
            onClick = onOpenSettings,
            accent = accent,
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = 12.dp),
        )
    }
}

@Composable
private fun AiHubCompactHeader(
    mode: AiHubMode,
    showsWorkflowWorkspace: Boolean,
    workflowTitle: String,
    modeTitle: (AiHubMode) -> String,
    modeSubtitle: (AiHubMode) -> String,
    onSelectMode: (AiHubMode) -> Unit,
    onToggleWorkflow: () -> Unit,
    modifier: Modifier = Modifier,
) {
    Column(
        modifier = modifier
            .fillMaxWidth()
            .padding(com.nash.skyos.ui.component.AIWorkspaceModeTokens.headerInset.dp),
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingChrome),
    ) {
        @Composable
        fun choices(buttonModifier: Modifier) {
            AiHubModeButton(
                mode = AiHubMode.Bot,
                title = modeTitle(AiHubMode.Bot),
                subtitle = modeSubtitle(AiHubMode.Bot),
                isSelected = mode == AiHubMode.Bot && !showsWorkflowWorkspace,
                onClick = { onSelectMode(AiHubMode.Bot); com.nash.skyos.ui.help.GuidedToolsTour.tapped(0) },
                modifier = buttonModifier
                    .testTag("ai.hub.mode.bot").guidedToolsTarget(0),
            )
            AiHubModeButton(
                mode = AiHubMode.Agent,
                title = modeTitle(AiHubMode.Agent),
                subtitle = modeSubtitle(AiHubMode.Agent),
                isSelected = mode == AiHubMode.Agent && !showsWorkflowWorkspace,
                onClick = { onSelectMode(AiHubMode.Agent); com.nash.skyos.ui.help.GuidedToolsTour.tapped(1) },
                modifier = buttonModifier
                    .testTag("ai.hub.mode.agent").guidedToolsTarget(1),
            )
        }
        if (LocalDensity.current.fontScale >= 1.5f) {
            Column(verticalArrangement = Arrangement.spacedBy(com.nash.skyos.ui.component.AIWorkspaceModeTokens.gap.dp)) { choices(Modifier.fillMaxWidth()) }
        } else Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(com.nash.skyos.ui.component.AIWorkspaceModeTokens.gap.dp),
            verticalAlignment = Alignment.CenterVertically) {
            choices(Modifier.weight(1f))
            AiHubWorkflowButton(showsWorkflowWorkspace, workflowTitle, {
                if (com.nash.skyos.ui.help.GuidedToolsTour.step < 0 || !showsWorkflowWorkspace) onToggleWorkflow()
                com.nash.skyos.ui.help.GuidedToolsTour.tapped(2)
            }, Modifier.testTag("ai.hub.workflow").guidedToolsTarget(2))
        }
        if (LocalDensity.current.fontScale >= 1.5f) {
            AiHubWorkflowButton(
                showsWorkflowWorkspace = showsWorkflowWorkspace,
                title = workflowTitle,
                onClick = {
                    if (com.nash.skyos.ui.help.GuidedToolsTour.step < 0 || !showsWorkflowWorkspace) onToggleWorkflow()
                    com.nash.skyos.ui.help.GuidedToolsTour.tapped(2)
                },
                modifier = Modifier.testTag("ai.hub.workflow").guidedToolsTarget(2),
            )
        }
    }
}

@Composable
private fun WorkflowWorkspaceCard(
    onOpenSettings: () -> Unit,
    onClose: () -> Unit,
    modifier: Modifier = Modifier,
) {
    val accent = MaterialTheme.colorScheme.skydownAccentHighlight()
    SkydownCard(
        modifier = modifier,
        contentPadding = PaddingValues(SkydownUiTokens.cardPadding),
        appearance = com.nash.skyos.ui.component.SkydownPanelAppearance.Quiet,
    ) {
        Text(
            text = stringResource(R.string.ai_hub_workflow_title),
            style = SkydownPanelTitleTextStyle,
        )
        Text(
            text = stringResource(R.string.ai_hub_workflow_subtitle),
            modifier = Modifier.padding(top = 8.dp),
            color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.72f),
        )

        Column(
            modifier = Modifier.padding(top = 14.dp),
            verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill),
        ) {
            WorkflowSignalRow(
                index = "01",
                title = stringResource(R.string.ai_hub_workflow_step_briefing_title),
                body = stringResource(R.string.ai_hub_workflow_step_briefing_body),
            )
            WorkflowSignalRow(
                index = "02",
                title = stringResource(R.string.ai_hub_workflow_step_action_title),
                body = stringResource(R.string.ai_hub_workflow_step_action_body),
            )
            WorkflowSignalRow(
                index = "03",
                title = stringResource(R.string.ai_hub_workflow_step_continue_title),
                body = stringResource(R.string.ai_hub_workflow_step_continue_body),
            )
        }

        Row(
            modifier = Modifier.padding(top = 14.dp),
            horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill),
        ) {
            AiHubBadge(text = stringResource(R.string.ai_hub_badge_n8n), accent = MaterialTheme.colorScheme.skydownAccentHighlight())
            AiHubBadge(text = stringResource(R.string.ai_hub_badge_agent), accent = MaterialTheme.colorScheme.primary)
            AiHubBadge(text = stringResource(R.string.ai_hub_badge_context), accent = MaterialTheme.colorScheme.skydownAccentMystic())
        }

        BrandActionButton(
            text = stringResource(R.string.ai_hub_workflow_setup),
            onClick = onOpenSettings,
            accent = accent,
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = 12.dp),
        )
        BrandActionButton(
            text = stringResource(R.string.ai_hub_back_to_ai),
            onClick = onClose,
            accent = MaterialTheme.colorScheme.primary,
            filled = false,
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = 10.dp),
        )
    }
}

@Composable
private fun WorkflowSignalRow(
    index: String,
    title: String,
    body: String,
) {
    Row(
        horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Box(
            modifier = Modifier
                .size(38.dp)
                .clip(CircleShape)
                .background(MaterialTheme.colorScheme.skydownAccentHighlight().copy(alpha = 0.14f)),
            contentAlignment = Alignment.Center,
        ) {
            Text(
                text = index,
                style = MaterialTheme.typography.labelLarge,
                fontWeight = FontWeight.Bold,
                color = MaterialTheme.colorScheme.skydownAccentHighlight(),
            )
        }
        Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingHairline)) {
            Text(
                text = title,
                style = MaterialTheme.typography.titleSmall,
                fontWeight = FontWeight.Bold,
            )
            Text(
                text = body,
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.70f),
            )
        }
    }
}

@Composable
private fun AiHubModeButton(
    mode: AiHubMode,
    title: String,
    subtitle: String,
    isSelected: Boolean,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
) {
    val accent = if (mode == AiHubMode.Agent) MaterialTheme.colorScheme.skydownAccentMystic() else MaterialTheme.colorScheme.primary
    val icon = if (mode == AiHubMode.Agent) Icons.Default.Bolt else Icons.Default.AutoAwesome
    com.nash.skyos.ui.component.AiWorkspaceModeButton(title, subtitle, icon, isSelected, accent, modifier, compact = true, onSelect = onClick)
}

@Composable
private fun AiHubWorkflowButton(
    showsWorkflowWorkspace: Boolean,
    title: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
) {
    val accent = MaterialTheme.colorScheme.skydownAccentHighlight()
    androidx.compose.material3.TextButton(onClick = onClick,
        modifier = modifier.semantics { contentDescription = title }.heightIn(min = 44.dp)) {
        Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(4.dp)) {
            Icon(if (showsWorkflowWorkspace) Icons.Default.Close else Icons.Default.AccountTree, null, tint = accent)
            Text(stringResource(R.string.ai_workspace_workflows), style = MaterialTheme.typography.labelSmall, color = accent)
        }
    }
}

@Composable
private fun AiHubBadge(
    text: String,
    accent: Color,
) {
    Box(
        modifier = Modifier
            .clip(RoundedCornerShape(SkydownUiTokens.fullCapsuleRadius))
            .background(accent.copy(alpha = 0.12f))
            .padding(horizontal = 12.dp, vertical = 8.dp),
    ) {
        Text(
            text = text,
            style = MaterialTheme.typography.labelLarge,
            color = accent,
        )
    }
}
