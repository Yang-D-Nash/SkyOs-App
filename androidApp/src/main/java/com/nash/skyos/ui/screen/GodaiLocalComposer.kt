package com.nash.skyos.ui.screen

import android.view.KeyEvent
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.Send
import androidx.compose.material.icons.automirrored.filled.Backspace
import androidx.compose.material.icons.filled.Keyboard
import androidx.compose.material.icons.filled.KeyboardHide
import androidx.compose.material.icons.filled.Stop
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.focus.FocusRequester
import androidx.compose.ui.focus.focusRequester
import androidx.compose.ui.input.key.onPreviewKeyEvent
import androidx.compose.ui.platform.LocalConfiguration
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.isSensitiveData
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.onClick
import androidx.compose.ui.semantics.role
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import godai.local.GodaiDraft
import godai.local.GodaiKeypad

/** No editable text node: never opens a system IME, selection menu, clipboard or dictation. */
@Composable
internal fun GodaiLocalComposer(
    draft: GodaiDraft,
    typing: Boolean,
    busy: Boolean,
    onStop: () -> Unit,
    onType: (Boolean) -> Unit,
    onAppend: (String) -> Unit,
    onDelete: () -> Unit,
    onSend: () -> Unit,
) {
    val keyboard = stringResource(R.string.godai_local_keyboard)
    val focus = remember { FocusRequester() }
    LaunchedEffect(typing) { if (typing) focus.requestFocus() }
    Column(Modifier.fillMaxWidth().padding(8.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
        if (draft.overLimit) {
            Text(GodaiDraft.WARNING, Modifier.semantics { liveRegion = LiveRegionMode.Polite },
                color = MaterialTheme.colorScheme.primary)
        }
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalAlignment = Alignment.CenterVertically) {
            Surface(Modifier.weight(1f), shape = RoundedCornerShape(20.dp), color = MaterialTheme.colorScheme.surfaceVariant) {
                Row(
                    Modifier.fillMaxWidth().heightIn(min = 48.dp)
                        .focusRequester(focus)
                        .onPreviewKeyEvent {
                            val event = it.nativeKeyEvent
                            if (!typing || event.action != KeyEvent.ACTION_DOWN || event.isCtrlPressed ||
                                event.isMetaPressed || event.isAltPressed) return@onPreviewKeyEvent false
                            when (event.keyCode) {
                                KeyEvent.KEYCODE_ENTER, KeyEvent.KEYCODE_NUMPAD_ENTER ->
                                    if (event.isShiftPressed) onAppend("\n") else if (!busy) onSend()
                                KeyEvent.KEYCODE_DEL -> onDelete()
                                else -> {
                                    val code = event.unicodeChar
                                    if (code !in 32..0x10ffff || code in 0xd800..0xdfff || Character.isISOControl(code)) {
                                        return@onPreviewKeyEvent false
                                    }
                                    onAppend(String(Character.toChars(code)))
                                }
                            }
                            true
                        }
                        .clickable { onType(!typing) }
                        .clearAndSetSemantics {
                            role = Role.Button
                            contentDescription = keyboard
                            isSensitiveData = true
                            onClick { onType(!typing); true }
                        }
                        .padding(vertical = 10.dp, horizontal = 14.dp),
                    horizontalArrangement = Arrangement.spacedBy(10.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Icon(if (typing) Icons.Default.KeyboardHide else Icons.Default.Keyboard, null)
                    Text(
                        text = draft.text.replace("\n", " ↵ ").ifEmpty { stringResource(R.string.godai_local_placeholder) },
                        maxLines = 1, overflow = TextOverflow.StartEllipsis,
                        color = if (draft.text.isEmpty()) MaterialTheme.colorScheme.onSurfaceVariant else MaterialTheme.colorScheme.onSurface,
                    )
                }
            }
            FilledIconButton(onClick = if (busy) onStop else onSend,
                enabled = busy || draft.canSend, modifier = Modifier.size(48.dp)) {
                if (busy) Icon(Icons.Default.Stop, stringResource(R.string.godai_local_stop))
                else Icon(Icons.AutoMirrored.Filled.Send, stringResource(R.string.godai_local_send))
            }
        }
        if (typing) GuideKeyboard(onAppend, onDelete)
    }
}

@Composable
private fun GuideKeyboard(append: (String) -> Unit, delete: () -> Unit) {
    val language = LocalConfiguration.current.locales[0].language
    val layout = remember(language) { GodaiKeypad(language) }
    var page by remember(layout) { mutableStateOf(layout.initial) }
    var uppercase by remember(page) { mutableStateOf(false) }
    BoxWithConstraints(Modifier.fillMaxWidth()) {
        val rows = page.rows(maxWidth.value)
        val keyHeight = ((maxHeight - 4.dp * rows.size) / (rows.size + 1)).coerceIn(28.dp, 48.dp)
        Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
            rows.forEach { row ->
                Row(Modifier.fillMaxWidth().height(keyHeight), horizontalArrangement = Arrangement.spacedBy(3.dp)) {
                    row.forEach { key ->
                        val label = layout.label(key, uppercase)
                        GuideKey(Modifier.weight(1f), {
                            when (key) {
                                '⇧' -> uppercase = !uppercase
                                '↵' -> append("\n")
                                else -> {
                                    append(label)
                                    uppercase = false
                                }
                            }
                        }) {
                            Text(label, Modifier.semantics { isSensitiveData = true }, maxLines = 1)
                        }
                    }
                }
            }
            Row(Modifier.fillMaxWidth().height(keyHeight), horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                val toggle = layout.toggle(page)
                val more = layout.more(page)
                GuideKey(Modifier.weight(1.2f), { page = toggle }) {
                    Text(toggle.label, maxLines = 1)
                }
                val description = stringResource(R.string.godai_local_more) + " · " + more.label
                GuideKey(Modifier.weight(1.1f), { page = more }) {
                    Text(more.label, Modifier.clearAndSetSemantics { contentDescription = description })
                }
                GuideKey(Modifier.weight(2.4f), { append(" ") }) {
                    Text(stringResource(R.string.godai_local_space), maxLines = 1, overflow = TextOverflow.Ellipsis)
                }
                GuideKey(Modifier.weight(1f), delete) {
                    Icon(Icons.AutoMirrored.Filled.Backspace, stringResource(R.string.godai_local_delete))
                }
            }
        }
    }
}

@Composable
private fun GuideKey(modifier: Modifier, onPress: () -> Unit, content: @Composable () -> Unit) {
    Surface(modifier.fillMaxHeight(), shape = RoundedCornerShape(8.dp), color = MaterialTheme.colorScheme.surfaceVariant) {
        Box(Modifier.clickable(role = Role.Button, onClick = onPress), contentAlignment = Alignment.Center) {
            content()
        }
    }
}
