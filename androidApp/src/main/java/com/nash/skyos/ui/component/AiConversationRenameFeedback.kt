package com.nash.skyos.ui.component

import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.saveable.Saver
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.semantics
import com.nash.skyos.R
import com.nash.skyos.ui.model.AiConversationActionContext
import com.nash.skyos.ui.model.AiConversationRenameDraft

/** SavedInstanceState only. Every consumer must re-scope this value before display or mutation. */
internal val AiConversationRenameDraftSaver = Saver<AiConversationRenameDraft, Any>(
    save = { listOf(1, it.context?.epoch, it.context?.sessionId, it.text, it.sourceTitle) },
    restore = { value ->
        val saved = value as? List<*>
        val epoch = saved?.getOrNull(1) as? String
        val session = saved?.getOrNull(2)
        val draft = saved?.getOrNull(3) as? String
        val title = saved?.getOrNull(4) as? String
        if (saved?.size == 5 && saved[0] == 1 && !epoch.isNullOrBlank() &&
            (session == null || (session is String && session.isNotBlank())) && draft != null && title != null) {
            AiConversationRenameDraft(AiConversationActionContext(epoch, session), draft, title)
        } else AiConversationRenameDraft()
    },
)

/** No success animation: only an update in the current local view is established. */
@Composable
internal fun AiConversationRenameFeedback(applied: Boolean) {
    Text(stringResource(if (applied) R.string.ai_sessions_rename_local else R.string.ai_sessions_rename_unconfirmed),
        style = MaterialTheme.typography.bodySmall,
        color = if (applied) MaterialTheme.colorScheme.onSurfaceVariant else MaterialTheme.colorScheme.error,
        modifier = Modifier.semantics { liveRegion = LiveRegionMode.Polite })
}
