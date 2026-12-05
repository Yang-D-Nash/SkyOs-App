package com.nash.skyos.ui.component

import android.graphics.BitmapFactory
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Check
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.Groups
import androidx.compose.material.icons.filled.PersonOff
import androidx.compose.material.icons.filled.PersonSearch
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.selected
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.data.AiPersona
import com.nash.skyos.ui.theme.skydownAccentMystic
import com.nash.skyos.ui.theme.skydownSecondaryText
import com.nash.skyos.ui.viewmodel.AiPersonaSelectionState

/** Rundes Vorschaubild einer freigegebenen Person, sonst Initialen. */
@Composable
fun AiPersonaAvatar(previewBytes: ByteArray?, name: String, size: Dp, accent: Color, modifier: Modifier = Modifier) {
    val bitmap = remember(previewBytes) {
        previewBytes?.let { runCatching { BitmapFactory.decodeByteArray(it, 0, it.size)?.asImageBitmap() }.getOrNull() }
    }
    Box(
        modifier.size(size).clip(CircleShape).background(accent.copy(alpha = 0.16f))
            .border(1.dp, accent.copy(alpha = 0.35f), CircleShape),
        contentAlignment = Alignment.Center,
    ) {
        if (bitmap != null) {
            Image(bitmap, contentDescription = null, contentScale = ContentScale.Crop, modifier = Modifier.size(size))
        } else {
            val initials = name.split(" ").filter { it.isNotBlank() }.take(2).joinToString("") { it.take(1) }.uppercase()
            Text(initials, style = MaterialTheme.typography.labelSmall, fontWeight = FontWeight.Bold, color = accent)
        }
    }
}

/** Eine Person als Chip: Vorschaubild und Name in einer Zeile. */
@Composable
fun AiPersonaChip(persona: AiPersona, selected: Boolean, accent: Color, onClick: () -> Unit, enabled: Boolean = true) {
    Row(
        modifier = Modifier.heightIn(min = 44.dp).clip(RoundedCornerShape(50))
            .background(accent.copy(alpha = if (selected) 0.18f else 0.07f))
            .border(1.dp, accent.copy(alpha = if (selected) 0.6f else 0.2f), RoundedCornerShape(50))
            .clickable(enabled = enabled, onClick = onClick)
            .semantics { this.selected = selected; contentDescription = persona.displayName }
            .padding(start = 4.dp, end = 12.dp, top = 4.dp, bottom = 4.dp),
        horizontalArrangement = Arrangement.spacedBy(6.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        AiPersonaAvatar(persona.previewBytes, persona.displayName, 28.dp, accent)
        Text(persona.displayName, style = MaterialTheme.typography.labelMedium, fontWeight = FontWeight.SemiBold,
            maxLines = 1, softWrap = false, overflow = TextOverflow.Visible,
            color = if (selected) accent else MaterialTheme.colorScheme.onSurface)
        if (selected) Icon(Icons.Default.Check, contentDescription = null, Modifier.size(14.dp), tint = accent)
    }
}

/** Bild-Composer: optionale Person aus der freigegebenen Auswahl. Ohne freigegebene Person unsichtbar. */
@Composable
fun AiPersonaPickerSection(
    state: AiPersonaSelectionState,
    draft: String,
    enabled: Boolean,
    onReload: () -> Unit,
    onSelect: (AiPersona?) -> Unit,
    onDismissSuggestions: (String) -> Unit,
    modifier: Modifier = Modifier,
) {
    // Frisch laden, damit eine gerade erteilte Freigabe ohne Neustart erscheint.
    LaunchedEffect(Unit) { onReload() }
    if (state.personas.isEmpty() && state.errorMessage == null) return
    val accent = MaterialTheme.colorScheme.skydownAccentMystic()
    Column(modifier.testTag("ai.persona.picker"), verticalArrangement = Arrangement.spacedBy(8.dp)) {
        Text(stringResource(R.string.ai_persona_section_title), style = MaterialTheme.typography.labelSmall,
            fontWeight = FontWeight.Black, color = accent)
        Text(stringResource(R.string.ai_persona_section_footnote), style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.skydownSecondaryText())
        AiPersonaSuggestionRow(state, draft, accent, onSelect, onDismissSuggestions)
        Row(Modifier.horizontalScroll(rememberScrollState()), horizontalArrangement = Arrangement.spacedBy(8.dp),
            verticalAlignment = Alignment.CenterVertically) {
            val none = stringResource(R.string.ai_persona_none)
            SkydownIconLabelTooltip(none) {
                IconButton(onClick = { onSelect(null) }, enabled = enabled,
                    modifier = Modifier.semantics { selected = state.selectedId == null }) {
                    Icon(Icons.Default.PersonOff, contentDescription = none,
                        tint = if (state.selectedId == null) accent else MaterialTheme.colorScheme.skydownSecondaryText())
                }
            }
            state.personas.forEach { persona ->
                AiPersonaChip(persona, persona.id == state.selectedId, accent, enabled = enabled,
                    onClick = { onSelect(if (persona.id == state.selectedId) null else persona) })
            }
        }
        state.errorMessage?.let {
            Text(it, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.skydownSecondaryText())
        }
    }
}

/** Erkennt einen Namen im Entwurf und fragt nach. Ein Treffer: vorschlagen. Mehrere: wählen lassen. */
@Composable
fun AiPersonaSuggestionRow(
    state: AiPersonaSelectionState,
    draft: String,
    accent: Color,
    onSelect: (AiPersona?) -> Unit,
    onDismiss: (String) -> Unit,
    modifier: Modifier = Modifier,
) {
    val candidates = state.suggestions(draft)
    if (candidates.isEmpty()) return
    val question = stringResource(if (candidates.size == 1) R.string.ai_persona_suggest_one else R.string.ai_persona_suggest_many)
    Row(modifier.testTag("ai.persona.suggestion"), horizontalArrangement = Arrangement.spacedBy(6.dp),
        verticalAlignment = Alignment.CenterVertically) {
        SkydownIconLabelTooltip(question) {
            Icon(if (candidates.size == 1) Icons.Default.PersonSearch else Icons.Default.Groups,
                contentDescription = question, tint = accent, modifier = Modifier.size(22.dp))
        }
        Row(Modifier.weight(1f, fill = false).horizontalScroll(rememberScrollState()),
            horizontalArrangement = Arrangement.spacedBy(6.dp)) {
            candidates.forEach { persona -> AiPersonaChip(persona, false, accent, onClick = { onSelect(persona) }) }
        }
        val dismiss = stringResource(R.string.ai_persona_suggest_dismiss)
        SkydownIconLabelTooltip(dismiss) {
            IconButton(onClick = { onDismiss(draft) }) {
                Icon(Icons.Default.Close, contentDescription = dismiss, tint = MaterialTheme.colorScheme.skydownSecondaryText())
            }
        }
    }
}

/** Hauptchat: zeigt bei Bildwunsch die gewählte Person (Antippen entfernt sie) oder einen Namensvorschlag. */
@Composable
fun AiPersonaInlineBar(
    state: AiPersonaSelectionState,
    draft: String,
    onSelect: (AiPersona?) -> Unit,
    onDismissSuggestions: (String) -> Unit,
    modifier: Modifier = Modifier,
) {
    val accent = MaterialTheme.colorScheme.skydownAccentMystic()
    val selected = state.selected
    if (selected != null) {
        Row(modifier) { AiPersonaChip(selected, true, accent, onClick = { onSelect(null) }) }
    } else {
        AiPersonaSuggestionRow(state, draft, accent, onSelect, onDismissSuggestions, modifier)
    }
}
