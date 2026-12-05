package com.nash.skyos.ui.screen

import androidx.activity.compose.BackHandler
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.ui.text.input.KeyboardType
import com.nash.skyos.model.catalog.MerchPriceAmount
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.platform.LocalSoftwareKeyboardController
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import androidx.lifecycle.ViewModel
import androidx.lifecycle.ViewModelProvider
import androidx.lifecycle.ViewModelStore
import androidx.lifecycle.ViewModelStoreOwner
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import com.nash.skyos.data.FirestoreMerchPriceGateway
import com.nash.skyos.data.MerchPriceEditorRepository
import com.nash.skyos.ui.component.SkydownWorkspaceHeader
import com.nash.skyos.ui.component.SkydownCinemaHorizon
import com.nash.skyos.ui.component.BrandActionButton
import com.nash.skyos.ui.component.SkydownAtmosphereWorld
import com.nash.skyos.ui.component.SkydownFeedbackTone
import com.nash.skyos.ui.component.SkydownPremiumStatePanel
import com.nash.skyos.ui.component.SkydownPremiumTextField
import com.nash.skyos.ui.component.skydownAtmosphereBackground
import com.nash.skyos.ui.viewmodel.MerchPriceEditorViewModel
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R

@Composable
fun MerchPriceEditorDialog(productId: String, onClose: (Boolean) -> Unit) {
    val focus = LocalFocusManager.current
    val keyboard = LocalSoftwareKeyboardController.current
    val owner = remember(productId) { object : ViewModelStoreOwner { override val viewModelStore = ViewModelStore() } }
    DisposableEffect(owner) { onDispose { owner.viewModelStore.clear() } }
    val factory = remember(productId) { object : ViewModelProvider.Factory {
        @Suppress("UNCHECKED_CAST") override fun <T : ViewModel> create(modelClass: Class<T>): T =
            MerchPriceEditorViewModel(productId, MerchPriceEditorRepository(FirestoreMerchPriceGateway())) as T
    } }
    val model: MerchPriceEditorViewModel = viewModel(viewModelStoreOwner = owner, factory = factory, key = productId)
    val state by model.state.collectAsStateWithLifecycle()
    var confirmation by remember { mutableStateOf<String?>(null) }
    var committed by remember(productId) { mutableStateOf(false) }
    var showsPrivateCosts by remember(productId) { mutableStateOf(false) }
    LaunchedEffect(state.saved) { if (state.saved) committed = true }
    val saving = state.busy && state.window != null
    fun close() { if (!saving) { if (state.dirty) confirmation = "close" else onClose(committed || state.saved) } }
    val scheme = MaterialTheme.colorScheme
    val moneyKeyboard = KeyboardOptions(keyboardType = KeyboardType.Decimal)
    Dialog(onDismissRequest = { close() }, properties = DialogProperties(usePlatformDefaultWidth = false,
        decorFitsSystemWindows = false, dismissOnBackPress = false)) {
        BackHandler { close() }
        Surface(Modifier.fillMaxSize()) {
            LazyColumn(Modifier.fillMaxSize().skydownAtmosphereBackground(world = SkydownAtmosphereWorld.Shop)
                .safeDrawingPadding().imePadding(), contentPadding = PaddingValues(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                item {
                    TextButton(onClick = { close() }, enabled = !saving) { Text(stringResource(R.string.auth_close)) }
                    SkydownCinemaHorizon(world = SkydownAtmosphereWorld.Shop)
                    SkydownWorkspaceHeader(section = "Shop · Preise & Kosten", title = "Preise & private Kosten",
                        message = state.window?.name ?: "Vollständiger Serverstand erforderlich", world = SkydownAtmosphereWorld.Shop)
                    Text(stringResource(R.string.merch_price_editor_dialog_customer_prices_are_gross), style = MaterialTheme.typography.bodySmall)
                }
                if (state.busy) item { SkydownPremiumStatePanel(title = "Serverabgleich läuft", body = "Bitte auf die Bestätigung warten. Bei einem Konflikt bleibt der Entwurf erhalten.", loading = true) }
                if (state.window == null) state.error?.let { message -> item { SkydownPremiumStatePanel(title = "Aktion nicht bestätigt", body = message, tone = SkydownFeedbackTone.Error) } }
                val window = state.window
                val draft = state.draft
                val editable = !state.busy && !state.saved && !state.invalidated
                if (window != null && draft != null && !state.invalidated) {
                    item {
                        Text(stringResource(R.string.merch_price_editor_dialog_customer_price, window.currency), style = MaterialTheme.typography.titleMedium)
                        SkydownPremiumTextField(draft.gross, { text -> model.edit { it.copy(gross = text) } }, label = "Grundpreis brutto (${window.currency})",
                            enabled = editable, keyboardOptions = moneyKeyboard, modifier = Modifier.fillMaxWidth())
                        Text(stringResource(R.string.merch_price_editor_dialog_at_most_two_decimal), style = MaterialTheme.typography.bodySmall)
                        if (draft.variants.isNotEmpty()) TextButton(onClick = { confirmation = "apply" },
                            enabled = editable && runCatching { MerchPriceAmount.minor(draft.gross) }.isSuccess) { Text(stringResource(R.string.merch_price_editor_dialog_apply_base_price_to)) }
                    }
                    item {
                        com.nash.skyos.ui.component.VideoDisclosureSection("Private Basiskosten (optional)", showsPrivateCosts, { showsPrivateCosts = !showsPrivateCosts }) {
                        Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
                        Text(stringResource(R.string.merch_price_editor_dialog_owner_only, window.costCurrency), style = MaterialTheme.typography.titleMedium)
                        SkydownPremiumTextField(draft.unitCost, { text -> model.edit { it.copy(unitCost = text) } }, label = "Interne Stückkosten (${window.costCurrency}, optional)", enabled = editable, keyboardOptions = moneyKeyboard, modifier = Modifier.fillMaxWidth())
                        SkydownPremiumTextField(draft.minimumContribution, { text -> model.edit { it.copy(minimumContribution = text) } }, label = "Mindestdeckungsbeitrag (${window.costCurrency}, optional)", enabled = editable, keyboardOptions = moneyKeyboard, modifier = Modifier.fillMaxWidth())
                        Text(stringResource(R.string.merch_price_editor_dialog_empty_unknown_0_explicitly), style = MaterialTheme.typography.bodySmall)
                        }
                        }
                    }
                    items(draft.variants, key = { it.id }) { row ->
                        Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                            Text(row.label, style = MaterialTheme.typography.titleMedium)
                            Text(if (row.sellable) "Variantenfreigabe gespeichert · Produktstatus und Bestand gelten zusätzlich" else "Variante gesperrt · Preis allein gibt nicht frei", style = MaterialTheme.typography.bodySmall)
                            SkydownPremiumTextField(row.gross, { text -> model.edit { it.copy(variants = it.variants.map { value -> if (value.id == row.id) value.copy(gross = text) else value }) } },
                                label = "Variantenpreis brutto (${row.currency})", enabled = editable, keyboardOptions = moneyKeyboard, modifier = Modifier.fillMaxWidth())
                            SkydownPremiumTextField(row.cost, { text -> model.edit { it.copy(variants = it.variants.map { value -> if (value.id == row.id) value.copy(cost = text) else value }) } },
                                label = "Private Stückkosten (${window.costCurrency}, optional)", enabled = editable, keyboardOptions = moneyKeyboard, modifier = Modifier.fillMaxWidth())
                        }
                    }
                    item {
                        state.error?.let { SkydownPremiumStatePanel(title = "Aktion nicht bestätigt", body = it, tone = SkydownFeedbackTone.Error) }
                        if (state.dirty) SkydownPremiumStatePanel(title = "Preis-/Kostenentwurf geändert", body = "Erst bestätigtes Speichern übernimmt die Angaben.", tone = SkydownFeedbackTone.Warning)
                        if (state.saved) SkydownPremiumStatePanel(title = "Preise und Kosten gespeichert", body = "Öffentliche Preise und private Kosten wurden gemeinsam bestätigt. Für weitere Änderungen zuerst neu laden.", tone = SkydownFeedbackTone.Success)
                        BrandActionButton("Änderungen speichern", { focus.clearFocus(force = true); keyboard?.hide(); model.save() }, scheme.primary, enabled = editable && state.dirty,
                            isLoading = saving, modifier = Modifier.fillMaxWidth())
                    }
                }
                item { TextButton(onClick = { if (state.dirty) confirmation = "reload" else model.reload() }, enabled = !state.busy && !state.invalidated) { Text(stringResource(R.string.merch_price_editor_dialog_reload_saved_state)) } }
            }
        }
        confirmation?.let { action -> AlertDialog(onDismissRequest = { confirmation = null },
            title = { Text(if (action == "apply") "Variantenpreise im Entwurf ersetzen?" else "Ungespeicherte Eingaben verwerfen?") },
            text = { Text(if (action == "apply") "Nur Varianten in der Grundpreiswährung werden übernommen. Speichern ist ein separater Schritt."
                else "Bei unklarer Speicherantwort zuerst den Serverstand prüfen. Neu laden verwirft deinen lokalen Entwurf.") },
            confirmButton = { TextButton(onClick = { confirmation = null; when (action) {
                "apply" -> model.applyBaseToVariants(); "reload" -> model.discardAndReload(); else -> onClose(committed || state.saved)
            } }) { Text(if (action == "apply") "Im Entwurf übernehmen" else "Verwerfen") } },
            dismissButton = { TextButton(onClick = { confirmation = null }) { Text(stringResource(R.string.video_action_cancel)) } }) }
    }
}
