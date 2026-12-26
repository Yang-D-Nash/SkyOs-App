package com.nash.skyos.ui.component

import android.content.ClipData
import android.content.Intent
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Check
import androidx.compose.material.icons.filled.ContentCopy
import androidx.compose.material.icons.filled.Share
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.ClipEntry
import androidx.compose.ui.platform.LocalClipboard
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.AnnotatedString
import androidx.compose.ui.text.SpanStyle
import androidx.compose.ui.text.buildAnnotatedString
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.withStyle
import androidx.compose.ui.unit.dp
import com.nash.skyos.data.CoWriterResult
import kotlinx.coroutines.launch
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R

/** Ergebnis: Zeilen untereinander, Reimsilben in [Klammern] leuchten; Tippen kopiert. iOS: CoWriterResultView. */
@Composable
fun CoWriterResultBlock(
    result: CoWriterResult,
    librarySave: com.nash.skyos.ui.viewmodel.CoWriterLibrarySave = com.nash.skyos.ui.viewmodel.CoWriterLibrarySave.Idle,
    librarySaveError: String? = null,
    onSaveToLibrary: (() -> Unit)? = null,
) {
    val clipboard = LocalClipboard.current
    val context = LocalContext.current
    val haptics = LocalHapticFeedback.current
    val scope = rememberCoroutineScope()
    val accent = MaterialTheme.colorScheme.primary
    var copied by remember(result) { mutableStateOf<Int?>(null) }
    val allText = result.lines.joinToString("\n")
    fun copy(text: String, index: Int) {
        haptics.performHapticFeedback(HapticFeedbackType.LongPress)
        copied = index
        scope.launch { clipboard.setClipEntry(ClipEntry(ClipData.newPlainText("Co-Writer", text))) }
    }

    Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Column(Modifier.weight(1f)) {
                Text(result.mode.title.uppercase(), style = MaterialTheme.typography.labelMedium, color = accent)
                if (result.usedProfile) Text(stringResource(R.string.songwriting_co_writer_result_in_your_style), style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant)
            }
            IconButton(onClick = { copy(allText, -1) }) {
                SkydownAnimatedIcon(if (copied == -1) Icons.Default.Check else Icons.Default.ContentCopy,
                    stringResource(if (copied == -1) R.string.a11y_copy_done else R.string.a11y_copy_all))
            }
            IconButton(onClick = {
                context.startActivity(Intent.createChooser(Intent(Intent.ACTION_SEND).setType("text/plain")
                    .putExtra(Intent.EXTRA_TEXT, allText), null))
            }) { Icon(Icons.Default.Share, stringResource(R.string.agent_bubble_share)) }
        }
        result.lines.forEachIndexed { index, line ->
            if (line.trim() == "—") {
                HorizontalDivider(Modifier.padding(vertical = 6.dp), color = MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.4f))
            } else {
                val interaction = remember(index) { MutableInteractionSource() }
                Row(Modifier.fillMaxWidth().heightIn(min = 32.dp)
                    .skydownPressable(interactionSource = interaction, pressedScale = 0.99f)
                    .clickable(interactionSource = interaction, indication = null,
                        onClickLabel = stringResource(R.string.ai_songwriting_co_writer_result_copy_line)) {
                        copy(line.replace("[", "").replace("]", ""), index)
                    }, verticalAlignment = Alignment.CenterVertically) {
                    Text(highlighted(line, accent), style = MaterialTheme.typography.bodyLarge, modifier = Modifier.weight(1f))
                    if (copied == index) Icon(Icons.Default.Check, stringResource(R.string.a11y_copy_done), tint = accent, modifier = Modifier.size(16.dp))
                }
            }
        }
        if (result.tags.isNotEmpty()) Text(result.tags.joinToString("  ") { "#$it" }, style = MaterialTheme.typography.labelMedium,
            color = MaterialTheme.colorScheme.tertiary)
        if (result.notes.isNotEmpty()) Text(result.notes, style = MaterialTheme.typography.bodyMedium,
            color = MaterialTheme.colorScheme.onSurfaceVariant)
        if (result.usedLibrary.isNotEmpty()) Text(stringResource(R.string.songwriting_co_writer_result_from_your_library, result.usedLibrary.joinToString()),
            style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
        if (onSaveToLibrary != null && result.mode != com.nash.skyos.data.CoWriterMode.Style) {
            val saved = librarySave == com.nash.skyos.ui.viewmodel.CoWriterLibrarySave.Saved
            androidx.compose.material3.TextButton(onClick = onSaveToLibrary,
                enabled = !saved && librarySave != com.nash.skyos.ui.viewmodel.CoWriterLibrarySave.Saving) {
                Text(stringResource(if (saved) R.string.ai_cowriter_library_added else R.string.ai_cowriter_library_add), maxLines = 1)
            }
            librarySaveError?.let { Text(it, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant) }
        }
        if (result.missingMaterial.isNotEmpty()) Text(stringResource(R.string.songwriting_co_writer_result_not_read_the_rest, result.missingMaterial.joinToString()),
            style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
    }
}

private fun highlighted(line: String, accent: Color): AnnotatedString = buildAnnotatedString {
    var rest = line
    while (true) {
        val open = rest.indexOf('[')
        val close = if (open >= 0) rest.indexOf(']', open) else -1
        if (open < 0 || close < 0) break
        append(rest.substring(0, open))
        withStyle(SpanStyle(color = accent, fontWeight = FontWeight.SemiBold)) { append(rest.substring(open + 1, close)) }
        rest = rest.substring(close + 1)
    }
    append(rest)
}
