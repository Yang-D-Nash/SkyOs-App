package com.nash.skyos.ui.screen

import android.content.Intent
import android.net.Uri
import androidx.activity.compose.BackHandler
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Edit
import androidx.compose.material.icons.filled.Refresh
import androidx.compose.material3.AlertDialog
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
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.nash.skyos.R
import com.nash.skyos.ui.component.BrandActionButton
import com.nash.skyos.ui.component.SkydownUiTokens
import com.nash.skyos.ui.component.DirectChatMessageBubble
import com.nash.skyos.ui.component.DirectChatComposer
import com.nash.skyos.ui.component.SupportInboxHeader
import com.nash.skyos.ui.component.SupportRequestCard
import com.nash.skyos.ui.component.SupportConversationSummary
import com.nash.skyos.ui.component.ChatWorkspaceDiscardConfirmation
import com.nash.skyos.ui.model.ChatWorkspaceContext
import com.nash.skyos.ui.model.ChatWorkspaceLeaveRequest
import androidx.compose.runtime.key
import com.nash.skyos.ui.component.SupportRequestComposerDialog
import com.nash.skyos.ui.component.skydownAtmosphereBackground
import com.nash.skyos.ui.component.SkydownAtmosphereWorld
import com.nash.skyos.ui.component.SupportOperationFeedback
import com.nash.skyos.ui.component.SkydownPremiumStatePanel
import com.nash.skyos.ui.viewmodel.SupportChatViewModel

@Composable
fun SupportChatScreen(model: SupportChatViewModel, mode: String, uid: String,
    initialTicket: com.nash.skyos.model.chat.SupportTicket? = null, onClose: () -> Unit) {
    val state by model.state.collectAsStateWithLifecycle()
    val context = LocalContext.current
    var composing by rememberSaveable { mutableStateOf(false) }
    var title by rememberSaveable { mutableStateOf("") }
    var body by rememberSaveable { mutableStateOf("") }
    var live by rememberSaveable { mutableStateOf(false) }
    var closing by remember { mutableStateOf<com.nash.skyos.model.chat.SupportTicket?>(null) }
    var draft by rememberSaveable(state.selected?.id) { mutableStateOf("") }
    var pendingLeave by remember { mutableStateOf<ChatWorkspaceLeaveRequest?>(null) }
    fun leave() {
        val latest = model.state.value
        when (ChatWorkspaceLeaveRequest.outcome(draft, latest.sending)) {
            ChatWorkspaceLeaveRequest.Outcome.Blocked -> Unit
            ChatWorkspaceLeaveRequest.Outcome.Leave -> { if (latest.selected == null) onClose() else model.back() }
            ChatWorkspaceLeaveRequest.Outcome.ConfirmDiscard -> pendingLeave = ChatWorkspaceLeaveRequest(
                ChatWorkspaceContext(latest.selected?.id.orEmpty(), latest.accountRevision), draft)
        }
    }
    LaunchedEffect(state.accountRevision) {
        if (state.accountRevision > 0) { composing = false; title = ""; body = ""; live = false; closing = null; draft = ""; pendingLeave = null }
    }
    LaunchedEffect(model) { model.load() }
    var initialConsumed by remember(initialTicket?.id) { mutableStateOf(false) }
    LaunchedEffect(state.loaded, state.busy, initialTicket?.id) {
        if (state.loaded && !state.busy && !initialConsumed && initialTicket != null) { initialConsumed = true; model.open(initialTicket) }
    }
    BackHandler { leave() }
    val world = if (mode == "listMine") SkydownAtmosphereWorld.Connection else SkydownAtmosphereWorld.Administration
    Column(Modifier.fillMaxSize().skydownAtmosphereBackground(world = world).safeDrawingPadding().imePadding().padding(vertical = 16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
        Row(Modifier.fillMaxWidth().padding(horizontal = 16.dp), horizontalArrangement = Arrangement.SpaceBetween) {
            Text(if (state.selected != null) "Supportunterhaltung" else when (mode) {
                "queue" -> "Support-Eingang"; "assigned" -> "Mir zugewiesen"; else -> "Kontakt & Support"
            }, style = MaterialTheme.typography.titleLarge, modifier = Modifier.weight(1f).semantics { heading() })
            TextButton(onClick = { leave() }, enabled = !state.sending) { Text(stringResource(R.string.video_cd_back)) }
        }
        val selected = state.selected
        if (selected == null) {
            LazyColumn(Modifier.weight(1f).padding(horizontal = 16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                item { SupportInboxHeader(queue = mode == "queue", assigned = mode == "assigned", compact = state.items.isNotEmpty()) }
                item {
                    Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
                        val accent = MaterialTheme.colorScheme.primary
                        if (mode == "listMine") {
                            BrandActionButton(
                                text = stringResource(R.string.support_inbox_new_request),
                                onClick = { composing = true },
                                accent = accent, icon = Icons.Default.Edit, enabled = !state.busy,
                                modifier = Modifier.fillMaxWidth(),
                            )
                        }
                        BrandActionButton(
                            text = stringResource(R.string.common_refresh),
                            onClick = model::load,
                            accent = accent, icon = Icons.Default.Refresh, filled = false,
                            enabled = !state.busy, isLoading = state.busy && !state.loaded,
                            modifier = Modifier.fillMaxWidth(),
                        )
                        TextButton(
                            onClick = { context.startActivity(Intent(Intent.ACTION_SENDTO, Uri.parse("mailto:skydownent@gmail.com"))) },
                            modifier = Modifier.fillMaxWidth(),
                            enabled = !state.busy,
                        ) { Text(stringResource(R.string.support_chat_contact_by_email_instead)) }
                    }
                }
                if (state.busy || state.error != null) item("support.feedback") {
                    SupportOperationFeedback(state.busy, state.error,
                        busyTitle = if (state.loaded) "Anfrage wird verarbeitet" else "Anfragen werden geladen",
                        busyMessage = "Bitte warte auf die Rückmeldung und wiederhole die Aktion nicht mehrfach.",
                        recoveryMessage = "Aktualisiere zuerst die Übersicht, bevor du erneut anfragst oder zuweist.")
                }
                if (state.loaded && !state.busy && state.error == null && state.items.isEmpty()) item {
                    SkydownPremiumStatePanel(title = "Noch keine Anfragen in dieser Übersicht",
                        body = if (mode == "queue" || mode == "assigned") "Hier erscheinen verfügbare oder dir zugewiesene Anfragen. Aktualisiere bei Bedarf die Übersicht."
                            else "Du kannst dein Anliegen über Neue Anfrage beschreiben. Eine Live-Verbindung wird nicht automatisch gestartet.")
                }
                items(state.items, key = { it.id }) { item ->
                    SupportRequestCard(item, queue = mode == "queue", assigned = mode == "assigned", busy = state.busy,
                        onAssign = { model.change("assign", item, it ?: uid) }, onTake = { model.change("take", item) },
                        onClose = { closing = item }, onOpen = { model.open(item) })
                }
                item { Text(stringResource(R.string.support_chat_last_30_requests_updated), style = MaterialTheme.typography.bodySmall) }
            }
        } else {
            LazyColumn(Modifier.weight(1f).padding(horizontal = 16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                item("support.context:${selected.id}") {
                    key(selected.id) { SupportConversationSummary(selected.title, selected.body, state.status) }
                    TextButton(onClick = { model.messages() }, enabled = !state.busy) { Text(stringResource(R.string.common_refresh)) }
                    TextButton(onClick = { context.startActivity(Intent(Intent.ACTION_SENDTO, Uri.parse("mailto:skydownent@gmail.com"))) }) { Text(stringResource(R.string.support_chat_contact_by_email_instead)) }
                }
                if (state.busy || state.error != null) item("support.feedback") {
                    SupportOperationFeedback(state.busy, state.error,
                        busyTitle = if (state.sending) "Nachricht wird verarbeitet" else "Verlauf wird geladen",
                        busyMessage = "Bitte warte auf die Rückmeldung. Eine sofortige Supportantwort ist nicht zugesagt.",
                        recoveryMessage = "Prüfe zuerst den Verlauf. Wenn die Nachricht bereits als gesendet bestätigt wurde, sende sie nicht erneut. Bei unklarer Bestätigung erst aktualisieren.")
                }
                if (!state.busy && state.error == null && state.messages.isEmpty() && state.status == "in_progress") item {
                    SkydownPremiumStatePanel(title = "Noch keine Nachrichten sichtbar",
                        body = "Die Anfrage ist übernommen. Eine laufende Live-Verbindung oder ständige Besetzung ist damit nicht bestätigt.")
                }
                if (state.cursor != null) item { TextButton(onClick = { model.messages(true) }, enabled = !state.busy) { Text(stringResource(R.string.direct_chat_load_older_messages)) } }
                items(state.messages, key = { it.id }) { DirectChatMessageBubble(it, "Gesprächspartner") }
            }
            if (state.canSend) DirectChatComposer(draft, busy = state.busy, sending = state.sending, onDraft = { draft = it },
                onSend = { val submitted = draft; model.send(submitted) { if (draft == submitted) draft = "" } })
        }
    }
    if (composing) SupportRequestComposerDialog(title, body, live, state.busy, state.error,
        onTitle = { title = it }, onDetails = { body = it }, onLive = { live = it },
        onSend = { model.create(title, body, live) { composing = false; title = ""; body = "" } }, onClose = { composing = false })
    closing?.let { item -> AlertDialog(onDismissRequest = { closing = null }, title = { Text(stringResource(R.string.support_chat_close_request)) },
        text = { Text(stringResource(R.string.support_chat_the_request_will_be)) },
        confirmButton = { TextButton(onClick = { closing = null; model.change("close", item) }, enabled = !state.busy) { Text(stringResource(R.string.support_request_card_close_request), color = MaterialTheme.colorScheme.error) } },
        dismissButton = { TextButton(onClick = { closing = null }) { Text(stringResource(R.string.video_action_cancel)) } }) }
    ChatWorkspaceDiscardConfirmation(pendingLeave, state.sending, onCancel = { pendingLeave = null }, onConfirm = {
        val pending = pendingLeave; pendingLeave = null
        val latest = model.state.value
        if (pending?.canDiscard(ChatWorkspaceContext(latest.selected?.id.orEmpty(), latest.accountRevision), draft, latest.sending) == true) {
            draft = ""; model.back()
        }
    })
}
