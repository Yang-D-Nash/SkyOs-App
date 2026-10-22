package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.skydown.shared.model.MerchSizeGuide

/** Existing guide structure is preserved; no invented measurements or verification date. */
@Composable
fun MerchSizeGuideMaintenance(guide: MerchSizeGuide?, busy: Boolean, onChange: (MerchSizeGuide) -> Unit) {
    var expanded by rememberSaveable { mutableStateOf(false) }
    VideoDisclosureSection("Größentabelle · cm", expanded, { expanded = !expanded }) {
        Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
            if (guide == null) {
                Text("Keine Größentabelle hinterlegt. Die Tabellenanlage folgt separat; Maße werden nicht automatisch erfunden.")
            } else {
                Text("Vorhandene Größen: ${guide.sizes.joinToString(" · ")}")
                Text("Nur geprüfte Herstellermaße übernehmen. Das Prüfdatum wird nicht automatisch aktualisiert.")
                guide.rows.forEachIndexed { rowIndex, row ->
                    Text(row.label, style = MaterialTheme.typography.titleMedium)
                    guide.sizes.forEachIndexed { columnIndex, size ->
                        OutlinedTextField(row.values.getOrElse(columnIndex) { "" }, { value ->
                            val values = guide.sizes.indices.map { index ->
                                if (index == columnIndex) value else row.values.getOrElse(index) { "" }
                            }
                            onChange(guide.copy(rows = guide.rows.mapIndexed { index, existing ->
                                if (index == rowIndex) existing.copy(values = values) else existing
                            }))
                        }, label = { Text("$size · ${row.label} (cm)") }, singleLine = true,
                            enabled = !busy, modifier = Modifier.fillMaxWidth())
                    }
                }
                OutlinedTextField(guide.note, { onChange(guide.copy(note = it)) }, label = { Text("Messhinweis") },
                    enabled = !busy, modifier = Modifier.fillMaxWidth())
                OutlinedTextField(guide.verifiedOn, { onChange(guide.copy(verifiedOn = it)) }, label = { Text("Geprüft am") },
                    enabled = !busy, modifier = Modifier.fillMaxWidth())
                if (!guide.isValid) Text("Tabelle unvollständig oder ungültig. Vor dem Speichern korrigieren.", color = MaterialTheme.colorScheme.error)
            }
        }
    }
}
