package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R

@Composable
fun CartContactDraftCard(saved: Boolean, busy: Boolean, message: String?, onSave: () -> Unit,
    onRestore: () -> Unit, onRemove: () -> Unit) {
    var confirm by remember { mutableStateOf<String?>(null) }
    var expanded by rememberSaveable { mutableStateOf(false) }
    val action = confirm
    if (action != null) AlertDialog(onDismissRequest = { confirm = null },
        title = { Text(when (action) { "save" -> "Angaben auf diesem Gerät merken?"; "restore" -> "Gesicherte Angaben übernehmen?"; else -> "Lokale Sicherung löschen?" }) },
        text = { Text(when (action) {
            "save" -> "Kontakt und Lieferadresse werden verschlüsselt nur für dieses Konto auf diesem Gerät gesichert. Eine vorhandene Kopie wird ersetzt. Keine Zahlungsdaten oder Bestellungen werden gespeichert."
            "restore" -> "Die aktuellen Kontakt- und Adressfelder werden durch deine gesicherte Auswahl ersetzt. Bitte vor dem Kauf prüfen."
            else -> "Nur die gespeicherten Kontakt- und Adressdaten auf diesem Gerät werden gelöscht. Aktuelle Eingaben, Warenkorb und Bestellungen bleiben erhalten."
        }) },
        confirmButton = { TextButton(onClick = {
            confirm = null
            when (action) { "save" -> onSave(); "restore" -> onRestore(); else -> onRemove() }
        }, enabled = !busy) { Text(stringResource(R.string.shop_admin_confirm_action)) } },
        dismissButton = { TextButton(onClick = { confirm = null }) { Text(stringResource(R.string.video_action_cancel)) } })
    SkydownCard(appearance = SkydownPanelAppearance.Quiet) {
        VideoDisclosureSection("Kontakt & Lieferadresse merken", expanded, { expanded = !expanded }) {
        Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Text(stringResource(R.string.cart_contact_draft_card_optional_tied_to_your))
            message?.let { Text(it, style = MaterialTheme.typography.bodySmall) }
            TextButton(onClick = { confirm = "save" }, enabled = !busy, modifier = Modifier.fillMaxWidth()) { Text(stringResource(R.string.cart_contact_draft_card_save_current_details)) }
            if (saved) {
                TextButton(onClick = { confirm = "restore" }, enabled = !busy, modifier = Modifier.fillMaxWidth()) { Text(stringResource(R.string.cart_contact_draft_card_apply_saved_details)) }
                TextButton(onClick = { confirm = "remove" }, enabled = !busy, modifier = Modifier.fillMaxWidth()) { Text(stringResource(R.string.cart_contact_draft_card_delete_local_backup)) }
            }
        }
        }
    }
}
