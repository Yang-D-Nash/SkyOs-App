package com.nash.skyos.ui.component

import android.widget.Toast
import androidx.compose.foundation.gestures.detectTapGestures
import androidx.compose.foundation.layout.Box
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.semantics.CustomAccessibilityAction
import androidx.compose.ui.semantics.customActions
import androidx.compose.ui.semantics.onLongClick
import androidx.compose.ui.semantics.semantics
import com.nash.skyos.data.repository.ChatMessageActions

/** Message actions use long press and assistive actions, not a button in every row. */
@Composable
fun DirectChatMessageActions(text: String, content: @Composable () -> Unit) {
    val context = LocalContext.current
    val actions = remember(context) { ChatMessageActions(context) }
    var expanded by remember(text) { mutableStateOf(false) }
    val copy: () -> Boolean = {
        actions.copy(text).also { copied ->
            Toast.makeText(context, if (copied) "Kopiert" else "Kopieren nicht möglich", Toast.LENGTH_SHORT).show()
        }
    }
    val share: () -> Boolean = {
        actions.share(text).also { shared ->
            if (!shared) Toast.makeText(context, "Teilen nicht möglich", Toast.LENGTH_SHORT).show()
        }
    }
    Box(Modifier.pointerInput(text, actions) { detectTapGestures(onLongPress = { expanded = true }) }
        .semantics(mergeDescendants = true) {
            onLongClick("Nachrichtenaktionen") { expanded = true; true }
            customActions = listOf(CustomAccessibilityAction("Kopieren", copy), CustomAccessibilityAction("Teilen", share))
        }) {
        content()
        DropdownMenu(expanded = expanded, onDismissRequest = { expanded = false }) {
            DropdownMenuItem(text = { Text("Kopieren") }, onClick = { expanded = false; copy() })
            DropdownMenuItem(text = { Text("Teilen") }, onClick = { expanded = false; share() })
        }
    }
}
