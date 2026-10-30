package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.KeyboardArrowUp
import androidx.compose.material.icons.filled.KeyboardArrowDown
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.unit.dp
import androidx.compose.ui.text.input.ImeAction
import com.nash.skyos.model.chat.ChatMessage

/** Loaded-window search only. State is scoped to the caller's conversation key. */
@Composable
fun DirectChatMessageSearch(messages: List<ChatMessage>, selectedId: String?, onJump: (String) -> Unit, onClose: () -> Unit, onSelection: (String?) -> Unit) {
    var query by remember { mutableStateOf("") }
    val term = query.trim()
    val matches = remember(messages, term) {
        if (term.isEmpty()) emptyList() else messages.asReversed().filter { it.text.contains(term, ignoreCase = true) }
    }
    val selectedIndex = matches.indexOfFirst { it.id == selectedId }
    val index = selectedIndex.coerceAtLeast(0)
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
    Surface(tonalElevation = 2.dp) {
        Column(Modifier.fillMaxWidth().padding(horizontal = 16.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                OutlinedTextField(query, { query = it; onSelection(null) }, modifier = Modifier.weight(1f),
                    placeholder = { Text("Nachrichten durchsuchen") }, singleLine = true,
                    keyboardOptions = KeyboardOptions(imeAction = ImeAction.Search),
                    keyboardActions = KeyboardActions(onSearch = { jump(0) }))
                IconButton(onClick = onClose) { Icon(Icons.Default.Close, "Suche schließen") }
            }
            Column {
                Text(if (term.isEmpty()) "Nur geladene Nachrichten" else if (matches.isEmpty()) "Kein Treffer in geladenen Nachrichten"
                    else if (selectedIndex < 0) "${matches.size} Treffer · geladen" else "${index + 1} von ${matches.size} · geladen",
                    style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.End, verticalAlignment = Alignment.CenterVertically) {
                IconButton(onClick = { jump(-1) }, enabled = matches.isNotEmpty() && index > 0) { Icon(Icons.Default.KeyboardArrowUp, "Neuerer Treffer") }
                IconButton(onClick = { jump(1) }, enabled = matches.isNotEmpty() && index < matches.lastIndex) { Icon(Icons.Default.KeyboardArrowDown, "Älterer Treffer") }
                if (matches.isNotEmpty() && selectedIndex < 0) TextButton(onClick = { jump(0) }) { Text("Zeigen") }
                }
            }
        }
    }
}
