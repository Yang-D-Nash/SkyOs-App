package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.size
import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.key
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R
import com.nash.skyos.ui.model.DirectChatInboxPresentation

/** Describes the loaded window; no global count, auto-fetch or fabricated presence. */
@Composable
internal fun DirectChatInboxEmptyState(mode: DirectChatInboxPresentation, hasMore: Boolean, canCompose: Boolean,
    onClearSearch: () -> Unit, onCompose: () -> Unit) {
    val title = when (mode) {
        DirectChatInboxPresentation.Working -> stringResource(R.string.chat_inbox_working)
        DirectChatInboxPresentation.Unavailable -> stringResource(R.string.chat_inbox_unavailable)
        DirectChatInboxPresentation.NoResults -> stringResource(R.string.chat_inbox_no_results)
        DirectChatInboxPresentation.Empty -> stringResource(R.string.chat_inbox_empty)
    }
    val more = if (hasMore) " " + stringResource(R.string.chat_inbox_more_body) else ""
    val message = when (mode) {
        DirectChatInboxPresentation.Working -> stringResource(R.string.chat_inbox_working_body)
        DirectChatInboxPresentation.Unavailable -> stringResource(R.string.chat_inbox_unavailable_body)
        DirectChatInboxPresentation.NoResults -> stringResource(R.string.chat_inbox_search_body) + more
        DirectChatInboxPresentation.Empty -> stringResource(R.string.chat_inbox_empty_body) + more
    }
    val cue = when (mode) {
        DirectChatInboxPresentation.Working -> SkydownLottieCue.Pending
        DirectChatInboxPresentation.Unavailable -> SkydownLottieCue.Attention
        else -> SkydownLottieCue.Guidance
    }
    val accent = if (mode == DirectChatInboxPresentation.Unavailable) MaterialTheme.colorScheme.error else MaterialTheme.colorScheme.primary
    val indicator: @Composable () -> Unit = { SkydownLottieAccent(cue, accent, Modifier.size(24.dp)) }
    key(mode) {
        SkydownPremiumStatePanel(title = title, body = message,
            loading = mode == DirectChatInboxPresentation.Working,
            tone = if (mode == DirectChatInboxPresentation.Unavailable) SkydownFeedbackTone.Error else SkydownFeedbackTone.Neutral,
            actionLabel = if (mode.canClearSearch) stringResource(R.string.chat_inbox_clear_search)
                else if (mode.canCompose(canCompose)) stringResource(R.string.chat_inbox_start) else null,
            onAction = if (mode.canClearSearch) onClearSearch else if (mode.canCompose(canCompose)) onCompose else null,
            activityIndicator = if (mode == DirectChatInboxPresentation.Working) indicator else null,
            statusIndicator = if (mode == DirectChatInboxPresentation.Working) null else indicator)
    }
}
