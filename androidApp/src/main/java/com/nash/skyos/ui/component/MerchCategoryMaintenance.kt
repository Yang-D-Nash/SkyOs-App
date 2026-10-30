package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.only
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Checkbox
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.MaterialTheme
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

/** Category metadata only. No destructive delete or implicit product changes. */
@Composable
fun MerchCategoryMaintenance(categories: List<MerchMaintenanceCategory>, busy: Boolean,
    error: String?, onSave: (MerchMaintenanceCategory, Boolean) -> Unit) {
    var expanded by rememberSaveable { mutableStateOf(false) }
    var selected by remember { mutableStateOf<MerchMaintenanceCategory?>(null) }
    var creating by remember { mutableStateOf(false) }
    var name by rememberSaveable { mutableStateOf("") }
    var subtitle by rememberSaveable { mutableStateOf("") }
    var image by rememberSaveable { mutableStateOf("") }
    var order by rememberSaveable { mutableStateOf("0") }
    var visible by rememberSaveable { mutableStateOf(false) }
    var submitted by remember { mutableStateOf(false) }
    var confirmDiscard by remember { mutableStateOf(false) }
    val dirty = selected?.let { it.name != name || it.subtitle != subtitle || it.imageURL != image ||
        it.sortOrder.toString() != order || it.visible != visible } == true
    LaunchedEffect(busy, error, categories) {
        if (submitted && !busy) {
            if (error == null) selected = null
            submitted = false
        }
    }
    fun open(category: MerchMaintenanceCategory, isNew: Boolean) {
        selected = category; creating = isNew; name = category.name; subtitle = category.subtitle
        image = category.imageURL; order = category.sortOrder.toString(); visible = category.visible
    }
    VideoDisclosureSection("Kategorien pflegen · ${categories.size}", expanded, { expanded = !expanded }) {
        Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
            TextButton(onClick = { open(MerchMaintenanceCategory(UUID.randomUUID().toString(), "", false), true) }, enabled = !busy) {
                Text("Kategorie anlegen")
            }
            categories.forEach { category ->
                TextButton(onClick = { open(category, false) }, enabled = !busy, modifier = Modifier.fillMaxWidth()) {
                    Text("${category.sortOrder} · ${category.name}" + if (!category.visible) " · Entwurf" else "")
                }
            }
        }
    }
    if (confirmDiscard) AlertDialog(onDismissRequest = { confirmDiscard = false },
        title = { Text("Änderungen verwerfen?") },
        confirmButton = { TextButton(onClick = { confirmDiscard = false; selected = null }) { Text("Verwerfen") } },
        dismissButton = { TextButton(onClick = { confirmDiscard = false }) { Text("Weiter bearbeiten") } })
    selected?.let { original ->
        val dismiss = { if (dirty) confirmDiscard = true else selected = null }
        AlertDialog(onDismissRequest = { if (!busy) dismiss() }, title = { Text(if (creating) "Neue Kategorie" else "Kategorie bearbeiten") },
            text = {
                Column(verticalArrangement = Arrangement.spacedBy(8.dp), modifier = Modifier
                    .heightIn(max = 420.dp).then(Modifier.verticalCategoryScroll())) {
                    OutlinedTextField(name, { name = it }, label = { Text("Name") }, enabled = !busy)
                    OutlinedTextField(subtitle, { subtitle = it }, label = { Text("Beschreibung") }, enabled = !busy)
                    OutlinedTextField(image, { image = it }, label = { Text("HTTPS-Bildadresse") }, enabled = !busy)
                    OutlinedTextField(order, { order = it }, label = { Text("Sortierung · kleinere Zahl zuerst") }, enabled = !busy)
                    Row {
                        Checkbox(visible, { visible = it }, enabled = !busy && (creating || !original.visible))
                        Text("Sichtbar im Shop")
                    }
                    if (!creating && original.visible) Text("Ausblenden und Löschen folgen mit Referenzprüfung.")
                    error?.let { Text(it, color = MaterialTheme.colorScheme.error) }
                    if (busy) LinearProgressIndicator(Modifier.fillMaxWidth())
                }
            },
            confirmButton = { TextButton(onClick = {
                submitted = true
                onSave(original.copy(name = name, subtitle = subtitle, imageURL = image,
                    sortOrder = order.toIntOrNull() ?: -1, visible = visible), creating)
            }, enabled = !busy && name.isNotBlank() && (order.toIntOrNull() ?: -1) in 0..100000 && (dirty || creating)) { Text("Speichern") } },
            dismissButton = { TextButton(onClick = dismiss, enabled = !busy) { Text("Abbrechen") } })
    }
}

@Composable
private fun Modifier.verticalCategoryScroll(): Modifier =
    this.then(Modifier.verticalScroll(androidx.compose.foundation.rememberScrollState()))
