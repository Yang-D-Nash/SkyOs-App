package com.nash.skyos.ui.screen

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.MaterialTheme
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
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import com.nash.skyos.model.StoreProductConfiguration
import com.nash.skyos.model.StoreProductEditorState
import com.nash.skyos.ui.component.BrandActionButton
import com.nash.skyos.ui.component.SkydownAtmosphereWorld
import com.nash.skyos.ui.component.SkydownPremiumStatePanel
import com.nash.skyos.ui.component.SkydownPremiumTextField
import com.nash.skyos.ui.component.SkydownUiTokens
import com.nash.skyos.ui.component.SkydownWorkspaceHeader
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R

/** Values and explicit callbacks only; no provider, auth or database ownership. */
@Composable internal fun StoreProductConfigurationPanel(state: StoreProductEditorState,
    onEdit: (StoreProductConfiguration) -> Unit, onLoad: (Boolean) -> Unit, onSave: () -> Unit) {
    var confirmsReload by remember { mutableStateOf(false) }
    val enabled = !state.busy && !state.invalidated
    LaunchedEffect(Unit) { if (state.loaded == null && state.message == null) onLoad(false) }
    Column(Modifier.fillMaxWidth().padding(vertical = 14.dp), verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
        SkydownWorkspaceHeader(section = "Owner · Abo-Konfiguration", title = "Storeprodukte & Abos",
            message = "Eingetragene Kennungen sind kein Nachweis für gültige Storeprodukte, Preise oder erfolgreiche Käufe. Hier werden keine Abos gekauft oder gekündigt.", world = SkydownAtmosphereWorld.Administration)
        if (state.loaded != null) {
            Text(if (state.dirty) "Entwurf geändert · noch nicht gespeichert" else "Geladener Serverstand", style = MaterialTheme.typography.bodySmall)
            SettingsToggleRow("KI-Abo-Freigabe", "Nur aktivieren, wenn Storeprodukte und serverseitige Prüfung fertig sind.", state.draft.enabled,
                { onEdit(state.draft.copy(enabled = it)) }, enabled = enabled)
            StoreProductConfiguration.fields.forEachIndexed { index, key ->
                SkydownPremiumTextField(state.draft.values[key].orEmpty(), { onEdit(state.draft.copy(values = state.draft.values + (key to it))) },
                    label = StoreProductConfiguration.labels[index], enabled = enabled, modifier = Modifier.fillMaxWidth(),
                    keyboardOptions = KeyboardOptions(keyboardType = if (key == "iosAppAppleId") KeyboardType.Number else KeyboardType.Ascii))
            }
            state.draft.issue?.let { Text(it, style = MaterialTheme.typography.bodySmall) }
            BrandActionButton("Konfiguration speichern", onSave, MaterialTheme.colorScheme.primary, enabled = state.canSave, isLoading = state.busy, modifier = Modifier.fillMaxWidth())
        }
        if (state.busy) SkydownPremiumStatePanel(title = "Serverabgleich läuft", body = "Bitte auf die Bestätigung warten.", loading = true)
        state.message?.let { Text(it, style = MaterialTheme.typography.bodySmall) }
        TextButton(onClick = { if (state.dirty) confirmsReload = true else onLoad(false) }, enabled = enabled) { Text(stringResource(R.string.chat_administration_reload_server_status)) }
    }
    if (confirmsReload) AlertDialog(onDismissRequest = { confirmsReload = false }, title = { Text(stringResource(R.string.store_product_configuration_panel_replace_draft_with_server)) },
        confirmButton = { TextButton(onClick = { confirmsReload = false; onLoad(true) }, enabled = enabled) { Text(stringResource(R.string.store_product_configuration_panel_discard_draft_and_reload)) } },
        dismissButton = { TextButton(onClick = { confirmsReload = false }) { Text(stringResource(R.string.project_draft_keep)) } })
}
