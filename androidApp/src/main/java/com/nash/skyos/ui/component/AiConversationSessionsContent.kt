package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.key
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
    onSelectSession: (String) -> Unit, onRenameActiveSession: () -> Boolean, onDeleteActiveSession: () -> Unit) {
    key(contextKey) {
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
                    Text(stringResource(R.string.ai_sessions_subtitle), style = MaterialTheme.typography.bodyMedium,
                        color = MaterialTheme.colorScheme.onSurfaceVariant)
                    sessions.firstOrNull { it.sessionId == activeSessionId }?.let { active ->
                        key(active.sessionId) {
                            AiConversationActiveSessionEditor(active.title, renameDraft, accent, enabled,
                                onRenameDraftChanged, onRenameActiveSession, onDeleteActiveSession)
                        }
                    }
                    AiConversationSessionBrowser(contextKey, sessions, activeSessionId, accent, enabled, onSelectSession)
                }
            }
        }
    }
}
