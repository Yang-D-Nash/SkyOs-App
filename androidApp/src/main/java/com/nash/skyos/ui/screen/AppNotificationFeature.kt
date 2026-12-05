package com.nash.skyos.ui.screen
import com.nash.skyos.ui.component.SkydownAnimatedIcon
import com.nash.skyos.ui.component.NotificationInboxHeader
import com.nash.skyos.ui.component.skydownAtmosphereBackground
import com.nash.skyos.ui.component.SkydownAtmosphereWorld
import com.nash.skyos.ui.component.skydownTopBarColors
import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.expandVertically
import androidx.compose.animation.shrinkVertically
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.saveable.rememberSaveableStateHolder
import com.nash.skyos.ui.component.skydownTween
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R
import com.nash.skyos.ui.component.BrandActionButton
import androidx.compose.material.icons.filled.ExpandMore
import androidx.compose.material.icons.filled.ExpandLess
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.stateDescription
import android.Manifest
import android.os.Build
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.selection.toggleable
import androidx.compose.ui.Alignment
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.clearAndSetSemantics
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
import androidx.compose.material3.AlertDialog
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
import com.nash.skyos.data.AppSessionStore
import com.nash.skyos.data.NotificationPermissionCoordinator
import com.nash.skyos.data.repository.FirebaseAppNotificationRepository
import com.nash.skyos.model.chat.ChatSummary
import com.nash.skyos.model.chat.SupportTicket
import com.nash.skyos.data.repository.FirebaseSupportChatRepository
import com.nash.skyos.ui.viewmodel.SupportChatViewModel
import com.nash.skyos.ui.component.SkydownPremiumStatePanel
import com.nash.skyos.ui.component.SkydownFeedbackTone
import com.nash.skyos.ui.component.skydownSelectionFeedback
import com.nash.skyos.ui.component.rememberSkydownReduceMotion
import com.nash.skyos.ui.component.skydownTween
import com.nash.skyos.ui.component.SkydownMotionTokens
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
fun AppNotificationFeature(uid: String?, directChatModel: (String) -> DirectChatViewModel?,
    onOpenOrders: (String) -> Unit, onOpenSupport: () -> Unit) {
    val request by AppNotificationCoordinator.state.collectAsStateWithLifecycle()
    val sessionEpoch by AppSessionStore.sessionGeneration.collectAsStateWithLifecycle()
    val canonicalUser by AppSessionStore.currentUser.collectAsStateWithLifecycle()
    LifecycleEventEffect(Lifecycle.Event.ON_RESUME) { AppNotificationCoordinator.foreground = true; AppNotificationCoordinator.syncDevice() }
    LifecycleEventEffect(Lifecycle.Event.ON_PAUSE) { AppNotificationCoordinator.foreground = false }
    DisposableEffect(Unit) { onDispose { AppNotificationCoordinator.foreground = false } }
    if (!request.show) return
    Dialog(onDismissRequest = AppNotificationCoordinator::close,
        properties = DialogProperties(usePlatformDefaultWidth = false, decorFitsSystemWindows = false)) {
        Surface(Modifier.fillMaxSize().windowInsetsPadding(WindowInsets.safeDrawing)) {
            if (uid == null || canonicalUser?.id != uid || (request.uid != null && request.uid != uid)) {
                Column(Modifier.padding(24.dp)) {
                    Text(stringResource(R.string.app_notification_feature_please_sign_in), style = MaterialTheme.typography.titleLarge)
                    Text(stringResource(R.string.app_notification_feature_your_notifications_are_only))
                    TextButton(onClick = AppNotificationCoordinator::close) { Text(stringResource(R.string.auth_close)) }
                }
            } else key(uid, sessionEpoch) {
                val lease = remember(uid, sessionEpoch) { AppSessionStore.captureSession(uid) }
                val factory = remember(uid, sessionEpoch) { NotificationFactory {
                    AppNotificationViewModel(FirebaseAppNotificationRepository(uid)) { lease?.let(AppSessionStore::isCurrent) == true }
                } }
                val model: AppNotificationViewModel = androidx.lifecycle.viewmodel.compose.viewModel(key = "notifications:$uid:$sessionEpoch", factory = factory)
                val inboxState = rememberSaveableStateHolder()
                DisposableEffect(model, inboxState) {
                    model.beginPresentation()
                    onDispose { model.clearPrivateState(); inboxState.removeState("inbox") }
                }
                var chat by remember { mutableStateOf<ChatSummary?>(null) }
                var ticket by remember { mutableStateOf<SupportTicket?>(null) }
                val selected = chat
                val selectedTicket = ticket
                if (selectedTicket != null) {
                    val supportFactory = remember(uid) { NotificationFactory { SupportChatViewModel(FirebaseSupportChatRepository(uid), "listMine") } }
                    val supportModel: SupportChatViewModel = androidx.lifecycle.viewmodel.compose.viewModel(key = "notification-support:$uid:$sessionEpoch", factory = supportFactory)
                    DisposableEffect(supportModel) { onDispose { supportModel.clearPrivateState() } }
                    SupportChatScreen(supportModel, "listMine", uid, selectedTicket, onClose = { ticket = null })
                } else if (selected != null) {
                    val chatModel = directChatModel(uid)
                    if (chatModel != null) key(chatModel) {
                        DirectChatScreen(chatModel, onOpenSupport = { AppNotificationCoordinator.close(); onOpenSupport() },
                            canSupport = false, isOwner = false, onModeration = {}, initialChat = selected, onClose = { chat = null })
                    }
                } else inboxState.SaveableStateProvider("inbox") { AppNotificationScreen(model, request.eventId, onOpenChat = { chat = it },
                    onOpenTicket = { ticket = it },
                    onOpenOrders = { id -> AppNotificationCoordinator.close(); onOpenOrders(id) },
                    onOpenSupport = { AppNotificationCoordinator.close(); onOpenSupport() }) }
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun AppNotificationScreen(model: AppNotificationViewModel, initialEvent: String?, onOpenChat: (ChatSummary) -> Unit,
    onOpenOrders: (String) -> Unit, onOpenSupport: () -> Unit, onOpenTicket: (SupportTicket) -> Unit) {
    val state by model.state.collectAsStateWithLifecycle()
    val reduceMotion = rememberSkydownReduceMotion()
    var filter by rememberSaveable { mutableStateOf("all") }
    var showsCategories by rememberSaveable { mutableStateOf(false) }
    val filters = listOf("all" to "Alle", "unread" to "Ungelesen", "chats" to "Chats", "orders" to "Bestellungen", "support" to "Support")
    val visibleItems = state.items.filter { filter == "all" || if (filter == "unread") !it.read else it.category == filter }
    val context = LocalContext.current
    var permissionRefresh by remember { mutableIntStateOf(0) }
    LifecycleEventEffect(Lifecycle.Event.ON_RESUME) { permissionRefresh++ }
    val requestPermission = rememberLauncherForActivityResult(ActivityResultContracts.RequestPermission()) {
        permissionRefresh++; AppNotificationCoordinator.syncDevice()
    }
    val shouldRequest = remember(permissionRefresh) { NotificationPermissionCoordinator.shouldRequestInContext(context) }
    val navigate: (com.nash.skyos.model.chat.AppNotificationTarget) -> Unit = { target ->
        val chat = target.chat
        if (chat != null) onOpenChat(chat) else if (target.type == "order") onOpenOrders(target.reference)
        else if (target.support != null) onOpenTicket(target.support) else onOpenSupport()
    }
    val open: (String) -> Unit = { id -> model.open(id, navigate) }
    LaunchedEffect(model) { if (!state.loaded) model.load() }
    var consumedInitialEvent by rememberSaveable { mutableStateOf<String?>(null) }
    LaunchedEffect(state.loaded, state.busy, initialEvent) {
        if (state.loaded && !state.busy && initialEvent != null && consumedInitialEvent != initialEvent) {
            consumedInitialEvent = initialEvent; open(initialEvent)
        }
    }
    state.readWarning?.let { warning ->
        AlertDialog(onDismissRequest = model::cancelPendingTarget, title = { Text(stringResource(R.string.app_notification_feature_read_status_not_confirmed)) },
            text = { Text(warning) }, confirmButton = {
                TextButton(onClick = { model.takePendingTarget()?.let(navigate) }) { Text(stringResource(R.string.app_notification_feature_open_target)) }
            }, dismissButton = { TextButton(onClick = model::cancelPendingTarget) { Text(stringResource(R.string.app_notification_feature_stay_in_overview)) } })
    }
    Scaffold(containerColor = androidx.compose.ui.graphics.Color.Transparent, topBar = { TopAppBar(title = { com.nash.skyos.ui.component.SkydownTopBarTitle(title = stringResource(R.string.settings_notifications_title)) }, colors = skydownTopBarColors(), navigationIcon = {
        IconButton(onClick = AppNotificationCoordinator::close) { Icon(Icons.Default.Close, "Schließen") }
    }, actions = { IconButton(onClick = { model.load() }, enabled = !state.busy && !state.hasUnsavedPreferences) { Icon(Icons.Default.Refresh, "Aktualisieren") } }) }) { padding ->
        LazyColumn(Modifier.fillMaxSize().padding(padding).skydownAtmosphereBackground(world = SkydownAtmosphereWorld.Connection).skydownSelectionFeedback(filter), contentPadding = PaddingValues(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            item { NotificationInboxHeader(compact = state.items.isNotEmpty()) }
            item {
                Text(stringResource(R.string.notifications_inbox_delivery_title), style = MaterialTheme.typography.titleSmall)
                Text(if (!state.loaded) stringResource(R.string.notifications_inbox_delivery_unknown)
                    else if (state.enabled) "Versand freigegeben. Die Systemerlaubnis und deine Kategorien gelten zusätzlich."
                    else "Der neue Versand ist noch nicht freigegeben. Hier gespeicherte Einstellungen aktivieren keinen Serverversand.", style = MaterialTheme.typography.bodySmall)
                TextButton(onClick = {
                    if (shouldRequest && Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                        NotificationPermissionCoordinator.markRequested(context)
                        requestPermission.launch(Manifest.permission.POST_NOTIFICATIONS)
                    } else NotificationPermissionCoordinator.openNotificationSettings(context)
                }) { Text(if (shouldRequest) "Mitteilungen erlauben" else "Mitteilungen in Android verwalten") }
            }
            state.error?.let { message -> item {
                SkydownPremiumStatePanel(title = stringResource(R.string.feedback_state_error), body = message,
                    tone = SkydownFeedbackTone.Error)
                TextButton(onClick = { model.load() }, enabled = !state.busy && !state.hasUnsavedPreferences) { Text(stringResource(R.string.order_action_reload)) }
            } }
            item {
                TextButton(onClick = { showsCategories = !showsCategories }, modifier = Modifier.fillMaxWidth()
                    .semantics { stateDescription = if (showsCategories) "Ausgeklappt" else "Eingeklappt" }) {
                    Text(stringResource(R.string.notifications_inbox_categories))
                    SkydownAnimatedIcon(if (showsCategories) Icons.Default.ExpandLess else Icons.Default.ExpandMore, null)
                }
                AnimatedVisibility(showsCategories, enter = expandVertically(animationSpec = skydownTween(if (reduceMotion) 0 else SkydownMotionTokens.statusEnterDurationMillis)),
                    exit = shrinkVertically(animationSpec = skydownTween(if (reduceMotion) 0 else SkydownMotionTokens.statusEnterDurationMillis))) {
                    Column {
                        listOf("chats", "orders", "support").forEach { category ->
                            Row(Modifier.fillMaxWidth().heightIn(min = 48.dp)
                                .toggleable(state.preferences[category] == true, enabled = state.loaded && !state.busy,
                                    role = Role.Switch, onValueChange = { model.change(category, it) }),
                                horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                                Text(when (category) { "chats" -> "Chats & Kontaktanfragen"; "orders" -> "Bestellungen & Zahlungen"; else -> "Support-Antworten" }, Modifier.weight(1f))
                                Switch(checked = state.preferences[category] == true, onCheckedChange = null,
                                    enabled = state.loaded && !state.busy, modifier = Modifier.clearAndSetSemantics {})
                            }
                        }
                    }
                }
            }
            item {
                if (state.hasUnsavedPreferences) {
                    SkydownPremiumStatePanel(title = "Änderungen noch nicht gespeichert",
                        body = "Die Schalter zeigen deine Auswahl. Erst Speichern übernimmt sie für dein Konto.", tone = SkydownFeedbackTone.Warning)
                    BrandActionButton("Einstellungen speichern", onClick = model::save, accent = MaterialTheme.colorScheme.primary,
                        enabled = state.loaded && !state.busy && state.hasUnsavedPreferences, modifier = Modifier.fillMaxWidth())
                    TextButton(onClick = model::discardPreferences, enabled = !state.busy) { Text(stringResource(R.string.project_draft_discard_action)) }
                } else state.feedback?.let {
                    SkydownPremiumStatePanel(title = it,
                        body = "Deine Kategorien wurden übernommen. Die Systemerlaubnis und Serverfreigabe gelten weiterhin zusätzlich.", tone = SkydownFeedbackTone.Success)
                }
                Text(stringResource(R.string.app_notification_feature_reminders_stay_with_your), style = MaterialTheme.typography.bodySmall)
            }
            item { Text(stringResource(R.string.app_notification_feature_your_notifications), style = MaterialTheme.typography.titleMedium) }
            item {
                com.nash.skyos.ui.component.SkydownEditorChoiceField(label = "Verlauf filtern", value = filter,
                    choices = filters, onChange = { filter = it })
                Text(stringResource(R.string.app_notification_feature_unread_in_loaded_entries, state.items.count { !it.read }, state.items.size), style = MaterialTheme.typography.labelSmall)
            }
            if (state.busy) item {
                SkydownPremiumStatePanel(title = if (state.loaded) "Bitte kurz warten" else "Mitteilungen werden geladen",
                    body = if (state.loaded) "Deine Aktion wird verarbeitet. Bitte nicht mehrfach tippen." else "Deine Einstellungen und der Verlauf werden abgerufen.", loading = true)
            }
            if (state.loaded && !state.busy && state.error == null && state.items.isEmpty()) item {
                SkydownPremiumStatePanel(title = "Noch keine Mitteilungen",
                    body = "Neue Chat-, Bestell- und Supporthinweise erscheinen hier, sobald sie vorliegen.", icon = Icons.Default.Notifications)
            }
            if (state.loaded && !state.busy && state.error == null && state.items.isNotEmpty() && visibleItems.isEmpty()) item {
                SkydownPremiumStatePanel(title = "Keine passenden Einträge geladen",
                    body = "Wähle einen anderen Filter oder lade weitere Einträge, sofern eine nächste Seite verfügbar ist.", icon = Icons.Default.Notifications)
            }
            items(visibleItems, key = { it.id }) { item ->
                OutlinedCard(onClick = { open(item.id) }, enabled = !state.busy, modifier = Modifier.fillMaxWidth().animateItem(
                    fadeInSpec = if (reduceMotion) null else skydownTween(SkydownMotionTokens.statusEnterDurationMillis),
                    placementSpec = if (reduceMotion) null else skydownTween(SkydownMotionTokens.microInteractionMillis),
                    fadeOutSpec = if (reduceMotion) null else skydownTween(SkydownMotionTokens.statusExitDurationMillis),
                )) {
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
            if (state.before != null) item { TextButton(onClick = { model.load(true) }, enabled = !state.busy) { Text(stringResource(R.string.app_notification_feature_load_more)) } }
        }
    }
}
