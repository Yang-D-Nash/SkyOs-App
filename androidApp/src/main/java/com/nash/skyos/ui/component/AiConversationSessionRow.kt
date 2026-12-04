package com.nash.skyos.ui.component

import android.text.format.DateUtils
import androidx.compose.foundation.ExperimentalFoundationApi
import androidx.compose.foundation.combinedClickable
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Check
import androidx.compose.material.icons.filled.Delete
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.selected
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.data.AiConversationHistorySession
import com.nash.skyos.data.AiConversationHistorySessionSnapshot
import java.text.DateFormat
import java.util.Date

/**
 * Eine Verlaufszeile wie bei ChatGPT/Claude/Gemini (Owner 04.12., wie iOS): Titel, wann, worum es ging – ohne
 * Kasten. Ein Chat ohne eigenen Titel heißt nach seiner ersten Frage, sonst nach seinem Datum. Gedrückthalten
 * bietet „Löschen“ an.
 */
@OptIn(ExperimentalFoundationApi::class)
@Composable
internal fun AiConversationSessionRow(session: AiConversationHistorySessionSnapshot, isSelected: Boolean,
    accent: Color, enabled: Boolean, onSelect: () -> Unit, onDelete: (() -> Unit)? = null) {
    val colors = MaterialTheme.colorScheme
    val largeText = LocalDensity.current.fontScale >= 1.5f
    var showsMenu by remember(session.sessionId) { mutableStateOf(false) }
    val hasOwnTitle = session.title != AiConversationHistorySession.DEFAULT_SESSION_TITLE
    val title = when {
        hasOwnTitle -> session.title
        session.preview.isNotBlank() -> session.preview
        else -> stringResource(R.string.ai_history_untitled_format,
            DateFormat.getDateInstance(DateFormat.MEDIUM).format(Date(session.updatedAtEpochMillis)))
    }
    val whenText = DateUtils.getRelativeTimeSpanString(session.updatedAtEpochMillis).toString()
    val detail = if (hasOwnTitle && session.preview.isNotBlank() && session.preview != session.title)
        "$whenText · ${session.preview}" else whenText
    Box {
        Column(Modifier.fillMaxWidth().heightIn(min = SkydownActionTokens.minimumTarget)
            .combinedClickable(enabled = enabled, role = Role.Button, onClick = onSelect,
                onLongClick = onDelete?.let { { showsMenu = true } })
            .semantics { selected = isSelected }) {
            Row(Modifier.padding(vertical = 10.dp), verticalAlignment = Alignment.CenterVertically) {
                Column(Modifier.weight(1f)) {
                    Text(title, style = MaterialTheme.typography.bodyLarge,
                        fontWeight = if (isSelected) FontWeight.SemiBold else FontWeight.Normal,
                        maxLines = if (largeText) Int.MAX_VALUE else 1, overflow = TextOverflow.Ellipsis)
                    Text(detail, style = MaterialTheme.typography.bodySmall, color = colors.onSurfaceVariant,
                        maxLines = if (largeText) Int.MAX_VALUE else 1, overflow = TextOverflow.Ellipsis)
                }
                if (isSelected) Icon(Icons.Default.Check, contentDescription = null, tint = accent)
            }
            HorizontalDivider(thickness = 0.5.dp, color = colors.onSurfaceVariant.copy(alpha = 0.18f))
        }
        if (onDelete != null) DropdownMenu(expanded = showsMenu, onDismissRequest = { showsMenu = false }) {
            DropdownMenuItem(text = { Text(stringResource(R.string.ai_sessions_item_delete), color = colors.error) },
                leadingIcon = { Icon(Icons.Default.Delete, null, tint = colors.error) },
                onClick = { showsMenu = false; onDelete() })
        }
    }
}
