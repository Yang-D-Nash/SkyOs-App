package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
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
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.data.AiConversationHistorySessionSnapshot
import com.nash.skyos.ui.model.AiConversationSessionWindow
import com.nash.skyos.ui.model.AiConversationSessionWindowState

/** Local filtering and bounded paging only; no listener, reload or network paging. */
@Composable
internal fun AiConversationSessionBrowser(contextKey: String, sessions: List<AiConversationHistorySessionSnapshot>,
    activeSessionId: String?, accent: Color, enabled: Boolean, onSelectSession: (String) -> Unit) {
    var state by remember(contextKey) { mutableStateOf(AiConversationSessionWindowState(contextKey)) }
    val scoped = state.scopedTo(contextKey)
    val window = AiConversationSessionWindow(sessions.map { AiConversationSessionWindow.Item(it.sessionId, it.title) },
        query = scoped.query, requestedPage = scoped.page)
    val visibleIds = window.visibleIDs.toSet()
    val focus = LocalFocusManager.current
    LaunchedEffect(contextKey, sessions) { state = state.scopedTo(contextKey).clampedTo(window) }
    Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill)) {
        Text(stringResource(R.string.ai_sessions_label), style = MaterialTheme.typography.titleMedium,
            color = accent, modifier = Modifier.semantics { heading() })
        SkydownPremiumTextField(value = scoped.query, onValueChange = { state = scoped.searching(it) },
            label = stringResource(R.string.ai_sessions_search), leadingIcon = Icons.Default.Search,
            keyboardOptions = KeyboardOptions(imeAction = ImeAction.Search),
            keyboardActions = KeyboardActions(onSearch = { focus.clearFocus() }))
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
        } else sessions.filter { it.sessionId in visibleIds }.forEach { session ->
            key(session.sessionId) {
                AiConversationSessionRow(session, session.sessionId == activeSessionId, accent, enabled,
                    onSelect = { onSelectSession(session.sessionId) })
            }
        }
        Text(stringResource(R.string.ai_sessions_loaded_scope), style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.onSurfaceVariant)
    }
}
