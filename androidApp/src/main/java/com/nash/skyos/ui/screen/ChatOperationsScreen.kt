package com.nash.skyos.ui.screen

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.MaterialTheme
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.platform.LocalSoftwareKeyboardController
import androidx.compose.ui.text.input.KeyboardType
import com.nash.skyos.ui.component.BrandActionButton
import com.nash.skyos.ui.component.SkydownPremiumTextField
import com.nash.skyos.ui.component.SkydownWorkspaceHeader
import com.nash.skyos.ui.component.SkydownAtmosphereWorld
import com.nash.skyos.ui.component.skydownAtmosphereBackground
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.nash.skyos.ui.viewmodel.ChatAdministrationViewModel
import com.nash.skyos.ui.component.SkydownPremiumStatePanel
import com.nash.skyos.ui.component.SkydownFeedbackTone
import com.nash.skyos.model.chat.ChatDraftEligibility
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R

@Composable
fun ChatOperationsScreen(model: ChatAdministrationViewModel, onClose: () -> Unit) {
    val state by model.state.collectAsStateWithLifecycle()
    val focus = LocalFocusManager.current
    val keyboard = LocalSoftwareKeyboardController.current
    fun endEditing() { focus.clearFocus(force = true); keyboard?.hide() }
    var values by remember { mutableStateOf<Map<String, String>>(emptyMap()) }
    var note by remember { mutableStateOf("") }
    var pause by remember { mutableStateOf(false) }
    var confirmation by remember { mutableStateOf<String?>(null) }
    var confirmedValues by remember { mutableStateOf<Map<String, String>>(emptyMap()) }
    LaunchedEffect(state.accessRevision) {
        if (state.accessRevision > 0) { values = emptyMap(); note = ""; pause = false; confirmation = null; confirmedValues = emptyMap() }
    }
    val fields = listOf("dailyActions" to "Appweit: Aktionen pro Tag", "dailySendAttempts" to "Appweit: Sendeversuche pro Tag",
        "perUserDailyActions" to "Pro Konto: Aktionen pro Tag", "perUserDailySendAttempts" to "Pro Konto: Sendeversuche pro Tag")
    fun reload() { endEditing(); confirmation = null; model.operations { values = it.policy.mapValues { row -> row.value.toString() } } }
    LaunchedEffect(model) { reload() }
    val parsed = values.mapValues { it.value.toLongOrNull() }
    val valid = fields.all { (parsed[it.first] ?: 0) > 0 } && ChatDraftEligibility.operationReason(note, state.busy)
    Column(Modifier.fillMaxSize().skydownAtmosphereBackground(world = SkydownAtmosphereWorld.Administration)
        .safeDrawingPadding().imePadding().verticalScroll(rememberScrollState()).padding(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
        Row {
            Text(stringResource(R.string.chat_operations_chat_operations), style = MaterialTheme.typography.titleLarge, modifier = Modifier.weight(1f))
            TextButton(onClick = onClose) { Text(stringResource(R.string.video_cd_back)) }
        }
        SkydownWorkspaceHeader(section = "Owner · Chatbetrieb", title = "Freigabe & Tagesgrenzen",
            message = "Serverstand prüfen → Änderung begründen → ausdrücklich bestätigen. Aktionsgrenzen sind keine Kostenabrechnung.")
        state.error?.let { SkydownPremiumStatePanel(title = "Aktion nicht bestätigt",
            body = it + "\n\nLade den Serverstand, bevor du eine Änderung wiederholst.", tone = SkydownFeedbackTone.Error) }
        if (state.busy) SkydownPremiumStatePanel(title = "Chatbetrieb wird abgeglichen",
            body = "Bitte nicht mehrfach speichern oder pausieren. Noch ist kein neuer Abschluss bestätigt.", loading = true)
        state.operations?.let { snapshot ->
            Text("Chatfreigabe: ${if (snapshot.enabled) "Aktiviert" else "Pausiert / nicht freigegeben"}")
            Text(stringResource(R.string.chat_operations_status_moderation,
                stringResource(if (snapshot.moderationReady) R.string.common_yes else R.string.common_no)))
            Text(stringResource(R.string.chat_operations_status_deletion,
                stringResource(if (snapshot.deletionReady) R.string.common_yes else R.string.common_no)))
            if (snapshot.lockdown) Text(stringResource(R.string.chat_operations_global_write_lock_active))
            Text(stringResource(R.string.chat_operations_usage_utc, snapshot.day), style = MaterialTheme.typography.titleMedium)
            Text(stringResource(R.string.chat_operations_status_allowed_actions,
                snapshot.actions?.toString() ?: stringResource(R.string.chat_operations_status_unknown)))
            Text(stringResource(R.string.chat_operations_status_send_attempts,
                snapshot.sendAttempts?.toString() ?: stringResource(R.string.chat_operations_status_unknown)))
            Text(stringResource(R.string.chat_operations_action_counts_not_a), style = MaterialTheme.typography.bodySmall)
            if (values != snapshot.policy.mapValues { it.value.toString() } || note.isNotEmpty()) {
                SkydownPremiumStatePanel(title = "Lokaler Entwurf",
                    body = "Die Eingaben sind noch keine bestätigte Änderung. Speichern übernimmt die Grenzen erst nach Serverprüfung.", tone = SkydownFeedbackTone.Warning)
            } else if (confirmation != null && values == confirmedValues && note.isEmpty() && state.error == null && !state.busy) {
                SkydownPremiumStatePanel(title = "Serverbestätigung", body = confirmation.orEmpty(), tone = SkydownFeedbackTone.Success)
            }
            for ((key, label) in fields) SkydownPremiumTextField(values[key].orEmpty(), { values = values + (key to it) }, label = label,
                enabled = !state.busy, singleLine = true,
                keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number, imeAction = ImeAction.Done),
                keyboardActions = KeyboardActions(onDone = { endEditing() }),
                modifier = Modifier.fillMaxWidth())
            Text(stringResource(R.string.chat_operations_limits_take_effect_with), style = MaterialTheme.typography.bodySmall)
            SkydownPremiumTextField(note, { note = it }, label = "Begründung (Pflicht)", singleLine = false,
                minLines = 2, enabled = !state.busy, modifier = Modifier.fillMaxWidth(), isError = note.length > 300,
                supportingText = if (note.length > 300) "Begründung auf maximal 300 Zeichen kürzen." else "${note.length} / 300")
            BrandActionButton("Grenzen speichern", onClick = { endEditing(); model.operations("saveLimits", parsed.mapValues { requireNotNull(it.value) }, note) {
                note = ""; confirmedValues = values; confirmation = "Grenzen gespeichert. Der geladene Betriebsstand zeigt die aktuellen Werte."
            } }, accent = MaterialTheme.colorScheme.primary, enabled = valid && !state.busy, modifier = Modifier.fillMaxWidth())
            TextButton(onClick = { endEditing(); pause = true }, enabled = ChatDraftEligibility.operationReason(note, state.busy)) {
                Text(stringResource(R.string.chat_operations_pause_chat), color = MaterialTheme.colorScheme.error)
            }
            Text(stringResource(R.string.chat_operations_no_ai_activepieces_run), style = MaterialTheme.typography.bodySmall)
        }
        Text(stringResource(R.string.chat_operations_reloading_replaces_locally_changed), style = MaterialTheme.typography.bodySmall)
        TextButton(onClick = ::reload, enabled = !state.busy) { Text(stringResource(R.string.chat_administration_reload_server_status)) }
    }
    if (pause) AlertDialog(onDismissRequest = { pause = false }, title = { Text(stringResource(R.string.chat_operations_pause_new_chat_actions)) },
        text = { Text(stringResource(R.string.chat_operations_moderation_and_account_deletion)) },
        confirmButton = { TextButton(onClick = { model.operations("pause", note = note) {
            note = ""; confirmedValues = values
            confirmation = if (!it.enabled) "Chatpause vom Server bestätigt. Bereits laufende Aufrufe können noch abschließen." else "Serverstand aktualisiert. Prüfe die angezeigte Chatfreigabe."
        }; pause = false }, enabled = !state.busy) { Text(stringResource(R.string.chat_operations_pause), color = MaterialTheme.colorScheme.error) } },
        dismissButton = { TextButton(onClick = { pause = false }) { Text(stringResource(R.string.video_action_cancel)) } })
}
