package com.nash.skyos.ui.screen

import android.content.Intent
import androidx.activity.compose.BackHandler
import androidx.compose.foundation.clickable
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.filled.AddComment
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.MoreVert
import androidx.compose.material.icons.filled.Refresh
import androidx.compose.material.icons.filled.Search
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.FilledTonalButton
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.TopAppBar
import androidx.compose.runtime.Composable
import androidx.compose.runtime.derivedStateOf
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Modifier
import androidx.compose.ui.Alignment
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.compose.LifecycleEventEffect
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.nash.skyos.model.chat.ChatSummary
import com.nash.skyos.model.chat.DirectChatTimelinePosition
import com.nash.skyos.ui.component.DirectChatMessageBubble
import com.nash.skyos.ui.component.DirectChatComposer
import com.nash.skyos.ui.component.DirectChatDaySeparator
import com.nash.skyos.ui.component.DirectChatMessageSearch
import com.nash.skyos.ui.component.DirectChatNotice
import com.nash.skyos.ui.component.DirectChatRelationshipCard
import com.nash.skyos.ui.component.DirectChatEmptyConversation
import com.nash.skyos.ui.component.DirectChatRequestDialog
import com.nash.skyos.ui.component.skydownAtmosphereBackground
import com.nash.skyos.ui.component.SkydownAtmosphereWorld
import com.nash.skyos.ui.component.skydownTopBarColors
import com.nash.skyos.ui.help.AppFAQDialog
import com.nash.skyos.ui.viewmodel.DirectChatViewModel
import kotlinx.coroutines.launch
import java.time.Instant
import java.time.ZoneId

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun DirectChatScreen(viewModel: DirectChatViewModel, onOpenSupport: (String) -> Unit,
    canSupport: Boolean, isOwner: Boolean, onModeration: () -> Unit, initialChat: ChatSummary? = null, onClose: () -> Unit) {
    val state by viewModel.state.collectAsStateWithLifecycle()
    var query by rememberSaveable { mutableStateOf("") }
    var name by rememberSaveable { mutableStateOf("") }
    var handle by rememberSaveable { mutableStateOf("") }
    var recipient by rememberSaveable { mutableStateOf("") }
    var composing by rememberSaveable { mutableStateOf(false) }
    var faq by remember { mutableStateOf(false) }
    var menu by remember { mutableStateOf(false) }
    var action by remember { mutableStateOf<String?>(null) }
    var reason by rememberSaveable { mutableStateOf("") }
    val chat = state.selected
    var searching by remember(chat?.id) { mutableStateOf(false) }
    var selectedSearchId by remember(chat?.id) { mutableStateOf<String?>(null) }
    var timelinePosition by remember(chat?.id) { mutableStateOf(DirectChatTimelinePosition()) }
    val draft = state.drafts[chat?.id].orEmpty()
    val listState = rememberLazyListState()
    val isAtLatest by remember(listState) {
        derivedStateOf { listState.firstVisibleItemIndex == 0 && listState.firstVisibleItemScrollOffset < 8 }
    }
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    val dayStarts = remember(state.messages) {
        val zone = ZoneId.systemDefault()
        state.messages.mapIndexedNotNull { index, message ->
            val day = Instant.ofEpochMilli(message.sentAt).atZone(zone).toLocalDate()
            if (index == 0 || day != Instant.ofEpochMilli(state.messages[index - 1].sentAt).atZone(zone).toLocalDate()) message.id else null
        }.toSet()
    }
    LaunchedEffect(viewModel) { viewModel.load() }
    var initialConsumed by remember(initialChat?.id) { mutableStateOf(false) }
    LaunchedEffect(state.sessionRevision) {
        if (state.sessionRevision > 0) {
            recipient = ""; name = ""; handle = ""; query = ""; reason = ""
            composing = false; action = null; menu = false; searching = false; selectedSearchId = null
            initialConsumed = true
        }
    }
    LaunchedEffect(state.ready, state.busy, initialChat?.id) {
        if (state.ready && !state.busy && !initialConsumed && initialChat != null) { initialConsumed = true; viewModel.open(initialChat) }
    }
    LifecycleEventEffect(Lifecycle.Event.ON_RESUME) { viewModel.visibility(true) }
    LifecycleEventEffect(Lifecycle.Event.ON_PAUSE) { viewModel.visibility(false) }
    DisposableEffect(viewModel) { onDispose { viewModel.visibility(false) } }
    BackHandler(chat != null) { viewModel.closeConversation() }
    LaunchedEffect(chat?.id) { listState.scrollToItem(0) }
    LaunchedEffect(chat?.id, state.messages.lastOrNull()?.id) {
        timelinePosition = timelinePosition.update(state.messages,
            listState.firstVisibleItemIndex == 0 && listState.firstVisibleItemScrollOffset < 8, state.sending, selectedSearchId != null)
        if (timelinePosition.shouldScroll) listState.scrollToItem(0)
    }
    LaunchedEffect(chat?.id, isAtLatest, selectedSearchId) {
        if (listState.firstVisibleItemIndex == 0 && listState.firstVisibleItemScrollOffset < 8 && selectedSearchId == null)
            timelinePosition = timelinePosition.copy(hasNewMessages = false)
    }
    Scaffold(
        modifier = Modifier.fillMaxSize().skydownAtmosphereBackground(world = SkydownAtmosphereWorld.Connection),
        containerColor = Color.Transparent,
        topBar = {
            TopAppBar(title = {
                Column {
                    Text(chat?.peer?.name ?: "Chats", style = MaterialTheme.typography.titleMedium,
                        modifier = Modifier.semantics { heading() }, maxLines = 1)
                    chat?.let { Text("@${it.peer.handle}", style = MaterialTheme.typography.labelSmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant, maxLines = 1) }
                }
            }, colors = skydownTopBarColors(), navigationIcon = {
                IconButton(onClick = { if (chat == null) onClose() else viewModel.closeConversation() }) {
                    Icon(if (chat == null) Icons.Default.Close else Icons.AutoMirrored.Filled.ArrowBack, "Zurück")
                }
            }, actions = {
                if (chat?.status == "active") IconButton(onClick = { searching = !searching; selectedSearchId = null }) {
                    Icon(Icons.Default.Search, "Nachrichten durchsuchen")
                }
                if (chat == null) IconButton(onClick = { if (state.ready && state.profile != null) viewModel.refreshInbox() else viewModel.load() }, enabled = !state.busy) {
                    Icon(Icons.Default.Refresh, "Aktualisieren")
                }
                if (chat == null) IconButton(onClick = { viewModel.prepareRequest(); composing = true }, enabled = !state.busy && state.profile != null && state.profile?.disabled != true) {
                    Icon(Icons.Default.AddComment, "Neuer Chat")
                } else Box {
                    IconButton(onClick = { menu = true }, enabled = !state.busy) { Icon(Icons.Default.MoreVert, "Chataktionen") }
                    DropdownMenu(expanded = menu, onDismissRequest = { menu = false }) {
                        DropdownMenuItem(text = { Text("Aktualisieren") }, enabled = !state.busy,
                            onClick = { menu = false; viewModel.refreshMessages() })
                        HorizontalDivider()
                        DropdownMenuItem(text = { Text("Blockieren") }, onClick = { menu = false; action = "block" })
                        DropdownMenuItem(text = { Text("Melden und blockieren") }, onClick = { menu = false; action = "report" })
                    }
                }
            })
        },
        bottomBar = {
            if (chat?.status == "active" && state.profile?.disabled != true) {
                DirectChatComposer(draft, state.busy, state.sending,
                    onDraft = { viewModel.updateDraft(chat.id, it) }, onSend = {
                        val submitted = draft
                        viewModel.send(submitted) { viewModel.clearDraft(chat.id, submitted) }
                    })
            }
        },
    ) { padding ->
        Column(Modifier.fillMaxSize().padding(padding)) {
            if (state.profile != null && state.profile?.disabled != true) Row(Modifier.fillMaxWidth().padding(horizontal = 16.dp), horizontalArrangement = Arrangement.SpaceBetween) {
                Text(state.liveError ?: if (state.live) "Live verbunden" else "Verbindung wird hergestellt …", style = MaterialTheme.typography.labelSmall,
                    modifier = Modifier.weight(1f))
                if (state.liveError != null) TextButton(onClick = viewModel::connect) { Text("Verbinden") }
            }
            state.error?.let { DirectChatNotice(it) }
            if (chat != null) {
                if (searching && chat.status == "active") key(chat.id) {
                    DirectChatMessageSearch(state.messages, selectedSearchId, onJump = { id ->
                        val index = state.messages.asReversed().indexOfFirst { it.id == id }
                        if (index >= 0) scope.launch { listState.scrollToItem(index) }
                    }, onClose = { searching = false; selectedSearchId = null }, onSelection = { selectedSearchId = it })
                }
                if (chat.status != "active") Column(Modifier.weight(1f).verticalScroll(rememberScrollState())) {
                    DirectChatRelationshipCard(chat, state.busy, state.profile?.disabled == true,
                        onAccept = { viewModel.act("accept") }, onBlock = { action = "block" })
                }
                else Box(Modifier.weight(1f)) {
                LazyColumn(state = listState, reverseLayout = true, modifier = Modifier.fillMaxSize(),
                    contentPadding = PaddingValues(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    if (state.messages.isEmpty()) item { DirectChatEmptyConversation(
                        state.busy || (!state.live && state.liveError == null), state.error != null || state.liveError != null) }
                    items(state.messages.asReversed(), key = { it.id }) { message ->
                        Column(verticalArrangement = Arrangement.spacedBy(14.dp)) {
                            if (message.id in dayStarts) DirectChatDaySeparator(message.sentAt,
                                Modifier.align(Alignment.CenterHorizontally))
                            DirectChatMessageBubble(message, chat.peer.name, highlighted = selectedSearchId == message.id)
                        }
                    }
                    if (state.messageCursor != null) item {
                        TextButton(onClick = { viewModel.refreshMessages(older = true) }, enabled = !state.busy) { Text("Ältere Nachrichten laden") }
                    }
                }
                if ((!isAtLatest || selectedSearchId != null) && state.messages.isNotEmpty()) {
                    FilledTonalButton(onClick = {
                        selectedSearchId = null; timelinePosition = timelinePosition.copy(hasNewMessages = false)
                        scope.launch { listState.scrollToItem(0) }
                    }, modifier = Modifier.align(Alignment.BottomEnd).padding(12.dp)) {
                        Text(if (timelinePosition.hasNewMessages) "Neue Nachrichten" else "Neueste Nachrichten")
                    }
                }
                }
            } else LazyColumn(Modifier.weight(1f), contentPadding = PaddingValues(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                item { com.nash.skyos.ui.component.DirectChatInboxHeader(!state.busy && state.profile != null && state.profile?.disabled != true, compact = true,
                    onCompose = { viewModel.prepareRequest(); composing = true }) }
                item { com.nash.skyos.ui.component.DirectChatSupportLinks(canSupport, isOwner,
                    onFAQ = { faq = true }, onSupport = onOpenSupport, onModeration = onModeration) }
                if (!state.ready) item {
                    com.nash.skyos.ui.component.DirectChatConnectionStatus(loading = state.error == null, onRetry = viewModel::load)
                }
                else if (state.profile == null) item {
                    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        Text("Dein Chatprofil", style = MaterialTheme.typography.titleMedium)
                        OutlinedTextField(name, { name = it }, label = { Text("Anzeigename") })
                        OutlinedTextField(handle, { handle = it }, label = { Text("Chatname, z. B. skydown_22") }, singleLine = true)
                        Text("Teile deinen Chatnamen. Er ist zunächst nicht änderbar. E-Mail und Telefonnummer bleiben verborgen.", style = MaterialTheme.typography.bodySmall)
                        Button(onClick = { viewModel.setup(handle, name) }, enabled = !state.busy && name.isNotBlank() && handle.length >= 4) { Text("Chatprofil erstellen") }
                    }
                } else {
                    item {
                        if (state.profile?.disabled == true) Text("Dein Chatkonto ist gesperrt. Bitte kontaktiere den Support.")
                        TextButton(onClick = {
                            context.startActivity(Intent.createChooser(Intent(Intent.ACTION_SEND).apply {
                                type = "text/plain"; putExtra(Intent.EXTRA_TEXT, state.profile?.handle)
                            }, "Chatname teilen"))
                        }) { Text("@${state.profile?.handle} · Teilen") }
                        OutlinedTextField(query, { query = it }, label = { Text("Geladene Chats durchsuchen") }, modifier = Modifier.fillMaxWidth())
                    }
                    val filtered = state.chats.filter { query.isBlank() || it.peer.name.contains(query, true) || it.peer.handle.contains(query, true) }
                    if (!state.inboxLoaded && state.profile?.disabled != true) item {
                        com.nash.skyos.ui.component.DirectChatConnectionStatus(loading = state.inboxLoading,
                            detail = state.liveError, onRetry = viewModel::refreshInbox)
                    }
                    if (state.inboxLoaded && filtered.isEmpty()) item { Text(if (query.isBlank()) "Noch keine Gespräche. Starte mit einem Chatnamen." else "Kein Treffer") }
                    for ((label, rows) in listOf(
                        "Anfragen" to filtered.filter { it.status == "pending" && it.incoming },
                        "Gespräche" to filtered.filter { it.status == "active" },
                        "Gesendete Anfragen" to filtered.filter { it.status == "pending" && !it.incoming },
                        "Blockiert" to filtered.filter { it.status == "blocked" },
                    )) {
                        if (rows.isNotEmpty()) item { Text(label, style = MaterialTheme.typography.titleSmall) }
                        items(rows, key = { it.id }) { row ->
                            com.nash.skyos.ui.component.DirectChatInboxRow(row, !state.drafts[row.id].isNullOrEmpty()) { viewModel.open(row) }
                        }
                    }
                    if (state.inboxCursor != null) item { TextButton(onClick = viewModel::moreChats, enabled = !state.busy) { Text("Weitere Chats laden") } }
                    item { Text("Cloud-Chat · nicht Ende-zu-Ende-verschlüsselt. Live bei geöffneter Ansicht. Push und Lesebestätigungen sind noch nicht verfügbar.", style = MaterialTheme.typography.bodySmall) }
                }
            }
        }
    }
    if (faq) AppFAQDialog { faq = false }
    if (composing) DirectChatRequestDialog(recipient, state.profile?.handle, state.busy, state.error,
        onChange = { recipient = it }, onSend = { viewModel.request(recipient) { composing = false; recipient = "" } },
        onClose = { composing = false })
    action?.let { selected -> AlertDialog(onDismissRequest = { action = null }, title = { Text(if (selected == "report") "Melden und blockieren" else "Kontakt blockieren?") }, text = {
        Column { Text(if (selected == "report") "Dein Grund und bis zu fünf letzte Nachrichten werden zur Prüfung übermittelt." else "Weitere Nachrichten werden gesperrt. Entsperren ist derzeit nicht verfügbar.")
            if (selected == "report") OutlinedTextField(reason, { reason = it }, label = { Text("Grund der Meldung") }) }
    }, confirmButton = { TextButton(onClick = { viewModel.act(selected, reason.takeIf { selected == "report" }); action = null },
        enabled = !state.busy && (selected != "report" || (reason.isNotBlank() && reason.length <= 500))) { Text("Bestätigen") } },
        dismissButton = { TextButton(onClick = { action = null }) { Text("Abbrechen") } }) }
}
