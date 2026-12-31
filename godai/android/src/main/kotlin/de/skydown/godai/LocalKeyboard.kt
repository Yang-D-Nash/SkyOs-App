package de.skydown.godai

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalConfiguration
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.isSensitiveData
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import godai.local.GodaiKeypad

@Composable
internal fun LocalKeyboard(pad: Pad, session: GodaiSession) {
    val language = LocalConfiguration.current.locales[0].language
    val layout = remember(language) { GodaiKeypad(language) }
    var page by remember(layout, pad) {
        mutableStateOf(if (pad == Pad.Numbers) layout.numbers else layout.initial)
    }
    var uppercase by remember(page) { mutableStateOf(false) }
    BoxWithConstraints(Modifier.fillMaxWidth()) {
        val rows = page.rows(maxWidth.value)
        val keyHeight = ((maxHeight - 4.dp * rows.size) / (rows.size + 1)).coerceIn(28.dp, 48.dp)
        Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
            rows.forEach { row ->
                Row(Modifier.fillMaxWidth().height(keyHeight), horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                    row.forEach { key ->
                        val label = layout.label(key, uppercase)
                        Key(label, modifier = Modifier.weight(1f), accent = key == '⇧' && uppercase) {
                            when (key) {
                                '⇧' -> uppercase = !uppercase
                                '↵' -> session.append("\n")
                                else -> {
                                    session.append(label)
                                    uppercase = false
                                }
                            }
                        }
                    }
                }
            }
            Row(Modifier.fillMaxWidth().height(keyHeight), horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                val toggle = layout.toggle(page)
                val more = layout.more(page)
                Key(toggle.label, Modifier.weight(1.2f), accent = true) { page = toggle }
                Key(more.label, Modifier.weight(1.1f),
                    stringResource(R.string.godai_local_more) + " · " + more.label) { page = more }
                Key(stringResource(R.string.godai_local_space), Modifier.weight(2.4f)) { session.append(" ") }
                Key("⌫", Modifier.weight(1f), stringResource(R.string.godai_local_delete), accent = true) {
                    session.delete()
                }
            }
        }
    }
}

@Composable
private fun Key(label: String, modifier: Modifier, description: String = label, accent: Boolean = false, press: () -> Unit) {
    val colors = MaterialTheme.colorScheme
    Surface(
        onClick = press, modifier = modifier.fillMaxHeight(), shape = RoundedCornerShape(8.dp),
        color = if (accent) colors.primary.copy(alpha = 0.12f) else colors.surfaceVariant,
    ) {
        Box(contentAlignment = Alignment.Center) {
            Text(
                label, modifier = Modifier.clearAndSetSemantics {
                    contentDescription = description
                    isSensitiveData = true
                },
                color = if (accent) colors.primary else colors.onSurface,
                maxLines = 1, overflow = TextOverflow.Ellipsis,
            )
        }
    }
}
