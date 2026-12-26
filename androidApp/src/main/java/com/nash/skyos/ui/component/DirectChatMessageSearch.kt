package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.snap
import androidx.compose.animation.core.tween
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.Cancel
import androidx.compose.material.icons.filled.KeyboardArrowUp
import androidx.compose.material.icons.filled.KeyboardArrowDown
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.unit.dp
import androidx.compose.ui.text.input.ImeAction
import com.nash.skyos.model.chat.ChatMessage
import com.nash.skyos.ui.theme.skydownCardBackground
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R

/** Loaded-window search only. State is scoped to the caller's conversation key and survives rotation. */
@Composable
fun DirectChatMessageSearch(messages: List<ChatMessage>, selectedId: String?, onJump: (String) -> Unit, onClose: () -> Unit, onSelection: (String?) -> Unit) {
    var query by rememberSaveable { mutableStateOf("") }
    val term = query.trim()
    val matches = remember(messages, term) {
        if (term.isEmpty()) emptyList() else messages.asReversed().filter { it.text.contains(term, ignoreCase = true) }
    }
    val selectedIndex = matches.indexOfFirst { it.id == selectedId }
    val index = selectedIndex.coerceAtLeast(0)
    val scheme = MaterialTheme.colorScheme
    val reduceMotion = rememberSkydownReduceMotion()
    val resultInk by animateColorAsState(if (matches.isEmpty()) scheme.onSurfaceVariant else scheme.primary,
        animationSpec = if (reduceMotion) snap() else tween(SkydownMotionTokens.microInteractionMillis), label = "chatSearchResults")
    LaunchedEffect(matches.map { it.id }) {
        if (selectedId != null && selectedIndex < 0) onSelection(null)
    }
    val focus = LocalFocusManager.current
    fun jump(offset: Int) {
        if (matches.isEmpty()) return
        val target = (if (selectedIndex < 0) 0 else index + offset).coerceIn(0, matches.lastIndex)
        onSelection(matches[target].id)
        focus.clearFocus()
        onJump(matches[target].id)
    }
    Surface(Modifier.fillMaxWidth().padding(horizontal = 16.dp, vertical = 8.dp), color = scheme.skydownCardBackground(),
        shape = RoundedCornerShape(SkydownUiTokens.cardCornerRadius), border = BorderStroke(1.dp, scheme.outlineVariant)) {
        Column(Modifier.fillMaxWidth().padding(12.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                SkydownPremiumTextField(query, { query = it; onSelection(null) }, modifier = Modifier.weight(1f),
                    placeholderContent = { Text(stringResource(R.string.direct_chat_message_search_search_messages)) }, singleLine = true,
                    trailingIcon = { Box(Modifier.size(48.dp), contentAlignment = Alignment.Center) {
                        if (query.isNotEmpty()) IconButton(onClick = { query = ""; onSelection(null) }, modifier = Modifier.size(48.dp)) {
                            Icon(Icons.Default.Cancel, stringResource(R.string.common_clear_search))
                        }
                    } },
                    keyboardOptions = KeyboardOptions(imeAction = ImeAction.Search, autoCorrectEnabled = false),
                    keyboardActions = KeyboardActions(onSearch = { jump(0) }))
                IconButton(onClick = onClose, modifier = Modifier.size(48.dp)) { Icon(Icons.Default.Close, stringResource(R.string.chat_search_a11y_close)) }
            }
            Column {
                Text(when {
                    term.isEmpty() -> stringResource(R.string.chat_search_a11y_loaded)
                    matches.isEmpty() -> stringResource(R.string.chat_search_a11y_no_results)
                    selectedIndex < 0 -> stringResource(R.string.chat_search_a11y_count, matches.size)
                    else -> stringResource(R.string.chat_search_a11y_position, index + 1, matches.size)
                },
                    style = MaterialTheme.typography.bodySmall, color = resultInk)
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.End, verticalAlignment = Alignment.CenterVertically) {
                IconButton(onClick = { jump(-1) }, modifier = Modifier.size(48.dp), enabled = matches.isNotEmpty() && index > 0) { Icon(Icons.Default.KeyboardArrowUp, stringResource(R.string.chat_search_a11y_newer)) }
                IconButton(onClick = { jump(1) }, modifier = Modifier.size(48.dp), enabled = matches.isNotEmpty() && index < matches.lastIndex) { Icon(Icons.Default.KeyboardArrowDown, stringResource(R.string.chat_search_a11y_older)) }
                if (matches.isNotEmpty() && selectedIndex < 0) TextButton(onClick = { jump(0) }, modifier = Modifier.heightIn(min = 48.dp)) { Text(stringResource(R.string.direct_chat_message_search_show)) }
                }
            }
        }
    }
}
