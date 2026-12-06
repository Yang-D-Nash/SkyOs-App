package com.nash.skyos.ui.screen

import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.clickable
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.ChevronRight
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.Image
import androidx.compose.material.icons.filled.ImageNotSupported
import androidx.compose.material.icons.filled.MicExternalOn
import androidx.compose.material.icons.filled.PersonAddAlt
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.FilterChip
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Surface
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import com.nash.skyos.R
import com.nash.skyos.data.AiPersonaAction
import com.nash.skyos.data.AiPersonaAudience
import com.nash.skyos.data.AiPersonaDraft
import com.nash.skyos.data.AiPersonaMessages
import com.nash.skyos.data.AiPersonaRecord
import com.nash.skyos.data.AiPersonaReferenceKind
import com.nash.skyos.data.AiPersonaReferenceSlot
import com.nash.skyos.data.AiPersonaRole
import com.nash.skyos.data.AiPersonaStatus
import com.nash.skyos.data.ArtistPagesStore
import com.nash.skyos.ui.component.AiPersonaAvatar
import com.nash.skyos.ui.component.SkydownIconLabelTooltip
import com.nash.skyos.ui.component.SkydownPanelAppearance
import com.nash.skyos.ui.component.SkydownUiTokens
import com.nash.skyos.ui.component.skydownPanelSurface
import com.nash.skyos.ui.theme.skydownAccentMystic
import com.nash.skyos.ui.theme.skydownSecondaryText
import com.nash.skyos.ui.theme.skydownSuccess
import com.nash.skyos.ui.viewmodel.AiPersonaAdminViewModel

/** Owner: Einstieg in die Personen-Auswahl der Bild-KI (unter „KI-Laufzeit“). */
@Composable
internal fun SettingsAiPersonaEntryCard(modifier: Modifier = Modifier) {
    var open by rememberSaveable { mutableStateOf(false) }
    val accent = MaterialTheme.colorScheme.skydownAccentMystic()
    Row(
        modifier = modifier.fillMaxWidth().heightIn(min = 48.dp)
            .skydownPanelSurface(accent = accent, cornerRadius = SkydownUiTokens.compactRadius,
                appearance = SkydownPanelAppearance.Quiet)
            .clickable(role = Role.Button) { open = true }
            .padding(horizontal = 12.dp),
        horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Icon(Icons.Default.PersonAddAlt, contentDescription = null, tint = accent)
        Text(stringResource(R.string.settings_ai_persona_entry), style = MaterialTheme.typography.titleSmall,
            fontWeight = FontWeight.SemiBold, maxLines = 1, modifier = Modifier.weight(1f))
        Icon(Icons.Default.ChevronRight, contentDescription = null, tint = MaterialTheme.colorScheme.skydownSecondaryText())
    }
    if (open) AiPersonaAdminDialog(onDismiss = { open = false })
}

@Composable
private fun AiPersonaAdminDialog(onDismiss: () -> Unit, viewModel: AiPersonaAdminViewModel = viewModel()) {
    val state by viewModel.state.collectAsStateWithLifecycle()
    // null = Liste, "" = neue Person, sonst ID des Eintrags.
    var editing by rememberSaveable { mutableStateOf<String?>(null) }
    LaunchedEffect(Unit) { viewModel.reload() }
    Dialog(onDismissRequest = { if (editing != null) editing = null else onDismiss() },
        properties = DialogProperties(usePlatformDefaultWidth = false, decorFitsSystemWindows = false)) {
        Surface(Modifier.fillMaxSize()) {
            Column(Modifier.fillMaxSize().statusBarsPadding().navigationBarsPadding().imePadding()) {
                Row(Modifier.fillMaxWidth().padding(horizontal = 4.dp), verticalAlignment = Alignment.CenterVertically) {
                    val back = stringResource(R.string.common_close)
                    SkydownIconLabelTooltip(back) {
                        IconButton(onClick = { if (editing != null) editing = null else onDismiss() }) {
                            Icon(if (editing != null) Icons.AutoMirrored.Filled.ArrowBack else Icons.Default.Close, back)
                        }
                    }
                    Text(stringResource(R.string.settings_ai_persona_title), style = MaterialTheme.typography.titleMedium,
                        fontWeight = FontWeight.SemiBold, modifier = Modifier.weight(1f), maxLines = 1)
                    if (editing == null) {
                        val add = stringResource(R.string.settings_ai_persona_add)
                        SkydownIconLabelTooltip(add) {
                            IconButton(onClick = { editing = "" }) { Icon(Icons.Default.Add, add) }
                        }
                    }
                }
                state.errorMessage?.let {
                    Text(it, color = MaterialTheme.colorScheme.error, style = MaterialTheme.typography.bodySmall,
                        modifier = Modifier.padding(horizontal = 16.dp, vertical = 4.dp))
                }
                val current = editing
                if (current == null) {
                    AiPersonaList(state.visibleRecords, state.records.isEmpty() && !state.isLoading, state.showsArchived,
                        state.isSaving, onOpen = { editing = it }, onToggleArchived = viewModel::toggleArchived,
                        onSeed = { viewModel.perform(AiPersonaAction.SeedDrafts) })
                } else {
                    AiPersonaEditor(
                        record = state.record(current.ifEmpty { null }),
                        isSaving = state.isSaving,
                        onAction = { action, close -> viewModel.perform(action) { if (close) editing = null } },
                        onUpload = { resolver, uri, record, slot -> viewModel.upload(resolver, uri, record, slot) },
                    )
                }
            }
        }
    }
}

@Composable
private fun AiPersonaList(
    records: List<AiPersonaRecord>,
    isEmpty: Boolean,
    showsArchived: Boolean,
    isSaving: Boolean,
    onOpen: (String) -> Unit,
    onToggleArchived: (Boolean) -> Unit,
    onSeed: () -> Unit,
) {
    LazyColumn(Modifier.fillMaxSize(), contentPadding = androidx.compose.foundation.layout.PaddingValues(16.dp),
        verticalArrangement = Arrangement.spacedBy(8.dp)) {
        if (isEmpty) item {
            Text(stringResource(R.string.settings_ai_persona_empty), style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.skydownSecondaryText())
        }
        items(records, key = { it.id }) { record -> AiPersonaRow(record) { onOpen(record.id) } }
        item {
            Text(stringResource(R.string.settings_ai_persona_footer), style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.skydownSecondaryText(), modifier = Modifier.padding(top = 8.dp))
        }
        item {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Text(stringResource(R.string.settings_ai_persona_show_archived), modifier = Modifier.weight(1f))
                Switch(checked = showsArchived, onCheckedChange = onToggleArchived)
            }
        }
        item {
            OutlinedButton(onClick = onSeed, enabled = !isSaving) { Text(stringResource(R.string.settings_ai_persona_seed), maxLines = 1) }
            Text(stringResource(R.string.settings_ai_persona_seed_footer), style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.skydownSecondaryText())
        }
    }
}

@Composable
private fun AiPersonaRow(record: AiPersonaRecord, onClick: () -> Unit) {
    val accent = MaterialTheme.colorScheme.skydownAccentMystic()
    Row(Modifier.fillMaxWidth().heightIn(min = 56.dp).clickable(role = Role.Button, onClick = onClick),
        horizontalArrangement = Arrangement.spacedBy(12.dp), verticalAlignment = Alignment.CenterVertically) {
        AiPersonaAvatar(record.previewBytes, record.displayName, 40.dp, accent)
        Column(Modifier.weight(1f)) {
            Text(record.displayName, style = MaterialTheme.typography.bodyLarge, fontWeight = FontWeight.SemiBold, maxLines = 1)
            Text(
                if (record.archived) stringResource(R.string.settings_ai_persona_archived) else stringResource(record.status.titleRes),
                style = MaterialTheme.typography.bodySmall, maxLines = 1,
                color = when {
                    record.archived -> MaterialTheme.colorScheme.skydownSecondaryText()
                    record.status == AiPersonaStatus.Approved -> MaterialTheme.colorScheme.skydownSuccess()
                    record.status == AiPersonaStatus.Blocked -> MaterialTheme.colorScheme.error
                    else -> MaterialTheme.colorScheme.skydownSecondaryText()
                },
            )
        }
        if (record.artistId != null) {
            val label = stringResource(R.string.settings_ai_persona_has_artist)
            SkydownIconLabelTooltip(label) { Icon(Icons.Default.MicExternalOn, label, tint = MaterialTheme.colorScheme.skydownSecondaryText()) }
        }
        val refLabel = stringResource(if (record.hasReference) R.string.settings_ai_persona_has_reference else R.string.settings_ai_persona_no_reference)
        SkydownIconLabelTooltip(refLabel) {
            Icon(if (record.hasReference) Icons.Default.Image else Icons.Default.ImageNotSupported, refLabel,
                tint = if (record.hasReference) MaterialTheme.colorScheme.skydownSecondaryText() else MaterialTheme.colorScheme.error)
        }
    }
}

/** Bearbeiten oder Anlegen (record null). App-Profil, Projektcredit und Bildfreigabe stehen getrennt. */
@Composable
private fun AiPersonaEditor(
    record: AiPersonaRecord?,
    isSaving: Boolean,
    onAction: (AiPersonaAction, Boolean) -> Unit,
    onUpload: (android.content.ContentResolver, android.net.Uri, AiPersonaRecord, AiPersonaReferenceSlot) -> Unit,
) {
    val context = LocalContext.current
    // Gespeichert wird immer gegen die hier geladene Revision; ein neuer Stand lädt die Eingaben neu.
    var draft by remember(record?.id, record?.revision) { mutableStateOf(record?.let(AiPersonaDraft::from) ?: AiPersonaDraft()) }
    var aliasesText by remember(record?.id, record?.revision) { mutableStateOf(record?.aliases?.joinToString(", ") ?: "") }
    var confirmArchive by remember { mutableStateOf(false) }
    val pages by ArtistPagesStore.pages.collectAsStateWithLifecycle()
    val linkable = remember(pages) { pages.filter { !it.isPlaceholder }.sortedBy { it.artistName.lowercase() } }
    val parsedAliases = aliasesText.split(",").map { it.trim() }.filter { it.isNotEmpty() }
    val isDirty = record != null && draft.copy(aliases = parsedAliases) != AiPersonaDraft.from(record)
    var pickerSlot by remember { mutableStateOf(AiPersonaReferenceSlot.Front) }
    val picker = rememberLauncherForActivityResult(ActivityResultContracts.PickVisualMedia()) { uri ->
        if (uri != null && record != null) onUpload(context.contentResolver, uri, record, pickerSlot)
    }
    val pick: (AiPersonaReferenceSlot) -> Unit = { slot ->
        pickerSlot = slot
        picker.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly))
    }

    Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp)) {
        Section(stringResource(R.string.settings_ai_persona_section_name)) {
            OutlinedTextField(draft.displayName, { draft = draft.copy(displayName = it) }, Modifier.fillMaxWidth(),
                label = { Text(stringResource(R.string.settings_ai_persona_display_name)) }, singleLine = true)
            OutlinedTextField(aliasesText, { aliasesText = it }, Modifier.fillMaxWidth(),
                label = { Text(stringResource(R.string.settings_ai_persona_aliases)) }, singleLine = true)
        }
        Section(stringResource(R.string.settings_ai_persona_section_profile)) {
            var menu by remember { mutableStateOf(false) }
            val selectedPage = linkable.firstOrNull { it.slug == draft.artistId }
            Box {
                OutlinedButton(onClick = { menu = true }, modifier = Modifier.fillMaxWidth()) {
                    Text(selectedPage?.let { "${it.artistName} · ${it.brand.displayTitle}" }
                        ?: draft.artistId ?: stringResource(R.string.settings_ai_persona_no_artist), maxLines = 1)
                }
                DropdownMenu(expanded = menu, onDismissRequest = { menu = false }) {
                    DropdownMenuItem(text = { Text(stringResource(R.string.settings_ai_persona_no_artist)) },
                        onClick = { draft = draft.copy(artistId = null); menu = false })
                    linkable.forEach { page ->
                        DropdownMenuItem(text = { Text("${page.artistName} · ${page.brand.displayTitle}", maxLines = 1) },
                            onClick = { draft = draft.copy(artistId = page.slug); menu = false })
                    }
                }
            }
            Hint(if (record == null) stringResource(R.string.settings_ai_persona_id_hint_new)
                 else stringResource(R.string.settings_ai_persona_id_hint, record.id))
        }
        Section(stringResource(R.string.settings_ai_persona_section_credit)) {
            ChipRow(AiPersonaRole.entries, draft.role, { stringResource(it.titleRes) }) { draft = draft.copy(role = it) }
            OutlinedTextField(draft.creditNote, { draft = draft.copy(creditNote = it) }, Modifier.fillMaxWidth(),
                label = { Text(stringResource(R.string.settings_ai_persona_credit_note)) }, singleLine = true)
        }
        Section(stringResource(R.string.settings_ai_persona_section_approval)) {
            ChipRow(AiPersonaReferenceKind.entries, draft.referenceKind, { stringResource(it.titleRes) }) { draft = draft.copy(referenceKind = it) }
            ChipRow(AiPersonaAudience.entries, draft.audience, { stringResource(it.titleRes) }) { draft = draft.copy(audience = it) }
            if (record == null) {
                Hint(stringResource(R.string.settings_ai_persona_save_first))
            } else {
                Row(horizontalArrangement = Arrangement.spacedBy(12.dp), verticalAlignment = Alignment.CenterVertically) {
                    AiPersonaAvatar(record.previewBytes, record.displayName, 56.dp, MaterialTheme.colorScheme.skydownAccentMystic())
                    Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
                        Text(stringResource(R.string.settings_ai_persona_slot_front), style = MaterialTheme.typography.bodyMedium,
                            fontWeight = FontWeight.SemiBold)
                        OutlinedButton(onClick = { pick(AiPersonaReferenceSlot.Front) },
                            enabled = !isSaving && !record.archived && !isDirty) {
                            Text(stringResource(if (record.hasReference) R.string.settings_ai_persona_replace_photo else R.string.settings_ai_persona_pick_photo), maxLines = 1)
                        }
                        if (record.hasReference) TextButton(
                            onClick = { onAction(AiPersonaAction.ClearReference(record.id, record.revision, AiPersonaReferenceSlot.Front), false) },
                            enabled = !isSaving && !isDirty,
                        ) { Text(stringResource(R.string.settings_ai_persona_remove_photo), color = MaterialTheme.colorScheme.error, maxLines = 1) }
                    }
                }
                Text(stringResource(R.string.settings_ai_persona_status_value, stringResource(record.status.titleRes)),
                    style = MaterialTheme.typography.bodyMedium)
                record.approvalBlocker?.takeIf { !record.archived }?.let {
                    Text(stringResource(AiPersonaMessages.resource(it)), style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.error)
                }
                Row(Modifier.horizontalScroll(rememberScrollState()), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    AiPersonaStatus.entries.filter { it != record.status }.forEach { status ->
                        OutlinedButton(
                            onClick = { onAction(AiPersonaAction.SetStatus(record.id, record.revision, status), false) },
                            enabled = !isSaving && !record.archived && !isDirty &&
                                !(status == AiPersonaStatus.Approved && record.approvalBlocker != null),
                        ) { Text(stringResource(status.titleRes), maxLines = 1) }
                    }
                }
                if (isDirty) Hint(stringResource(R.string.settings_ai_persona_save_before_status))
                Hint(stringResource(R.string.settings_ai_persona_reference_footer))
            }
        }
        if (record != null) {
            Section(stringResource(R.string.settings_ai_persona_section_photos)) {
                AiPersonaReferenceSlot.entries.filter { it != AiPersonaReferenceSlot.Front }.forEach { slot ->
                    val isSet = slot in record.referenceSlots
                    Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp),
                        verticalAlignment = Alignment.CenterVertically) {
                        Text((if (isSet) "✓ " else "○ ") + stringResource(slot.titleRes), modifier = Modifier.weight(1f),
                            maxLines = 1, style = MaterialTheme.typography.bodyMedium)
                        OutlinedButton(onClick = { pick(slot) },
                            enabled = !isSaving && !record.archived && !isDirty && record.hasReference) {
                            Text(stringResource(if (isSet) R.string.settings_ai_persona_replace_photo else R.string.settings_ai_persona_pick_photo), maxLines = 1)
                        }
                        if (isSet) TextButton(
                            onClick = { onAction(AiPersonaAction.ClearReference(record.id, record.revision, slot), false) },
                            enabled = !isSaving && !isDirty,
                        ) { Text(stringResource(R.string.settings_ai_persona_remove_photo), color = MaterialTheme.colorScheme.error, maxLines = 1) }
                    }
                }
                Hint(stringResource(R.string.settings_ai_persona_photos_footer))
            }
        }
        Section(stringResource(R.string.settings_ai_persona_section_traits)) {
            OutlinedTextField(draft.traits, { draft = draft.copy(traits = it.take(300)) }, Modifier.fillMaxWidth(),
                label = { Text(stringResource(R.string.settings_ai_persona_traits)) }, minLines = 2, maxLines = 4)
            Hint(stringResource(R.string.settings_ai_persona_traits_footer))
        }
        Section(stringResource(R.string.settings_ai_persona_section_note)) {
            OutlinedTextField(draft.ownerNote, { draft = draft.copy(ownerNote = it) }, Modifier.fillMaxWidth(),
                label = { Text(stringResource(R.string.settings_ai_persona_owner_note)) }, minLines = 2, maxLines = 5)
        }
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            androidx.compose.material3.Button(
                onClick = { onAction(AiPersonaAction.Upsert(draft.copy(aliases = parsedAliases)), record == null) },
                enabled = draft.displayName.isNotBlank() && !isSaving,
            ) { Text(stringResource(R.string.common_save), maxLines = 1) }
            if (record != null && !record.archived) {
                TextButton(onClick = { confirmArchive = true }, enabled = !isSaving) {
                    Text(stringResource(R.string.settings_ai_persona_archive), color = MaterialTheme.colorScheme.error, maxLines = 1)
                }
            }
        }
        Spacer(Modifier.size(24.dp))
    }
    if (confirmArchive && record != null) {
        AlertDialog(
            onDismissRequest = { confirmArchive = false },
            text = { Text(stringResource(R.string.settings_ai_persona_archive_confirm)) },
            confirmButton = {
                TextButton(onClick = {
                    confirmArchive = false
                    onAction(AiPersonaAction.Archive(record.id, record.revision), true)
                }) { Text(stringResource(R.string.settings_ai_persona_archive), color = MaterialTheme.colorScheme.error) }
            },
            dismissButton = { TextButton(onClick = { confirmArchive = false }) { Text(stringResource(R.string.common_cancel)) } },
        )
    }
}

@Composable
private fun Section(title: String, content: @Composable () -> Unit) {
    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
        Text(title, style = MaterialTheme.typography.labelLarge, fontWeight = FontWeight.Bold,
            color = MaterialTheme.colorScheme.skydownAccentMystic())
        content()
    }
}

@Composable
private fun Hint(text: String) {
    Text(text, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.skydownSecondaryText())
}

@Composable
private fun <T> ChipRow(values: List<T>, selected: T, label: @Composable (T) -> String, onSelect: (T) -> Unit) {
    Row(Modifier.horizontalScroll(rememberScrollState()), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
        values.forEach { value ->
            FilterChip(selected = value == selected, onClick = { onSelect(value) }, label = { Text(label(value), maxLines = 1) })
        }
    }
}
