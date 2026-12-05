package com.nash.skyos.ui.component

import android.widget.Toast
import androidx.compose.foundation.gestures.detectTapGestures
import androidx.compose.foundation.layout.Box
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalView
import androidx.compose.ui.semantics.CustomAccessibilityAction
import androidx.compose.ui.semantics.customActions
import androidx.compose.ui.semantics.onLongClick
import androidx.compose.ui.semantics.semantics
import com.nash.skyos.data.repository.ChatMessageActions
import kotlinx.coroutines.delay
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R

/** Message actions use long press and assistive actions, not a button in every row. */
@Composable
fun DirectChatMessageActions(text: String, content: @Composable (copied: Boolean) -> Unit) {
    val context = LocalContext.current
    val view = LocalView.current
    val actions = remember(context) { ChatMessageActions(context) }
    var expanded by remember(text) { mutableStateOf(false) }
    var copied by remember(text) { mutableStateOf(false) }
    var copyFeedbackGeneration by remember(text) { mutableIntStateOf(0) }
    LaunchedEffect(text, copyFeedbackGeneration) {
        if (copied) {
            delay(1_400)
            copied = false
        }
    }
    val copy: () -> Boolean = {
        actions.copy(text).also { succeeded ->
            if (succeeded) {
                copied = true
                copyFeedbackGeneration++
                view.performSkydownHaptic(SkydownHapticKind.Success)
            } else {
                copied = false
                Toast.makeText(context, "Kopieren nicht möglich", Toast.LENGTH_SHORT).show()
            }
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
        content(copied)
        DropdownMenu(expanded = expanded, onDismissRequest = { expanded = false }) {
            DropdownMenuItem(text = { Text(stringResource(R.string.ai_action_copy)) }, onClick = { expanded = false; copy() })
            DropdownMenuItem(text = { Text(stringResource(R.string.ai_action_share)) }, onClick = { expanded = false; share() })
        }
    }
}
