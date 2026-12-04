package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Delete
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.data.AiConversationHistorySessionSnapshot

/** Scroll and controls only. The owner retains all selection, rename and deletion behavior. */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
internal fun AiConversationSessionsContent(title: String, contextKey: String,
    sessions: List<AiConversationHistorySessionSnapshot>, activeSessionId: String?, renameDraft: String,
    accent: Color, enabled: Boolean, onRenameDraftChanged: (String) -> Unit, onDismiss: () -> Unit,
    onSelectSession: (String) -> Unit, onRenameActiveSession: () -> Boolean, onDeleteActiveSession: () -> Unit,
    onDeleteSession: ((String) -> Boolean)? = null, onDeleteAllSessions: (() -> Boolean)? = null) {
    key(contextKey) {
        // Einzeln per Gedrückthalten, alle unten – jeweils mit Rückfrage (Owner 04.12., wie iOS).
        var pendingDeletion by remember { mutableStateOf<String?>(null) }
        var pendingDeleteAll by remember { mutableStateOf(false) }
        ModalBottomSheet(onDismissRequest = onDismiss, shape = skydownPremiumSheetShape(),
            containerColor = skydownPremiumSheetContainerColor(), contentColor = skydownPremiumSheetContentColor(),
            scrimColor = skydownPremiumSheetScrimColor(), tonalElevation = 0.dp,
            dragHandle = { SkydownPremiumSheetDragHandle() }) {
            Column(Modifier.fillMaxWidth().imePadding()) {
                Row(Modifier.fillMaxWidth().padding(horizontal = 18.dp), verticalAlignment = Alignment.CenterVertically) {
                    Text(title, style = MaterialTheme.typography.titleLarge,
                        modifier = Modifier.weight(1f).semantics { heading() })
                    TextButton(onClick = onDismiss) { Text(stringResource(R.string.ai_sessions_done)) }
                }
                Column(Modifier.fillMaxWidth().verticalScroll(rememberScrollState()).padding(18.dp),
                    verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingRelaxed)) {
                    sessions.firstOrNull { it.sessionId == activeSessionId }?.let { active ->
                        key(active.sessionId) {
                            AiConversationActiveSessionEditor(active.title, renameDraft, accent, enabled,
                                onRenameDraftChanged, onRenameActiveSession,
                                if (onDeleteSession != null) { { pendingDeletion = active.sessionId } } else onDeleteActiveSession)
                        }
                    }
                    AiConversationSessionBrowser(contextKey, sessions, activeSessionId, accent, enabled, onSelectSession,
                        onDeleteSession = onDeleteSession?.let { { session -> pendingDeletion = session.sessionId } })
                    if (onDeleteAllSessions != null && sessions.isNotEmpty()) {
                        TextButton(onClick = { pendingDeleteAll = true }, enabled = enabled, modifier = Modifier.fillMaxWidth()) {
                            Icon(Icons.Default.Delete, null, tint = MaterialTheme.colorScheme.error)
                            Text(stringResource(R.string.ai_sessions_delete_all), color = MaterialTheme.colorScheme.error,
                                modifier = Modifier.padding(start = 8.dp))
                        }
                    }
                }
            }
        }
        pendingDeletion?.let { sessionId ->
            AiConversationDeleteOneDialog(enabled, onConfirm = { onDeleteSession?.invoke(sessionId); pendingDeletion = null },
                onDismiss = { pendingDeletion = null })
        }
        if (pendingDeleteAll) AiConversationDeleteAllDialog(enabled,
            onConfirm = { pendingDeleteAll = false; if (onDeleteAllSessions?.invoke() == true) onDismiss() },
            onDismiss = { pendingDeleteAll = false })
    }
}
