package de.skydown.godai

import android.view.KeyEvent
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.focus.FocusRequester
import androidx.compose.ui.focus.focusRequester
import androidx.compose.ui.input.key.onPreviewKeyEvent
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.*
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import godai.local.GodaiDraft

/** Plain drawing and local key events only: no editable text node, system IME or clipboard. */
@Composable
internal fun Composer(session: GodaiSession, onSubmit: () -> Unit) {
    val keyboard = session.keyboard
    val focused = keyboard != null
    val focus = remember { FocusRequester() }
    val toggle = { if (focused) session.showKeyboard(null) else session.showKeyboard() }
    val keyboardLabel = stringResource(if (focused) R.string.godai_local_back else R.string.godai_local_keyboard)
    val colors = MaterialTheme.colorScheme
    val draft = session.draft
    val busy = session.responder.busy
    val canSend = !busy && draft.canSend
    LaunchedEffect(focused) { if (focused) focus.requestFocus() }
    Column(
        Modifier.fillMaxWidth().padding(vertical = 10.dp),
        verticalArrangement = Arrangement.spacedBy(10.dp),
    ) {
        if (draft.overLimit) {
            Text(GodaiDraft.WARNING, Modifier.semantics { liveRegion = LiveRegionMode.Polite }, color = colors.primary)
        }
        Surface(shape = RoundedCornerShape(28.dp), color = colors.surfaceVariant,
            border = BorderStroke(1.dp, if (focused) colors.primary else colors.outlineVariant)) {
            Row(
                Modifier.fillMaxWidth().padding(6.dp),
                horizontalArrangement = Arrangement.spacedBy(6.dp),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Row(
                    Modifier.weight(1f).heightIn(min = 48.dp)
                        .focusRequester(focus)
                        .onPreviewKeyEvent { focused && session.handleKey(it.nativeKeyEvent, onSubmit) }
                        .clickable(onClick = toggle)
                        .clearAndSetSemantics {
                            role = Role.Button
                            contentDescription = keyboardLabel
                            isSensitiveData = true
                            onClick { toggle(); true }
                        }
                        .padding(start = 12.dp),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(10.dp),
                ) {
                    Text(if (focused) "⌄" else "⌨", color = colors.primary, fontSize = 21.sp)
                    Text(
                        text = draft.text.replace("\n", " ↵ ").ifEmpty { stringResource(R.string.godai_local_placeholder) },
                        maxLines = 1, overflow = TextOverflow.StartEllipsis,
                        color = if (draft.text.isEmpty()) colors.onSurfaceVariant else colors.onSurface,
                    )
                }
                Surface(
                    onClick = if (busy) session.responder::stop else onSubmit,
                    enabled = busy || canSend, shape = CircleShape,
                    modifier = Modifier.size(48.dp).semantics { role = Role.Button },
                    color = if (busy || canSend) colors.primary else colors.outlineVariant,
                ) {
                    val action = stringResource(if (busy) R.string.godai_local_stop else R.string.godai_local_send)
                    Box(contentAlignment = Alignment.Center) {
                        Text(if (busy) "■" else "↑", Modifier.clearAndSetSemantics { contentDescription = action },
                            fontSize = if (busy) 20.sp else 26.sp,
                            color = if (busy || canSend) colors.onPrimary else colors.onSurfaceVariant)
                    }
                }
            }
        }
        if (keyboard != null) LocalKeyboard(keyboard, session)
    }
}

private fun GodaiSession.handleKey(key: KeyEvent, submit: () -> Unit): Boolean {
    if (key.action != KeyEvent.ACTION_DOWN || key.isCtrlPressed || key.isMetaPressed || key.isAltPressed) {
        return false
    }
    when (key.keyCode) {
        KeyEvent.KEYCODE_ENTER, KeyEvent.KEYCODE_NUMPAD_ENTER -> if (key.isShiftPressed) append("\n") else submit()
        KeyEvent.KEYCODE_DEL -> delete()
        KeyEvent.KEYCODE_ESCAPE -> showKeyboard(null)
        else -> {
            val value = key.unicodeChar
            if (value !in 32..0x10ffff || value in 0xd800..0xdfff || Character.isISOControl(value)) return false
            append(String(Character.toChars(value)))
        }
    }
    return true
}
