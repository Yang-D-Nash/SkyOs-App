package com.nash.skyos.ui.component

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Delete
import androidx.compose.material.icons.filled.KeyboardArrowDown
import androidx.compose.material.icons.filled.Refresh
import androidx.compose.material.icons.filled.MoreHoriz
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import androidx.compose.runtime.remember
import androidx.compose.runtime.mutableStateOf
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.data.AiConversationHistorySessionSnapshot

@Composable
fun AiConversationSessionStrip(
    title: String,
    subtitle: String,
    accent: Color,
    enabled: Boolean,
    onOpenSessions: () -> Unit,
    modifier: Modifier = Modifier,
    canDelete: Boolean = false,
    showsManagementActions: Boolean = false,
    onRefreshChat: () -> Unit = {},
    onDeleteChat: () -> Unit = {},
    compact: Boolean = false,
    contextKey: String? = null,
) {
    var showsActions by remember { mutableStateOf(false) }
    LaunchedEffect(title, enabled, contextKey) { showsActions = false }
    Row(
        modifier = modifier.fillMaxWidth(),
        horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Surface(
            onClick = onOpenSessions,
            enabled = enabled,
            modifier = Modifier.weight(1f).heightIn(min = 44.dp),
            shape = RoundedCornerShape(SkydownUiTokens.sheetHeroRadius),
            color = MaterialTheme.colorScheme.surface,
            border = BorderStroke(
                width = 1.dp,
                color = accent.copy(alpha = if (enabled) 0.38f else 0.18f),
            ),
        ) {
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 14.dp, vertical = 10.dp),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Column(
                    modifier = Modifier.weight(1f),
                    verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingHairline),
                ) {
                    Text(
                        text = title,
                        style = MaterialTheme.typography.labelLarge,
                        fontWeight = FontWeight.Bold,
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis,
                    )
                    if (!compact) Text(
                        text = subtitle,
                        style = MaterialTheme.typography.labelSmall,
                        color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.68f),
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis,
                    )
                }
                Spacer(modifier = Modifier.width(8.dp))
                Icon(
                    imageVector = Icons.Default.KeyboardArrowDown,
                    contentDescription = stringResource(R.string.ai_sessions_open),
                    tint = accent,
                )
            }
        }
        if (showsManagementActions && compact) {
            Box {
                SkydownPremiumIconAction(icon = Icons.Default.MoreHoriz,
                    contentDescription = stringResource(R.string.ai_workspace_actions),
                    onClick = { showsActions = true }, accent = accent, enabled = enabled, size = 44.dp)
                DropdownMenu(expanded = showsActions && enabled, onDismissRequest = { showsActions = false }) {
                    DropdownMenuItem(text = { Text(stringResource(R.string.ai_session_refresh)) },
                        onClick = { showsActions = false; onRefreshChat() })
                    DropdownMenuItem(text = { Text(stringResource(R.string.ai_session_delete)) }, enabled = canDelete,
                        onClick = { showsActions = false; onDeleteChat() })
                }
            }
        }
        if (showsManagementActions && !compact) {
            SkydownPremiumIconAction(
                icon = Icons.Default.Refresh,
                contentDescription = stringResource(R.string.ai_session_refresh),
                onClick = onRefreshChat,
                accent = accent,
                enabled = enabled,
                size = 46.dp,
                iconSize = SkydownUiTokens.iconActionContentSize,
            )
        }
        if (showsManagementActions && !compact) {
            SkydownPremiumIconAction(
                icon = Icons.Default.Delete,
                contentDescription = stringResource(R.string.ai_session_delete),
                onClick = onDeleteChat,
                accent = MaterialTheme.colorScheme.error,
                enabled = enabled && canDelete,
                size = 46.dp,
                iconSize = SkydownUiTokens.iconActionContentSize,
            )
        }
    }
}

@Composable
fun AiConversationSessionsSheet(
    title: String,
    contextKey: String,
    sessions: List<AiConversationHistorySessionSnapshot>,
    activeSessionId: String?,
    renameDraft: String,
    accent: Color,
    enabled: Boolean,
    onRenameDraftChanged: (String) -> Unit,
    onDismiss: () -> Unit,
    onSelectSession: (String) -> Unit,
    onRenameActiveSession: () -> Boolean,
    onDeleteActiveSession: () -> Unit,
    onDeleteSession: ((String) -> Boolean)? = null,
    onDeleteAllSessions: (() -> Boolean)? = null,
) {
    AiConversationSessionsContent(title, contextKey, sessions, activeSessionId, renameDraft, accent, enabled,
        onRenameDraftChanged, onDismiss, onSelectSession, onRenameActiveSession, onDeleteActiveSession,
        onDeleteSession, onDeleteAllSessions)
}
