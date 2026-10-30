package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.*
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.MoreHoriz
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.semantics
import com.nash.skyos.data.repository.ChatMessageActions
import kotlinx.coroutines.delay
import java.text.DateFormat
import java.util.Date

@Composable
fun DirectChatMessageActions(text: String, sentAt: Long) {
    val context = LocalContext.current
    val actions = remember(context) { ChatMessageActions(context) }
    var expanded by remember { mutableStateOf(false) }
    var feedback by remember { mutableStateOf<String?>(null) }
    LaunchedEffect(feedback) { if (feedback != null) { delay(2000); feedback = null } }
    Row(verticalAlignment = Alignment.CenterVertically) {
        Text(feedback ?: DateFormat.getTimeInstance(DateFormat.SHORT).format(Date(sentAt)), style = MaterialTheme.typography.labelSmall,
            color = MaterialTheme.colorScheme.onSurfaceVariant, modifier = Modifier.semantics { liveRegion = LiveRegionMode.Polite })
        Box {
            IconButton(onClick = { expanded = true }) { Icon(Icons.Default.MoreHoriz, "Nachrichtenaktionen") }
            DropdownMenu(expanded = expanded, onDismissRequest = { expanded = false }) {
                DropdownMenuItem(text = { Text("Kopieren") }, onClick = {
                    expanded = false; feedback = if (actions.copy(text)) "Kopiert" else "Kopieren nicht möglich"
                })
                DropdownMenuItem(text = { Text("Teilen") }, onClick = {
                    expanded = false
                    if (!actions.share(text)) feedback = "Teilen nicht möglich"
                })
            }
        }
    }
}
