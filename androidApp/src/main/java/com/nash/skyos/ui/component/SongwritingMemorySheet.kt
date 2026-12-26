package com.nash.skyos.ui.component

import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.outlined.Delete
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.FilterChip
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import com.nash.skyos.data.CoWriterLibraryEntry
import com.nash.skyos.data.CoWriterLibraryKind
import com.nash.skyos.data.CoWriterStyleProfile
import com.nash.skyos.ui.viewmodel.SongwritingMemoryViewModel
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R

private sealed interface MemoryScreen {
    data object List : MemoryScreen
    data class Entry(val entry: CoWriterLibraryEntry?) : MemoryScreen
    data object Profile : MemoryScreen
}

/**
 * „Dein Gedächtnis“ (Owner 04.12.2026): Stil-Profil (ansehen, bearbeiten, löschen) und Bibliothek (eigene Texte, Ideen,
 * Notizen) an einem Ort. Nur Text wird gespeichert. iOS: SongwritingMemoryView.
 */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun SongwritingMemorySheet(
    onClose: () -> Unit,
    onProfileChange: (CoWriterStyleProfile?) -> Unit,
    model: SongwritingMemoryViewModel = viewModel(),
) {
    val state by model.state.collectAsStateWithLifecycle()
    var screen by remember { mutableStateOf<MemoryScreen>(MemoryScreen.List) }
    var query by remember { mutableStateOf("") }
    var confirmClearLibrary by remember { mutableStateOf(false) }
    var confirmClearProfile by remember { mutableStateOf(false) }
    LaunchedEffect(Unit) { model.bindAccount() }
    LaunchedEffect(state.profile) { onProfileChange(state.profile) }

    ModalBottomSheet(onDismissRequest = onClose, sheetState = rememberSkydownSheetState(skipPartiallyExpanded = true),
        shape = skydownPremiumSheetShape(), containerColor = skydownPremiumSheetContainerColor(),
        dragHandle = { SkydownPremiumSheetDragHandle() }) {
        Column(Modifier.fillMaxWidth().fillMaxHeight(0.94f).imePadding().verticalScroll(rememberScrollState())
            .padding(horizontal = 20.dp).padding(bottom = 32.dp).testTag("ai.cowriter.memory"),
            verticalArrangement = Arrangement.spacedBy(14.dp)) {
            when (val current = screen) {
                MemoryScreen.List -> MemoryList(state = state, query = query, onQuery = { query = it },
                    onAdd = { screen = MemoryScreen.Entry(null) }, onOpen = { screen = MemoryScreen.Entry(it) },
                    onDelete = model::delete, onEditProfile = { screen = MemoryScreen.Profile },
                    onClearProfile = { confirmClearProfile = true }, onClearLibrary = { confirmClearLibrary = true },
                    onClose = onClose)
                is MemoryScreen.Entry -> EntryEditor(current.entry, isSaving = state.isSaving, error = state.error,
                    onBack = { model.dismissError(); screen = MemoryScreen.List }) { kind, title, text, tags ->
                    model.save(current.entry, kind, title, text, tags) { screen = MemoryScreen.List }
                }
                MemoryScreen.Profile -> ProfileEditor(state.profile?.text.orEmpty(), isSaving = state.isSaving, error = state.error,
                    onBack = { model.dismissError(); screen = MemoryScreen.List }) { text ->
                    model.saveProfile(text) { screen = MemoryScreen.List }
                }
            }
        }
    }
    if (confirmClearLibrary) AlertDialog(onDismissRequest = { confirmClearLibrary = false },
        title = { Text(stringResource(R.string.songwriting_memory_sheet_delete_entire_library)) },
        text = { Text(stringResource(R.string.songwriting_memory_sheet_all_entries_will_be)) },
        confirmButton = { TextButton(onClick = { confirmClearLibrary = false; model.clearLibrary() }) {
            Text(stringResource(R.string.songwriting_memory_sheet_delete_all), color = MaterialTheme.colorScheme.error) } },
        dismissButton = { TextButton(onClick = { confirmClearLibrary = false }) { Text(stringResource(R.string.video_action_cancel)) } })
    if (confirmClearProfile) AlertDialog(onDismissRequest = { confirmClearProfile = false },
        title = { Text(stringResource(R.string.songwriting_memory_sheet_delete_style_profile)) },
        text = { Text(stringResource(R.string.songwriting_memory_sheet_the_co_writer_will)) },
        confirmButton = { TextButton(onClick = { confirmClearProfile = false; model.clearProfile() }) {
            Text(stringResource(R.string.common_delete), color = MaterialTheme.colorScheme.error) } },
        dismissButton = { TextButton(onClick = { confirmClearProfile = false }) { Text(stringResource(R.string.video_action_cancel)) } })
}

@Composable
private fun MemoryList(
    state: com.nash.skyos.ui.viewmodel.SongwritingMemoryUiState,
    query: String,
    onQuery: (String) -> Unit,
    onAdd: () -> Unit,
    onOpen: (CoWriterLibraryEntry) -> Unit,
    onDelete: (CoWriterLibraryEntry) -> Unit,
    onEditProfile: () -> Unit,
    onClearProfile: () -> Unit,
    onClearLibrary: () -> Unit,
    onClose: () -> Unit,
) {
    val secondary = MaterialTheme.colorScheme.onSurfaceVariant
    Row(verticalAlignment = Alignment.CenterVertically) {
        Text(stringResource(R.string.songwriting_memory_sheet_your_memory), style = MaterialTheme.typography.titleLarge, modifier = Modifier.weight(1f))
        IconButton(onClick = onAdd, enabled = !state.isFull && !state.isSaving) { Icon(Icons.Default.Add, stringResource(R.string.ai_songwriting_memory_add_entry)) }
        IconButton(onClick = onClose) { Icon(Icons.Default.Close, stringResource(R.string.common_close)) }
    }
    Text("Der Co-Writer nutzt dein Stil-Profil und sucht pro Anfrage bis zu 6 passende Einträge aus deiner Bibliothek heraus. " +
        "Nur Text wird gespeichert, keine Fotos oder Aufnahmen.", style = MaterialTheme.typography.bodySmall, color = secondary)

    Text(stringResource(R.string.songwriting_memory_sheet_style_profile), style = MaterialTheme.typography.titleSmall)
    val profile = state.profile
    if (profile != null) {
        Text(profile.text, style = MaterialTheme.typography.bodyMedium, maxLines = 8, overflow = TextOverflow.Ellipsis)
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            TextButton(onClick = onEditProfile) { Text(stringResource(R.string.common_edit), maxLines = 1) }
            TextButton(onClick = onClearProfile) { Text(stringResource(R.string.songwriting_memory_sheet_delete_profile), color = MaterialTheme.colorScheme.error, maxLines = 1) }
        }
    } else Text(stringResource(R.string.songwriting_memory_sheet_no_style_learned_yet),
        style = MaterialTheme.typography.bodySmall, color = secondary)
    HorizontalDivider()

    Row(verticalAlignment = Alignment.CenterVertically) {
        Text(stringResource(R.string.songwriting_memory_sheet_library), style = MaterialTheme.typography.titleSmall, modifier = Modifier.weight(1f))
        Text(state.countLabel, style = MaterialTheme.typography.labelMedium, color = secondary, maxLines = 1)
    }
    SkydownPremiumTextField(value = query, onValueChange = onQuery, label = "Bibliothek durchsuchen", modifier = Modifier.fillMaxWidth())
    if (state.isLoading && state.entries.isEmpty()) CircularProgressIndicator()
    if (state.entries.isEmpty() && !state.isLoading) Text("Noch leer. Sichere Ergebnisse mit „In meine Bibliothek“ oder füge " +
        "eigene Texte, Ideen und Notizen über + hinzu.", style = MaterialTheme.typography.bodySmall, color = secondary)
    val needle = query.trim().lowercase()
    state.entries.filter { needle.isEmpty() || it.title.lowercase().contains(needle) || it.text.lowercase().contains(needle) ||
        it.tags.any { tag -> tag.contains(needle) } }.forEach { entry ->
        Row(Modifier.fillMaxWidth().heightIn(min = 48.dp).clickable { onOpen(entry) }, verticalAlignment = Alignment.CenterVertically) {
            Column(Modifier.weight(1f)) {
                Text(entry.title.ifEmpty { entry.kind.title }, style = MaterialTheme.typography.bodyLarge, fontWeight = FontWeight.SemiBold,
                    maxLines = 1, overflow = TextOverflow.Ellipsis)
                Text("${entry.kind.title} · ${entry.text}", style = MaterialTheme.typography.bodySmall, color = secondary,
                    maxLines = 2, overflow = TextOverflow.Ellipsis)
            }
            IconButton(onClick = { onDelete(entry) }, enabled = !state.isSaving) { Icon(Icons.Outlined.Delete, stringResource(R.string.common_delete)) }
        }
    }
    if (state.isFull) Text(stringResource(R.string.songwriting_memory_sheet_your_library_is_full),
        style = MaterialTheme.typography.bodySmall, color = secondary)
    if (state.entries.isNotEmpty()) TextButton(onClick = onClearLibrary, enabled = !state.isSaving) {
        Text(stringResource(R.string.songwriting_memory_sheet_delete_entire_library_2), color = MaterialTheme.colorScheme.error, maxLines = 1)
    }
    state.error?.let { Text(it, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.error) }
}

@OptIn(ExperimentalLayoutApi::class)
@Composable
private fun EntryEditor(
    existing: CoWriterLibraryEntry?,
    isSaving: Boolean,
    error: String?,
    onBack: () -> Unit,
    onSave: (CoWriterLibraryKind, String, String, List<String>) -> Unit,
) {
    var kind by remember { mutableStateOf(existing?.kind ?: CoWriterLibraryKind.Text) }
    var title by remember { mutableStateOf(existing?.title.orEmpty()) }
    var text by remember { mutableStateOf(existing?.text.orEmpty()) }
    var tags by remember { mutableStateOf(existing?.tags?.joinToString(", ").orEmpty()) }
    EditorHeader(if (existing == null) "Neuer Eintrag" else "Eintrag", isSaving, canSave = text.isNotBlank(), onBack) {
        onSave(kind, title, text, tags.split(",").map { it.trim() }.filter { it.isNotEmpty() }.take(8))
    }
    FlowRow(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
        CoWriterLibraryKind.entries.forEach { option ->
            FilterChip(selected = option == kind, onClick = { kind = option }, label = { Text(option.title, maxLines = 1) })
        }
    }
    SkydownPremiumTextField(value = title, onValueChange = { title = it.take(CoWriterLibraryEntry.TITLE_MAX) },
        label = stringResource(R.string.ai_songwriting_memory_title_optional), modifier = Modifier.fillMaxWidth())
    SkydownPremiumTextField(value = text, onValueChange = { text = it.take(CoWriterLibraryEntry.TEXT_MAX) },
        label = stringResource(R.string.ai_songwriting_memory_your_text_idea_or), singleLine = false, minLines = 6, maxLines = 16,
        supportingText = "${text.length}/${CoWriterLibraryEntry.TEXT_MAX}", modifier = Modifier.fillMaxWidth())
    SkydownPremiumTextField(value = tags, onValueChange = { tags = it }, label = stringResource(R.string.ai_songwriting_memory_tags_separated_by_commas),
        supportingText = stringResource(R.string.ai_songwriting_memory_tags_help_the_co), modifier = Modifier.fillMaxWidth())
    error?.let { Text(it, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.error) }
}

@Composable
private fun ProfileEditor(initial: String, isSaving: Boolean, error: String?, onBack: () -> Unit, onSave: (String) -> Unit) {
    var text by remember { mutableStateOf(initial) }
    EditorHeader("Stil-Profil", isSaving, canSave = text.isNotBlank(), onBack) { onSave(text) }
    SkydownPremiumTextField(value = text, onValueChange = { text = it.take(4000) }, label = stringResource(R.string.songwriting_memory_sheet_style_profile), singleLine = false,
        minLines = 8, maxLines = 24, modifier = Modifier.fillMaxWidth(),
        supportingText = "Korrigiere, was nicht stimmt. Eine neue Stil-Analyse ergänzt dieses Profil, statt es zu ersetzen.")
    error?.let { Text(it, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.error) }
}

@Composable
private fun EditorHeader(title: String, isSaving: Boolean, canSave: Boolean, onBack: () -> Unit, onSave: () -> Unit) {
    Row(verticalAlignment = Alignment.CenterVertically) {
        IconButton(onClick = onBack) { Icon(Icons.AutoMirrored.Filled.ArrowBack, stringResource(R.string.common_back)) }
        Text(title, style = MaterialTheme.typography.titleMedium, maxLines = 1, overflow = TextOverflow.Ellipsis,
            modifier = Modifier.weight(1f))
        if (isSaving) CircularProgressIndicator() else Button(onClick = onSave, enabled = canSave) { Text(stringResource(R.string.ai_workspace_save), maxLines = 1) }
    }
}
