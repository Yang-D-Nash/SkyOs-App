package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.only
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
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
import com.nash.skyos.data.MerchMaintenanceCategory
import java.util.UUID

/** Creates only hidden, unsellable products; never treats missing costs as zero. */
@Composable
fun MerchDraftCreation(categories: List<MerchMaintenanceCategory>, busy: Boolean, error: String?,
    onCreate: (String, String, String, List<String>, List<String>, String) -> Unit) {
    var open by rememberSaveable { mutableStateOf(false) }
    var id by rememberSaveable { mutableStateOf("") }
    var name by rememberSaveable { mutableStateOf("") }
    var description by rememberSaveable { mutableStateOf("") }
    var colors by rememberSaveable { mutableStateOf("") }
    var sizes by rememberSaveable { mutableStateOf("") }
    var categoryId by rememberSaveable { mutableStateOf("") }
    var categoryMenu by remember { mutableStateOf(false) }
    var submitted by remember { mutableStateOf(false) }
    var discard by remember { mutableStateOf(false) }
    LaunchedEffect(busy, error) {
        if (submitted && !busy) {
            if (error == null) { open = false }
            submitted = false
        }
    }
    Button(onClick = {
        id = "draft-${UUID.randomUUID()}"; name = ""; description = ""; colors = ""; sizes = ""; categoryId = ""; open = true
    }, enabled = !busy, modifier = Modifier.fillMaxWidth()) { Text("Neues Piece anlegen") }
    if (discard) AlertDialog(onDismissRequest = { discard = false }, title = { Text("Entwurf verwerfen?") },
        confirmButton = { TextButton(onClick = { discard = false; open = false }) { Text("Verwerfen") } },
        dismissButton = { TextButton(onClick = { discard = false }) { Text("Weiter bearbeiten") } })
    if (open) {
        val dismiss = { if (name.isNotBlank() || description.isNotBlank() || colors.isNotBlank() || sizes.isNotBlank() || categoryId.isNotBlank()) discard = true else open = false }
        AlertDialog(onDismissRequest = { if (!busy) dismiss() }, title = { Text("Neues Piece · Entwurf") },
            text = { Column(Modifier.heightIn(max = 440.dp).verticalScroll(rememberScrollState()), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                Text("Startet ausgeblendet und unverkäuflich. Preise, Kosten, Bilder und Freigaben müssen anschließend gepflegt werden.")
                OutlinedTextField(name, { name = it }, label = { Text("Produktname") }, enabled = !busy)
                OutlinedTextField(description, { description = it }, label = { Text("Beschreibung") }, enabled = !busy, minLines = 2)
                OutlinedTextField(colors, { colors = it }, label = { Text("Farben · eine pro Zeile") }, enabled = !busy, minLines = 2)
                OutlinedTextField(sizes, { sizes = it }, label = { Text("Größen · eine pro Zeile") }, enabled = !busy, minLines = 2)
                Text("Für jede Farbe wird jede eingegebene Größe angelegt. Nur tatsächlich angebotene Kombinationen vorbereiten.")
                Box {
                    OutlinedButton(onClick = { categoryMenu = true }, enabled = !busy) {
                        Text(categories.firstOrNull { it.id == categoryId }?.name ?: "Kategorie wählen · optional")
                    }
                    DropdownMenu(categoryMenu, { categoryMenu = false }) {
                        DropdownMenuItem(text = { Text("Keine Kategorie") }, onClick = { categoryId = ""; categoryMenu = false })
                        categories.forEach { category -> DropdownMenuItem(text = { Text(category.name) },
                            onClick = { categoryId = category.id; categoryMenu = false }) }
                    }
                }
                error?.let { Text(it, color = MaterialTheme.colorScheme.error) }
                if (busy) LinearProgressIndicator(Modifier.fillMaxWidth())
            } },
            confirmButton = { TextButton(onClick = {
                submitted = true
                onCreate(id, name, description, colors.lines().map(String::trim).filter(String::isNotEmpty),
                    sizes.lines().map(String::trim).filter(String::isNotEmpty), categoryId)
            }, enabled = !busy && name.isNotBlank() && colors.isNotBlank() && sizes.isNotBlank()) { Text("Entwurf anlegen") } },
            dismissButton = { TextButton(onClick = dismiss, enabled = !busy) { Text("Abbrechen") } })
    }
}
