package com.nash.skyos.ui.screen

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.only
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.input.KeyboardCapitalization
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.runtime.saveable.Saver
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import androidx.compose.ui.res.stringResource
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.nash.skyos.R
import com.nash.skyos.util.rethrowCancellation
import com.nash.skyos.data.AppContainer
import com.nash.skyos.data.ProjectInquiryDraft
import com.nash.skyos.data.ProjectInquiryDraftStore
import com.nash.skyos.data.ProjectInquiryService
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import kotlinx.serialization.encodeToString
import kotlinx.serialization.json.Json

/** Local-only preparation. No transport, coordinator or send action. */
@Composable
fun ProjectInquiryDraftDialog(onDismiss: () -> Unit) {
    val context = LocalContext.current.applicationContext
    val currentUser by AppContainer.currentUser.collectAsStateWithLifecycle()
    val ownerUid by rememberSaveable { mutableStateOf<String?>(currentUser?.id) }
    val store = remember(context) { ProjectInquiryDraftStore(context) }
    val draftSaver = remember {
        Saver<ProjectInquiryDraft, String>(
            save = { Json.encodeToString(it) },
            restore = { Json.decodeFromString<ProjectInquiryDraft>(it) },
        )
    }
    var draft by rememberSaveable(stateSaver = draftSaver) { mutableStateOf(ProjectInquiryDraft()) }
    var baseline by rememberSaveable { mutableStateOf<String?>(null) }
    var loaded by rememberSaveable { mutableStateOf(false) }
    var locked by rememberSaveable { mutableStateOf(false) }
    var hasReceipt by rememberSaveable { mutableStateOf(false) }
    var failed by rememberSaveable { mutableStateOf(false) }
    var saved by rememberSaveable { mutableStateOf(false) }
    var confirmClose by rememberSaveable { mutableStateOf(false) }
    var confirmDelete by rememberSaveable { mutableStateOf(false) }
    var hasStoredDraft by rememberSaveable { mutableStateOf(false) }
    var busy by remember { mutableStateOf(false) }
    var serviceMenu by remember { mutableStateOf(false) }
    val scope = rememberCoroutineScope()
    val changed = loaded && baseline != Json.encodeToString(draft)
    val withinLimits = listOf(draft.description to 2500, draft.scope to 500,
        draft.preferredTiming to 160, draft.budgetNote to 160, draft.name to 120, draft.email to 254)
        .all { (text, max) -> text.trim().length <= max }
    val close = { if (!busy) { if (changed) confirmClose = true else onDismiss() } }

    LaunchedEffect(currentUser?.id) {
        if (currentUser?.id != ownerUid) onDismiss()
    }
    LaunchedEffect(Unit) {
        if (!loaded) {
            try {
                val stored = withContext(Dispatchers.IO) { store.load(ownerUid) }
                if (AppContainer.currentUser.value?.id != ownerUid) return@LaunchedEffect
                if (stored != null) {
                    draft = stored.draft
                    locked = stored.frozen
                    hasReceipt = stored.receipt != null
                    hasStoredDraft = true
                }
                baseline = Json.encodeToString(draft)
                loaded = true
            } catch (error: CancellationException) { rethrowCancellation(error) }
            catch (_: Exception) { failed = true }
        }
    }
    if (currentUser?.id != ownerUid) return

    Dialog(onDismissRequest = close, properties = DialogProperties(usePlatformDefaultWidth = false)) {
        Surface(modifier = Modifier.fillMaxSize(), color = MaterialTheme.colorScheme.background) {
            Column(Modifier.safeDrawingPadding().imePadding().padding(horizontal = 20.dp)) {
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.End) {
                    TextButton(onClick = close, enabled = !busy) { Text(stringResource(R.string.project_draft_close)) }
                }
                Column(
                    Modifier.weight(1f).verticalScroll(rememberScrollState()),
                    verticalArrangement = Arrangement.spacedBy(16.dp),
                ) {
                    Text(stringResource(R.string.project_draft_title), style = MaterialTheme.typography.headlineSmall)
                    Text(stringResource(R.string.project_draft_notice), style = MaterialTheme.typography.bodyMedium)
                    if (failed) Text(stringResource(R.string.project_draft_error), color = MaterialTheme.colorScheme.error)
                    if (locked) Text(stringResource(if (hasReceipt) R.string.project_draft_received else R.string.project_draft_pending))
                    Box {
                        OutlinedButton(onClick = { serviceMenu = true }, enabled = loaded && !locked && !busy,
                            modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp)) {
                            Text(stringResource(projectServiceTitle(draft.service)))
                        }
                        DropdownMenu(expanded = serviceMenu, onDismissRequest = { serviceMenu = false }) {
                            ProjectInquiryService.entries.forEach { service ->
                                DropdownMenuItem(text = { Text(stringResource(projectServiceTitle(service))) }, onClick = {
                                    draft = draft.copy(service = service)
                                    serviceMenu = false
                                })
                            }
                        }
                    }
                    val editable = loaded && !locked && !busy
                    ProjectDraftField(R.string.project_draft_description, draft.description, editable, 4) { draft = draft.copy(description = it) }
                    ProjectDraftField(R.string.project_draft_scope, draft.scope, editable) { draft = draft.copy(scope = it) }
                    ProjectDraftField(R.string.project_draft_timing, draft.preferredTiming, editable) { draft = draft.copy(preferredTiming = it) }
                    ProjectDraftField(R.string.project_draft_budget, draft.budgetNote, editable) { draft = draft.copy(budgetNote = it) }
                    ProjectDraftField(R.string.project_draft_name, draft.name, editable) { draft = draft.copy(name = it) }
                    ProjectDraftField(R.string.project_draft_email, draft.email, editable) { draft = draft.copy(email = it) }
                    Text(stringResource(R.string.project_draft_limits), style = MaterialTheme.typography.bodySmall)
                    if (!withinLimits) Text(stringResource(R.string.project_draft_too_long), color = MaterialTheme.colorScheme.error)
                    com.nash.skyos.ui.component.BrandActionButton(
                        text = stringResource(R.string.project_draft_save),
                        accent = MaterialTheme.colorScheme.primary, isLoading = busy, maxLines = 1,
                        modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp).testTag("project.draft.save"),
                        enabled = editable && changed && withinLimits,
                        onClick = {
                            busy = true
                            val snapshot = draft
                            scope.launch {
                                try {
                                    check(AppContainer.currentUser.value?.id == ownerUid)
                                    withContext(Dispatchers.IO) { store.saveEditing(snapshot, ownerUid) }
                                    if (AppContainer.currentUser.value?.id == ownerUid) {
                                        baseline = Json.encodeToString(snapshot)
                                        failed = false
                                        saved = true
                                        hasStoredDraft = true
                                    }
                                } catch (error: CancellationException) { rethrowCancellation(error) }
                                catch (_: Exception) { failed = true; saved = false }
                                finally { busy = false }
                            }
                        },
                    )
                    if (saved && !changed) Text(stringResource(R.string.project_draft_saved))
                    if (hasStoredDraft && !locked) TextButton(
                        enabled = editable,
                        onClick = { confirmDelete = true },
                        modifier = Modifier.heightIn(min = 48.dp).testTag("project.draft.delete"),
                    ) { Text(stringResource(R.string.project_draft_delete), color = MaterialTheme.colorScheme.error) }
                    Spacer(Modifier.height(16.dp))
                }
            }
        }
    }
    if (confirmClose) AlertDialog(
        onDismissRequest = { confirmClose = false },
        title = { Text(stringResource(R.string.project_draft_discard)) },
        confirmButton = { TextButton(onClick = onDismiss) { Text(stringResource(R.string.project_draft_discard_action)) } },
        dismissButton = { TextButton(onClick = { confirmClose = false }) { Text(stringResource(R.string.project_draft_keep)) } },
    )
    if (confirmDelete) AlertDialog(
        onDismissRequest = { confirmDelete = false },
        title = { Text(stringResource(R.string.project_draft_delete_confirm)) },
        confirmButton = {
            TextButton(onClick = {
                confirmDelete = false
                busy = true
                scope.launch {
                    try {
                        check(AppContainer.currentUser.value?.id == ownerUid && !locked)
                        withContext(Dispatchers.IO) { store.clearResolvedOrEditing(ownerUid) }
                        if (AppContainer.currentUser.value?.id == ownerUid) {
                            draft = ProjectInquiryDraft()
                            baseline = Json.encodeToString(draft)
                            hasStoredDraft = false
                            saved = false
                            failed = false
                        }
                    } catch (error: CancellationException) { rethrowCancellation(error) }
                    catch (_: Exception) { failed = true }
                    finally { busy = false }
                }
            }) { Text(stringResource(R.string.project_draft_delete)) }
        },
        dismissButton = { TextButton(onClick = { confirmDelete = false }) { Text(stringResource(R.string.project_draft_keep)) } },
    )
}

@Composable
private fun ProjectDraftField(label: Int, value: String, enabled: Boolean, minLines: Int = 1, onChange: (String) -> Unit) {
    val maxLength = when (label) {
        R.string.project_draft_description -> 2500
        R.string.project_draft_scope -> 500
        R.string.project_draft_name -> 120
        R.string.project_draft_email -> 254
        else -> 160
    }
    val fieldId = when (label) {
        R.string.project_draft_description -> "description"
        R.string.project_draft_scope -> "scope"
        R.string.project_draft_name -> "name"
        R.string.project_draft_email -> "email"
        R.string.project_draft_timing -> "timing"
        else -> "budget"
    }
    val count = value.trim().length
    val email = label == R.string.project_draft_email
    OutlinedTextField(value = value, onValueChange = onChange, label = { Text(stringResource(label)) },
        enabled = enabled, minLines = minLines,
        isError = count > maxLength,
        keyboardOptions = KeyboardOptions(
            keyboardType = if (email) KeyboardType.Email else KeyboardType.Text,
            capitalization = if (email) KeyboardCapitalization.None else KeyboardCapitalization.Sentences,
            autoCorrectEnabled = !email,
        ),
        supportingText = {
            Column {
                Text(stringResource(R.string.project_draft_field_count, count, maxLength))
                if (count > maxLength) Text(stringResource(R.string.project_draft_field_too_long))
            }
        },
        modifier = Modifier.fillMaxWidth().testTag("project.draft.field.$fieldId"))
}

private fun projectServiceTitle(service: ProjectInquiryService): Int = when (service) {
    ProjectInquiryService.Video -> R.string.project_draft_service_video
    ProjectInquiryService.Recording -> R.string.project_draft_service_recording
    ProjectInquiryService.Mixing -> R.string.project_draft_service_mixing
    ProjectInquiryService.Mastering -> R.string.project_draft_service_mastering
    ProjectInquiryService.AppDevelopment -> R.string.project_draft_service_app
    ProjectInquiryService.AiProject -> R.string.project_draft_service_ai
    ProjectInquiryService.Undecided -> R.string.project_draft_service_undecided
}
