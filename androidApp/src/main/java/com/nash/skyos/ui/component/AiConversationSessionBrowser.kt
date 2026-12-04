package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.automirrored.filled.ArrowForward
import androidx.compose.material.icons.filled.Search
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.data.AiConversationHistorySessionSnapshot
import com.nash.skyos.ui.model.AiConversationSessionWindow
import com.nash.skyos.ui.model.AiConversationSessionWindowState

/** Local filtering and bounded paging only; no listener, reload or network paging. */
@Composable
internal fun AiConversationSessionBrowser(contextKey: String, sessions: List<AiConversationHistorySessionSnapshot>,
    activeSessionId: String?, accent: Color, enabled: Boolean, onSelectSession: (String) -> Unit,
    onDeleteSession: ((AiConversationHistorySessionSnapshot) -> Unit)? = null) {
    // Leere Chats (Standardtitel, nie eine Nachricht) erscheinen nicht im Verlauf – außer dem offenen (wie iOS).
    val listed = sessions.filter { it.sessionId == activeSessionId || !(it.promptCount == 0 && it.preview.isBlank() &&
        it.title == com.nash.skyos.data.AiConversationHistorySession.DEFAULT_SESSION_TITLE) }
    var state by remember(contextKey) { mutableStateOf(AiConversationSessionWindowState(contextKey)) }
    val scoped = state.scopedTo(contextKey)
    val window = AiConversationSessionWindow(listed.map { AiConversationSessionWindow.Item(it.sessionId, it.title) },
        query = scoped.query, requestedPage = scoped.page)
    val visibleIds = window.visibleIDs.toSet()
    val focus = LocalFocusManager.current
    LaunchedEffect(contextKey, sessions) { state = state.scopedTo(contextKey).clampedTo(window) }
    Column {
        // Eine Suchzeile statt Überschrift + Feldtitel (Owner 04.12.); erst ab mehreren Chats.
        if (listed.size > 4) SkydownPremiumTextField(value = scoped.query, onValueChange = { state = scoped.searching(it) },
            label = stringResource(R.string.ai_sessions_search), leadingIcon = Icons.Default.Search,
            keyboardOptions = KeyboardOptions(imeAction = ImeAction.Search),
            keyboardActions = KeyboardActions(onSearch = { focus.clearFocus() }),
            modifier = Modifier.padding(bottom = SkydownUiTokens.stackSpacingPill))
        if (window.pageCount > 1) {
            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically) {
                SkydownPremiumIconAction(Icons.AutoMirrored.Filled.ArrowBack,
                    stringResource(R.string.ai_sessions_previous_page), onClick = {
                        focus.clearFocus(); state = scoped.movingTo(window.currentPage - 1)
                    }, enabled = enabled && window.currentPage > 0, size = SkydownActionTokens.minimumTarget)
                Text("${window.currentPage + 1} / ${window.pageCount}", style = MaterialTheme.typography.labelMedium)
                SkydownPremiumIconAction(Icons.AutoMirrored.Filled.ArrowForward,
                    stringResource(R.string.ai_sessions_next_page), onClick = {
                        focus.clearFocus(); state = scoped.movingTo(window.currentPage + 1)
                    }, enabled = enabled && window.currentPage + 1 < window.pageCount, size = SkydownActionTokens.minimumTarget)
            }
        }
        if (window.resultCount == 0) key(contextKey, sessions.isEmpty()) {
            SkydownPremiumStatePanel(title = stringResource(R.string.ai_sessions_label),
                body = stringResource(if (sessions.isEmpty()) R.string.ai_sessions_loaded_empty else R.string.ai_sessions_no_match),
                statusIndicator = { SkydownLottieAccent(SkydownLottieCue.Guidance, accent, Modifier.size(24.dp)) })
        } else listed.filter { it.sessionId in visibleIds }.forEach { session ->
            key(session.sessionId) {
                AiConversationSessionRow(session, session.sessionId == activeSessionId, accent, enabled,
                    onSelect = { onSelectSession(session.sessionId) },
                    onDelete = onDeleteSession?.let { { it(session) } })
            }
        }
    }
}
