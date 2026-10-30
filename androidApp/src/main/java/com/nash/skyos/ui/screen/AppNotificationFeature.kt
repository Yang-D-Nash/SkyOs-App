package com.nash.skyos.ui.screen
import android.Manifest
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawing
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.windowInsetsPadding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.Notifications
import androidx.compose.material.icons.filled.Refresh
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material3.Button
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedCard
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Surface
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.TopAppBar
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.ViewModel
import androidx.lifecycle.ViewModelProvider
import androidx.lifecycle.compose.LifecycleEventEffect
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.nash.skyos.data.AppNotificationCoordinator
import com.nash.skyos.data.NotificationPermissionCoordinator
import com.nash.skyos.data.repository.FirebaseAppNotificationRepository
import com.nash.skyos.data.repository.FirebaseDirectChatRepository
import com.nash.skyos.model.chat.ChatSummary
import com.nash.skyos.model.chat.SupportTicket
import com.nash.skyos.data.repository.FirebaseSupportChatRepository
import com.nash.skyos.ui.viewmodel.SupportChatViewModel
import com.nash.skyos.ui.component.DirectChatNotice
import com.nash.skyos.ui.viewmodel.AppNotificationViewModel
import com.nash.skyos.ui.viewmodel.DirectChatViewModel
import java.text.DateFormat
import java.util.Date

private class NotificationFactory<T : ViewModel>(val build: () -> T) : ViewModelProvider.Factory {
    @Suppress("UNCHECKED_CAST") override fun <R : ViewModel> create(modelClass: Class<R>): R = build() as R
}

@Composable
fun AppNotificationSettingsEntry() {
    val request by AppNotificationCoordinator.state.collectAsStateWithLifecycle()
    TextButton(onClick = AppNotificationCoordinator::open) {
        Icon(Icons.Default.Notifications, null)
        Text(if (request.incoming) "Neue Benachrichtigungen & Kategorien" else "Benachrichtigungsverlauf & Kategorien")
    }
}

@Composable
fun AppNotificationFeature(uid: String?, onOpenOrders: (String) -> Unit, onOpenSupport: () -> Unit) {
    val request by AppNotificationCoordinator.state.collectAsStateWithLifecycle()
    LifecycleEventEffect(Lifecycle.Event.ON_RESUME) { AppNotificationCoordinator.foreground = true; AppNotificationCoordinator.syncDevice() }
    LifecycleEventEffect(Lifecycle.Event.ON_PAUSE) { AppNotificationCoordinator.foreground = false }
    DisposableEffect(Unit) { onDispose { AppNotificationCoordinator.foreground = false } }
    if (!request.show) return
    Dialog(onDismissRequest = AppNotificationCoordinator::close,
        properties = DialogProperties(usePlatformDefaultWidth = false, decorFitsSystemWindows = false)) {
        Surface(Modifier.fillMaxSize().windowInsetsPadding(WindowInsets.safeDrawing)) {
            if (uid == null || (request.uid != null && request.uid != uid)) {
                Column(Modifier.padding(24.dp)) {
                    Text("Bitte anmelden", style = MaterialTheme.typography.titleLarge)
                    Text("Deine Benachrichtigungen sind nur in deinem angemeldeten Konto sichtbar.")
                    TextButton(onClick = AppNotificationCoordinator::close) { Text("Schließen") }
                }
            } else key(uid) {
                val factory = remember(uid) { NotificationFactory { AppNotificationViewModel(FirebaseAppNotificationRepository(uid)) } }
                val model: AppNotificationViewModel = androidx.lifecycle.viewmodel.compose.viewModel(key = "notifications:$uid", factory = factory)
                DisposableEffect(model) { onDispose { model.clearPrivateState() } }
                var chat by remember { mutableStateOf<ChatSummary?>(null) }
                var ticket by remember { mutableStateOf<SupportTicket?>(null) }
                val selected = chat
                val selectedTicket = ticket
                if (selectedTicket != null) {
                    val supportFactory = remember(uid) { NotificationFactory { SupportChatViewModel(FirebaseSupportChatRepository(uid), "listMine") } }
                    val supportModel: SupportChatViewModel = androidx.lifecycle.viewmodel.compose.viewModel(key = "notification-support:$uid", factory = supportFactory)
                    SupportChatScreen(supportModel, "listMine", uid, selectedTicket, onClose = { ticket = null })
                } else if (selected != null) {
                    val chatFactory = remember(uid) { NotificationFactory { DirectChatViewModel(FirebaseDirectChatRepository(uid)) } }
                    val chatModel: DirectChatViewModel = androidx.lifecycle.viewmodel.compose.viewModel(key = "notification-chat:$uid", factory = chatFactory)
                    DirectChatScreen(chatModel, onOpenSupport = { AppNotificationCoordinator.close(); onOpenSupport() },
                        canSupport = false, isOwner = false, onModeration = {}, initialChat = selected, onClose = { chat = null })
                } else AppNotificationScreen(model, request.eventId, onOpenChat = { chat = it },
                    onOpenTicket = { ticket = it },
                    onOpenOrders = { id -> AppNotificationCoordinator.close(); onOpenOrders(id) },
                    onOpenSupport = { AppNotificationCoordinator.close(); onOpenSupport() })
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun AppNotificationScreen(model: AppNotificationViewModel, initialEvent: String?, onOpenChat: (ChatSummary) -> Unit,
    onOpenOrders: (String) -> Unit, onOpenSupport: () -> Unit, onOpenTicket: (SupportTicket) -> Unit) {
    val state by model.state.collectAsStateWithLifecycle()
    var filter by remember { mutableStateOf("all") }
    var filterMenu by remember { mutableStateOf(false) }
    val filters = listOf("all" to "Alle", "unread" to "Ungelesen", "chats" to "Chats", "orders" to "Bestellungen", "support" to "Support")
    val visibleItems = state.items.filter { filter == "all" || if (filter == "unread") !it.read else it.category == filter }
    val context = LocalContext.current
    var permissionRefresh by remember { mutableIntStateOf(0) }
    LifecycleEventEffect(Lifecycle.Event.ON_RESUME) { permissionRefresh++ }
    val requestPermission = rememberLauncherForActivityResult(ActivityResultContracts.RequestPermission()) {
        permissionRefresh++; AppNotificationCoordinator.syncDevice()
    }
    val shouldRequest = remember(permissionRefresh) { NotificationPermissionCoordinator.shouldRequestInContext(context) }
    val open: (String) -> Unit = { id -> model.open(id) { target ->
        val chat = target.chat
        if (chat != null) onOpenChat(chat) else if (target.type == "order") onOpenOrders(target.reference)
        else if (target.support != null) onOpenTicket(target.support) else onOpenSupport()
    } }
    LaunchedEffect(model) { model.load() }
    var initialConsumed by remember(initialEvent) { mutableStateOf(false) }
    LaunchedEffect(state.loaded, state.busy, initialEvent) {
        if (state.loaded && !state.busy && !initialConsumed && initialEvent != null) { initialConsumed = true; open(initialEvent) }
    }
    Scaffold(topBar = { TopAppBar(title = { Text("Benachrichtigungen") }, navigationIcon = {
        IconButton(onClick = AppNotificationCoordinator::close) { Icon(Icons.Default.Close, "Schließen") }
    }, actions = { IconButton(onClick = { model.load() }, enabled = !state.busy) { Icon(Icons.Default.Refresh, "Aktualisieren") } }) }) { padding ->
        LazyColumn(Modifier.fillMaxSize().padding(padding), contentPadding = PaddingValues(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            item {
                Text(if (state.enabled) "Versand freigegeben. Die Systemerlaubnis und deine Kategorien gelten zusätzlich."
                    else "Der neue Versand ist noch nicht freigegeben. Hier gespeicherte Einstellungen aktivieren keinen Serverversand.", style = MaterialTheme.typography.bodySmall)
                TextButton(onClick = {
                    if (shouldRequest) {
                        NotificationPermissionCoordinator.markRequested(context)
                        requestPermission.launch(Manifest.permission.POST_NOTIFICATIONS)
                    } else NotificationPermissionCoordinator.openNotificationSettings(context)
                }) { Text(if (shouldRequest) "Mitteilungen erlauben" else "Mitteilungen in Android verwalten") }
            }
            state.error?.let { message -> item { DirectChatNotice(message) } }
            item { Text("Was möchtest du erhalten?", style = MaterialTheme.typography.titleMedium) }
            listOf("chats", "orders", "support").forEach { category -> item {
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    Text(when (category) { "chats" -> "Chats & Kontaktanfragen"; "orders" -> "Bestellungen & Zahlungen"; else -> "Support-Antworten" }, Modifier.weight(1f))
                    Switch(checked = state.preferences[category] == true, onCheckedChange = { model.change(category, it) }, enabled = state.loaded && !state.busy)
                }
            } }
            item {
                Button(onClick = model::save, enabled = state.loaded && !state.busy && state.hasUnsavedPreferences) { Text("Einstellungen speichern") }
                if (state.hasUnsavedPreferences) {
                    Text("Ungespeicherte Kategorieänderungen", style = MaterialTheme.typography.labelSmall)
                    TextButton(onClick = model::discardPreferences, enabled = !state.busy) { Text("Änderungen verwerfen") }
                }
                state.feedback?.let { Text(it) }
                Text("Erinnerungen bleiben bei deinen Aufgaben. Werbung und Releases werden nicht automatisch aktiviert. Vorschauen bleiben neutral.", style = MaterialTheme.typography.bodySmall)
            }
            item { Text("Deine Benachrichtigungen", style = MaterialTheme.typography.titleMedium) }
            item {
                Box {
                    TextButton(onClick = { filterMenu = true }) { Text("Verlauf: ${filters.first { it.first == filter }.second}") }
                    DropdownMenu(expanded = filterMenu, onDismissRequest = { filterMenu = false }) {
                        filters.forEach { (key, label) -> DropdownMenuItem(text = { Text(label) }, onClick = { filter = key; filterMenu = false }) }
                    }
                }
                Text("${state.items.count { !it.read }} ungelesen in ${state.items.size} geladenen Einträgen.", style = MaterialTheme.typography.labelSmall)
            }
            if (state.busy) item { CircularProgressIndicator() }
            if (state.loaded && state.items.isEmpty()) item { Text("Noch keine Benachrichtigungen.") }
            if (state.loaded && state.items.isNotEmpty() && visibleItems.isEmpty()) item {
                Text("Keine passenden Einträge geladen. Weitere Einträge können auf der nächsten Seite liegen.", style = MaterialTheme.typography.bodySmall)
            }
            items(visibleItems, key = { it.id }) { item ->
                OutlinedCard(onClick = { open(item.id) }, enabled = !state.busy, modifier = Modifier.fillMaxWidth()) {
                    Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                        Row(Modifier.fillMaxWidth()) {
                            Text(item.title + if (item.read) "" else " · Neu", style = MaterialTheme.typography.titleMedium, modifier = Modifier.weight(1f))
                            if (!item.read) IconButton(onClick = { model.markRead(item.id) }, enabled = !state.busy) {
                                Icon(Icons.Default.CheckCircle, "Als gelesen markieren")
                            }
                        }
                        Text(item.body, style = MaterialTheme.typography.bodyMedium)
                        Text(DateFormat.getDateTimeInstance(DateFormat.SHORT, DateFormat.SHORT).format(Date(item.createdAt)), style = MaterialTheme.typography.labelSmall)
                    }
                }
            }
            if (state.before != null) item { TextButton(onClick = { model.load(true) }, enabled = !state.busy) { Text("Weitere laden") } }
        }
    }
}
