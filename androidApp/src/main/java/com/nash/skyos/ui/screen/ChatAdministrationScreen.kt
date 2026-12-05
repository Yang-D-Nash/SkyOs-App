package com.nash.skyos.ui.screen
import com.nash.skyos.ui.component.SkydownWorkspaceHeader
import com.nash.skyos.ui.component.BrandActionButton
import com.nash.skyos.ui.component.SkydownPremiumTextField
import com.nash.skyos.ui.component.ChatModerationReportCard
import com.nash.skyos.ui.component.ChatWorkspaceDiscardConfirmation
import com.nash.skyos.ui.component.SkydownCinemaHorizon
import com.nash.skyos.ui.model.ChatWorkspaceContext
import com.nash.skyos.ui.model.ChatWorkspaceLeaveRequest
import com.nash.skyos.ui.model.ChatModerationDecision
import com.nash.skyos.ui.component.skydownAtmosphereBackground
import com.nash.skyos.ui.component.SkydownAtmosphereWorld
import androidx.compose.foundation.text.selection.SelectionContainer
import androidx.compose.foundation.layout.imePadding

import androidx.activity.compose.BackHandler
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.platform.LocalSoftwareKeyboardController
import androidx.compose.ui.platform.LocalContext
import com.nash.skyos.ui.component.skydownPanelSurface
import com.nash.skyos.ui.component.SkydownPanelAppearance
import com.nash.skyos.ui.component.SkydownUiTokens
import java.text.DateFormat
import java.util.Date
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.SingleChoiceSegmentedButtonRow
import androidx.compose.material3.SegmentedButton
import androidx.compose.material3.SegmentedButtonDefaults
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.nash.skyos.ui.viewmodel.ChatAdministrationViewModel
import com.nash.skyos.ui.component.SkydownPremiumStatePanel
import com.nash.skyos.ui.component.SkydownFeedbackTone
import com.nash.skyos.ui.component.rememberSkydownReduceMotion
import com.nash.skyos.ui.component.skydownSelectionFeedback
import com.nash.skyos.ui.component.skydownTween
import com.nash.skyos.ui.component.SkydownMotionTokens
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R

@Composable
fun ChatAdministrationScreen(model: ChatAdministrationViewModel, onOperations: () -> Unit,
    onSupport: () -> Unit, onClose: () -> Unit) {
    val state by model.state.collectAsStateWithLifecycle()
    val focus = LocalFocusManager.current
    val keyboard = LocalSoftwareKeyboardController.current
    val timeFormat = android.text.format.DateFormat.getTimeFormat(LocalContext.current)
    fun endEditing() { focus.clearFocus(force = true); keyboard?.hide() }
    var showResolved by rememberSaveable { mutableStateOf(false) }
    var selected by rememberSaveable { mutableStateOf<String?>(null) }
    var note by rememberSaveable(selected) { mutableStateOf("") }
    var decision by remember { mutableStateOf<ChatModerationDecision?>(null) }
    var pendingLeave by remember { mutableStateOf<ChatWorkspaceLeaveRequest?>(null) }
    fun leave() {
        endEditing()
        val latest = model.state.value
        when (ChatWorkspaceLeaveRequest.outcome(note, latest.busy)) {
            ChatWorkspaceLeaveRequest.Outcome.Blocked -> Unit
            ChatWorkspaceLeaveRequest.Outcome.Leave -> { if (selected == null) onClose() else selected = null }
            ChatWorkspaceLeaveRequest.Outcome.ConfirmDiscard -> pendingLeave = ChatWorkspaceLeaveRequest(ChatWorkspaceContext(selected.orEmpty(), latest.accessRevision), note)
        }
    }
    LaunchedEffect(state.accessRevision) {
        if (state.accessRevision > 0) { selected = null; note = ""; decision = null; pendingLeave = null; showResolved = false }
    }
    val reduceMotion = rememberSkydownReduceMotion()
    LaunchedEffect(model) { model.reports() }
    BackHandler { leave() }
    Column(Modifier.fillMaxSize().skydownAtmosphereBackground(world = SkydownAtmosphereWorld.Administration).safeDrawingPadding().imePadding().padding(16.dp).skydownSelectionFeedback(showResolved), verticalArrangement = Arrangement.spacedBy(8.dp)) {
        Row {
            Text(if (selected == null) "Chat-Meldungen" else "Meldung prüfen", style = MaterialTheme.typography.titleLarge, modifier = Modifier.weight(1f))
            TextButton(onClick = { leave() }, enabled = !state.busy) { Text(stringResource(R.string.video_cd_back)) }
        }
        LazyColumn(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            if (state.busy) item {
                SkydownPremiumStatePanel(title = if (state.loaded) "Bitte kurz warten" else "Meldungen werden geladen",
                    body = "Der Serverstand wird verarbeitet. Bitte nicht mehrfach bestätigen.", loading = true)
            }
            state.error?.let { error -> item {
                SkydownPremiumStatePanel(title = if (state.resolutionConfirmed) "Prüfergebnis gespeichert" else "Aktion nicht bestätigt",
                    body = if (state.resolutionConfirmed) error else error + "\n\nPrüfe den Serverstand, bevor du ein Prüfergebnis erneut bestätigst.",
                    tone = if (state.resolutionConfirmed) SkydownFeedbackTone.Warning else SkydownFeedbackTone.Error)
            } }
            if (selected == null) {
                item {
                    SkydownCinemaHorizon(world = SkydownAtmosphereWorld.Administration)
                    SkydownWorkspaceHeader(section = "Chat · Moderation", title = stringResource(R.string.chat_chat_moderation_chat_reports),
                        message = "Nur ausdrücklich gemeldete Ausschnitte. Kein Zugriff auf vollständige private Chats.")
                }
                item {
                    TextButton(onClick = onSupport) { Text(stringResource(R.string.support_inbox_queue)) }
                    TextButton(onClick = onOperations) { Text(stringResource(R.string.chat_administration_chat_operations_daily_limits)) }
                    Text(stringResource(R.string.chat_administration_only_explicitly_reported_excerpts), style = MaterialTheme.typography.bodySmall)
                    SingleChoiceSegmentedButtonRow(Modifier.fillMaxWidth()) {
                        SegmentedButton(selected = !showResolved, onClick = { showResolved = false },
                            shape = SegmentedButtonDefaults.itemShape(0, 2)) { Text(stringResource(R.string.chat_administration_to_review)) }
                        SegmentedButton(selected = showResolved, onClick = { showResolved = true },
                            shape = SegmentedButtonDefaults.itemShape(1, 2)) { Text(stringResource(R.string.chat_administration_processed)) }
                    }
                    TextButton(onClick = { model.reports() }, enabled = !state.busy) { Text(stringResource(R.string.chat_administration_reload_server_status)) }
                }
                val filtered = state.reports.filter { (it.status == "resolved") == showResolved }
                if (state.loaded && !state.busy && state.error == null && filtered.isEmpty()) item {
                    SkydownPremiumStatePanel(title = "Keine passenden Meldungen geladen",
                        body = "Der Filter betrifft nur geladene Einträge, nicht sämtliche privaten Chats.")
                }
                items(filtered, key = { it.id }) { report ->
                    ChatModerationReportCard(report.reason, report.status,
                        DateFormat.getDateTimeInstance().format(Date(report.createdAt)), state.busy,
                        onOpen = { selected = report.id; model.open(report.id) },
                        modifier = Modifier.fillMaxWidth().animateItem(
                            fadeInSpec = if (reduceMotion) null else skydownTween(SkydownMotionTokens.statusEnterDurationMillis),
                            placementSpec = if (reduceMotion) null else skydownTween(SkydownMotionTokens.statusEnterDurationMillis),
                            fadeOutSpec = if (reduceMotion) null else skydownTween(SkydownMotionTokens.statusExitDurationMillis),
                        ))
                }
                if (state.cursor != null) item { TextButton(onClick = { model.reports(true) }, enabled = !state.busy) { Text(stringResource(R.string.chat_administration_load_more_reports)) } }
            } else {
                val report = state.detail?.takeIf { it.id == selected }
                if (report != null) {
                    item {
                        SkydownWorkspaceHeader(section = "Chat · Moderation", title = stringResource(R.string.chat_chat_moderation_report_card_review_report),
                            message = "Nur der eingereichte Ausschnitt ist sichtbar. Eine Sperre betrifft den Chat, nicht Shop oder übrige App.")
                        Text(stringResource(R.string.chat_administration_review_justify_confirm), style = MaterialTheme.typography.titleSmall)
                        Text(stringResource(R.string.chat_administration_your_justification_is_a), style = MaterialTheme.typography.bodySmall)
                    }
                    item {
                        Text(report.reason, style = MaterialTheme.typography.titleMedium)
                        if (report.createdAt > 0L) Text(DateFormat.getDateInstance().format(Date(report.createdAt)),
                            style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                        Text(stringResource(R.string.chat_administration_submitted_excerpt_up_to), style = MaterialTheme.typography.labelMedium)
                        if (report.excerpt.isEmpty()) Text(stringResource(R.string.chat_administration_no_messages_submitted))
                    }
                    items(report.excerpt.indices.toList()) { index ->
                        val message = report.excerpt[index]
                        Column(Modifier.fillMaxWidth().skydownPanelSurface(cornerRadius = SkydownUiTokens.denseRadius,
                            appearance = SkydownPanelAppearance.Quiet).padding(12.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                            Text(if (message.reported) "Gemeldeter Kontakt" else "Meldende Person", style = MaterialTheme.typography.labelSmall)
                            SelectionContainer { Text(message.text) }
                            if (message.sentAt > 0L) Text(timeFormat.format(Date(message.sentAt)),
                                style = MaterialTheme.typography.labelSmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                        }
                    }
                    item {
                        if (report.status == "open") {
                            SkydownPremiumTextField(note, { note = it }, label = "Begründung dokumentieren", singleLine = false,
                                minLines = 3, maxLines = 6, enabled = !state.busy, modifier = Modifier.fillMaxWidth())
                            Text(stringResource(R.string.chat_administration_500_characters_not_saved, note.length), style = MaterialTheme.typography.bodySmall,
                                color = if (note.length > 500) MaterialTheme.colorScheme.error else MaterialTheme.colorScheme.onSurfaceVariant)
                            val valid = !state.busy && note.isNotBlank() && note.length <= 500
                            BrandActionButton("Ohne Kontosperre abschließen", { endEditing(); decision = ChatModerationDecision.prepare(
                                ChatWorkspaceContext(report.id, state.accessRevision), report.revision, report.status, "dismiss", note, model.state.value.busy) }, MaterialTheme.colorScheme.primary,
                                enabled = valid, modifier = Modifier.fillMaxWidth())
                            TextButton(onClick = { endEditing(); decision = ChatModerationDecision.prepare(
                                ChatWorkspaceContext(report.id, state.accessRevision), report.revision, report.status, "suspend", note, model.state.value.busy) }, enabled = valid) { Text(stringResource(R.string.chat_administration_block_chat_account_and), color = MaterialTheme.colorScheme.error) }
                            Text(stringResource(R.string.chat_administration_a_chat_account_block), style = MaterialTheme.typography.bodySmall)
                        } else {
                            SkydownPremiumStatePanel(title = if (report.status == "resolved") "Prüfergebnis gespeichert" else "Status prüfen",
                                body = if (report.status != "resolved") "Lade den Serverstand neu, bevor du ein Ergebnis annimmst."
                                    else if (report.decision == "suspend") "Chatkonto gesperrt" else "Ohne Kontosperre abgeschlossen",
                                tone = if (report.status == "resolved") SkydownFeedbackTone.Success else SkydownFeedbackTone.Warning)
                            report.note?.let { Text(it) }
                        }
                        TextButton(onClick = { model.open(report.id) }, enabled = !state.busy) { Text(stringResource(R.string.chat_administration_reload_status)) }
                    }
                }
            }
        }
    }
    decision?.let { value -> AlertDialog(onDismissRequest = { decision = null }, title = { Text(stringResource(R.string.chat_administration_save_review_result)) },
        text = { Text(if (value.decision == "suspend") "Das gemeldete Chatkonto wird gesperrt. Diese Aktion wird serverseitig dokumentiert." else "Meldung ohne Kontosperre abschließen.") },
        confirmButton = { TextButton(onClick = {
            val submitted = decision; decision = null
            val latest = model.state.value
            val report = latest.detail
            if (submitted != null && report != null && report.id == selected && submitted.isCurrent(
                ChatWorkspaceContext(report.id, latest.accessRevision), report.revision, report.status, note, latest.busy)) {
                model.resolve(submitted.decision, submitted.note, report) { note = ""; selected = null }
            }
        }, enabled = !state.busy) {
            Text(if (value.decision == "suspend") "Chatkonto sperren" else "Abschließen",
                color = if (value.decision == "suspend") MaterialTheme.colorScheme.error else MaterialTheme.colorScheme.primary)
        } },
        dismissButton = { TextButton(onClick = { decision = null }) { Text(stringResource(R.string.video_action_cancel)) } }) }
    ChatWorkspaceDiscardConfirmation(pendingLeave, state.busy, onCancel = { pendingLeave = null }, onConfirm = {
        val pending = pendingLeave; pendingLeave = null
        val latest = model.state.value
        if (pending?.canDiscard(ChatWorkspaceContext(selected.orEmpty(), latest.accessRevision), note, latest.busy) == true) {
            note = ""; selected = null
        }
    })
}
