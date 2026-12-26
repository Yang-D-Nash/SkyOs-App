package com.nash.skyos.ui.screen

import androidx.activity.compose.BackHandler
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.safeDrawing
import androidx.compose.foundation.layout.windowInsetsPadding
import androidx.compose.foundation.layout.imePadding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Save
import androidx.compose.material.icons.filled.Refresh
import androidx.compose.material.icons.filled.Close
import com.nash.skyos.ui.component.FulfillmentContextCard
import com.nash.skyos.ui.component.FulfillmentCustomerPreview
import com.nash.skyos.ui.component.FulfillmentJourneyCard
import com.nash.skyos.ui.component.FulfillmentEditorSection
import com.nash.skyos.ui.model.FulfillmentJourneyPresentation
import com.nash.skyos.ui.component.BrandActionButton
import com.nash.skyos.ui.component.skydownAtmosphereBackground
import com.nash.skyos.ui.component.SkydownAtmosphereWorld
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.platform.LocalSoftwareKeyboardController
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.Alignment
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import androidx.lifecycle.ViewModel
import androidx.lifecycle.ViewModelProvider
import androidx.lifecycle.ViewModelStore
import androidx.lifecycle.ViewModelStoreOwner
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import com.nash.skyos.ui.viewmodel.ManualFulfillmentViewModel
import com.nash.skyos.ui.viewmodel.ManualFulfillmentFeedback
import com.nash.skyos.ui.model.ManualFulfillmentEditorAction
import com.nash.skyos.ui.model.ManualFulfillmentEditorContext
import com.nash.skyos.ui.model.ManualFulfillmentEditorIntent
import com.nash.skyos.ui.component.SkydownPremiumStatePanel
import com.nash.skyos.ui.component.SkydownFeedbackTone
import java.util.UUID
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R

@Composable
fun ManualFulfillmentDialog(orderID: String, onClose: () -> Unit) {
    val focus = LocalFocusManager.current
    val keyboard = LocalSoftwareKeyboardController.current
    fun endEditing() { focus.clearFocus(force = true); keyboard?.hide() }
    val owner = remember(orderID) { object : ViewModelStoreOwner { override val viewModelStore = ViewModelStore() } }
    DisposableEffect(owner) { onDispose { owner.viewModelStore.clear() } }
    val factory = remember(orderID) { object : ViewModelProvider.Factory {
        @Suppress("UNCHECKED_CAST")
        override fun <T : ViewModel> create(modelClass: Class<T>): T = ManualFulfillmentViewModel(orderID) as T
    } }
    val model: ManualFulfillmentViewModel = viewModel(viewModelStoreOwner = owner, key = "manual-$orderID", factory = factory)
    val state by model.state.collectAsStateWithLifecycle()
    val editorContext = remember(orderID, model) { ManualFulfillmentEditorContext(orderID, UUID.randomUUID().toString()) }
    val currentContext by rememberUpdatedState(editorContext)
    val currentModel by rememberUpdatedState(model)
    var confirmation by remember(editorContext) { mutableStateOf<ManualFulfillmentEditorAction?>(null) }
    var showCosts by remember(editorContext) { mutableStateOf(false) }
    LaunchedEffect(state.invalidated) {
        if (state.invalidated) { confirmation = null; showCosts = false }
    }
    fun close() {
        val latest = currentModel.state.value
        if (editorContext != currentContext || latest.busy) return
        endEditing()
        if (latest.dirty && !latest.invalidated) confirmation = ManualFulfillmentEditorAction(editorContext, ManualFulfillmentEditorIntent.Close)
        else onClose()
    }
    Dialog(onDismissRequest = { close() }, properties = DialogProperties(usePlatformDefaultWidth = false, dismissOnBackPress = false, decorFitsSystemWindows = false)) {
        BackHandler { close() }
        Surface(modifier = Modifier.fillMaxSize().windowInsetsPadding(WindowInsets.safeDrawing), color = androidx.compose.ui.graphics.Color.Transparent) {
            Column(Modifier.fillMaxSize().skydownAtmosphereBackground(world = SkydownAtmosphereWorld.Shop).imePadding()) {
                Row(Modifier.fillMaxWidth().padding(horizontal = 20.dp, vertical = 8.dp), verticalAlignment = Alignment.CenterVertically) {
                    Text(stringResource(R.string.fulfillment_context_title), style = MaterialTheme.typography.titleMedium, modifier = Modifier.weight(1f))
                    IconButton(onClick = { close() }, enabled = !state.busy) { Icon(Icons.Default.Close, stringResource(R.string.common_close)) }
                }
                Column(Modifier.weight(1f).verticalScroll(rememberScrollState()).padding(20.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                    FulfillmentContextCard(orderID)
                    FulfillmentJourneyCard(FulfillmentJourneyPresentation(state.saved?.status, state.draft.status, state.loaded))
                    if (state.busy) SkydownPremiumStatePanel(title = "Serverabgleich läuft",
                        body = "Bitte warte auf die Rückmeldung. Diese Ansicht löst keine neue PODpartner-Bestellung aus.", loading = true)
                    if (!state.invalidated) {
                        @Composable fun field(label: String, value: String, keyboard: KeyboardType = KeyboardType.Ascii, change: (String) -> Unit) {
                            com.nash.skyos.ui.component.SkydownPremiumTextField(value, change, label = label, modifier = Modifier.fillMaxWidth(),
                                enabled = state.loaded && !state.busy, singleLine = true, keyboardOptions = KeyboardOptions(keyboardType = keyboard))
                        }
                        FulfillmentEditorSection("Manuelle PODpartner-Abwicklung") {
                            com.nash.skyos.ui.component.ManualFulfillmentStatusPicker(state.draft.status, state.saved?.status, state.loaded && !state.busy) { value -> model.edit { it.copy(status = value) } }
                            field("PODpartner-Bestellnummer", state.draft.reference) { value -> model.edit { it.copy(reference = value) } }
                            Text(stringResource(R.string.manual_fulfillment_dialog_first_check_the_external),
                                style = com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle)
                        }
                        FulfillmentEditorSection("Versand") {
                            com.nash.skyos.ui.component.ManualFulfillmentCarrierPicker(state.draft.carrier, state.loaded && !state.busy) { value -> model.edit { it.copy(carrier = value) } }
                            field("Sendungsnummer", state.draft.tracking) { value -> model.edit { it.copy(tracking = value) } }
                            field("Tracking-Link (HTTPS)", state.draft.trackingURL, KeyboardType.Uri) { value -> model.edit { it.copy(trackingURL = value) } }
                        }
                        FulfillmentCustomerPreview(com.nash.skyos.data.ManualFulfillmentPresentation.title(state.draft.status), state.draft.tracking)
                        FulfillmentEditorSection("Tatsächliche Lieferantenkosten") {
                            com.nash.skyos.ui.component.VideoDisclosureSection(title = stringResource(R.string.shop_manual_merch_fulfillment_editor_edit_private_costs_optional), expanded = showCosts,
                                onToggle = { showCosts = !showCosts }) {
                                Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
                                    field("Kostenwährung (z. B. EUR)", state.draft.currency) { value -> model.edit { it.copy(currency = value) } }
                                    field("Produktion", state.draft.production, KeyboardType.Decimal) { value -> model.edit { it.copy(production = value) } }
                                    field("Lieferantenversand", state.draft.shipping, KeyboardType.Decimal) { value -> model.edit { it.copy(shipping = value) } }
                                    field("Weitere Kosten / Abgaben", state.draft.other, KeyboardType.Decimal) { value -> model.edit { it.copy(other = value) } }
                                    Text(stringResource(R.string.manual_fulfillment_dialog_empty_unknown_0_explicitly),
                                        style = com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle)
                                }
                            }
                        }
                        if (state.loaded && state.dirty) SkydownPremiumStatePanel(title = "Änderungen noch nicht dokumentiert",
                            body = "Status, Sendungsnummer und Kosten sind bisher nur dein Entwurf. Erst bestätigtes Speichern aktualisiert die Bestellung.",
                            tone = SkydownFeedbackTone.Warning)
                        if (!state.loaded && !state.busy) SkydownPremiumStatePanel(title = "Bearbeitung noch nicht verfügbar",
                            body = "Prüfe Verbindung, Owner-Berechtigung und Serverfreigabe. Bei unklarer Speicherantwort zuerst den Serverstand neu laden, nicht erneut beim Lieferanten bestellen.",
                            tone = SkydownFeedbackTone.Warning)
                    }
                    state.message?.takeUnless { state.feedback == ManualFulfillmentFeedback.Success && state.dirty }?.let { SkydownPremiumStatePanel(
                        title = when (state.feedback) {
                            ManualFulfillmentFeedback.Information -> "Serverstand"
                            ManualFulfillmentFeedback.Success -> "Änderungen dokumentiert"
                            ManualFulfillmentFeedback.Error -> "Bearbeitung prüfen"
                        }, body = it,
                        tone = when (state.feedback) {
                            ManualFulfillmentFeedback.Information -> SkydownFeedbackTone.Neutral
                            ManualFulfillmentFeedback.Success -> SkydownFeedbackTone.Success
                            ManualFulfillmentFeedback.Error -> SkydownFeedbackTone.Error
                        },
                    ) }
                    if (!state.invalidated) {
                        BrandActionButton("Änderungen dokumentieren", onClick = { endEditing(); model.save() }, accent = MaterialTheme.colorScheme.primary,
                            icon = Icons.Default.Save, enabled = state.loaded && !state.busy && state.dirty, modifier = Modifier.fillMaxWidth())
                        BrandActionButton("Gespeicherten Stand neu laden", onClick = {
                            endEditing()
                            if (state.dirty) confirmation = ManualFulfillmentEditorAction(editorContext, ManualFulfillmentEditorIntent.Reload)
                            else model.load()
                        },
                            accent = MaterialTheme.colorScheme.primary, icon = Icons.Default.Refresh, filled = false, enabled = !state.busy, modifier = Modifier.fillMaxWidth())
                        com.nash.skyos.ui.component.ManualFulfillmentHistorySection(state.history, state.historyBusy,
                            state.historyMessage, !state.busy, model::refreshHistory)
                        com.nash.skyos.ui.component.ManualFulfillmentNotificationSection(state.notification, state.notificationBusy,
                            state.notificationMessage, !state.busy, model::refreshNotificationStatus)
                    }
                }
            }
        }
        if (confirmation != null && !state.invalidated) AlertDialog(
            onDismissRequest = { confirmation = null }, title = { Text(stringResource(R.string.manual_fulfillment_dialog_discard_entries)) },
            text = { Text(stringResource(R.string.manual_fulfillment_dialog_unsaved_changes_will_be)) },
            confirmButton = { TextButton(onClick = {
                val pending = confirmation
                confirmation = null
                val latest = currentModel.state.value
                val action = ManualFulfillmentEditorAction.consume(pending, currentContext, latest.busy, latest.invalidated) ?: return@TextButton
                endEditing()
                when (action) {
                    ManualFulfillmentEditorIntent.Close -> onClose()
                    ManualFulfillmentEditorIntent.Reload -> currentModel.load()
                }
            }, enabled = !state.busy && !state.invalidated) { Text(stringResource(R.string.settings_membership_ops_reject)) } },
            dismissButton = { TextButton(onClick = { confirmation = null }) { Text(stringResource(R.string.video_action_cancel)) } },
        )
    }
}
