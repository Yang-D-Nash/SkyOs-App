package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.size
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.skydown.shared.model.MerchSizeGuide
import com.skydown.shared.model.MerchSizeGuideRow
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R

/** Existing guide structure is preserved; no invented measurements or verification date. */
@Composable
fun MerchSizeGuideMaintenance(guide: MerchSizeGuide?, busy: Boolean, onChange: (MerchSizeGuide) -> Unit,
    onReset: (() -> Unit)? = null) {
    var expanded by rememberSaveable { mutableStateOf(false) }
    VideoDisclosureSection("Größentabelle · cm", expanded, { expanded = !expanded }) {
        Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
            if (guide == null) {
                var sizes by rememberSaveable { mutableStateOf("") }
                var labels by rememberSaveable { mutableStateOf("") }
                Text(stringResource(R.string.merch_size_guide_maintenance_create_the_table_structure))
                OutlinedTextField(sizes, { sizes = it }, label = { Text(stringResource(R.string.merch_size_guide_maintenance_sizes_one_per_line)) },
                    enabled = !busy, minLines = 2, modifier = Modifier.fillMaxWidth())
                OutlinedTextField(labels, { labels = it }, label = { Text(stringResource(R.string.merch_size_guide_maintenance_measuring_points_one_per)) },
                    enabled = !busy, minLines = 2, modifier = Modifier.fillMaxWidth())
                val sizeList = sizes.lines().map(String::trim).filter(String::isNotEmpty)
                val labelList = labels.lines().map(String::trim).filter(String::isNotEmpty)
                val valid = sizeList.size in 1..10 && labelList.size in 1..12 &&
                    sizeList.all { it.length <= 40 } && labelList.all { it.length <= 80 } &&
                    sizeList.map { it.lowercase(java.util.Locale.ROOT) }.distinct().size == sizeList.size &&
                    labelList.map { it.lowercase(java.util.Locale.ROOT) }.distinct().size == labelList.size
                TextButton(onClick = {
                    onChange(MerchSizeGuide("cm", sizeList, labelList.map {
                        MerchSizeGuideRow(it, List(sizeList.size) { "" })
                    }, "", ""))
                }, enabled = !busy && valid) { Text(stringResource(R.string.merch_size_guide_maintenance_prepare_empty_table)) }
            } else {
                onReset?.let { reset -> TextButton(onClick = reset, enabled = !busy) { Text(stringResource(R.string.merch_size_guide_maintenance_reset_unsaved_table_changes)) } }
                Text(stringResource(R.string.merch_size_guide_maintenance_existing_sizes, guide.sizes.joinToString(" · ")))
                Text(stringResource(R.string.merch_size_guide_maintenance_only_apply_verified_manufacturer))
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
                        }, label = { Text(stringResource(R.string.merch_size_guide_maintenance_cm, size, row.label)) }, singleLine = true,
                            enabled = !busy, modifier = Modifier.fillMaxWidth())
                    }
                }
                OutlinedTextField(guide.note, { onChange(guide.copy(note = it)) }, label = { Text(stringResource(R.string.merch_size_guide_maintenance_measuring_note)) },
                    enabled = !busy, modifier = Modifier.fillMaxWidth())
                OutlinedTextField(guide.verifiedOn, { onChange(guide.copy(verifiedOn = it)) }, label = { Text(stringResource(R.string.merch_size_guide_maintenance_checked_on)) },
                    enabled = !busy, modifier = Modifier.fillMaxWidth())
                if (!guide.isValid) Text(stringResource(R.string.merch_size_guide_maintenance_table_incomplete_or_invalid), color = MaterialTheme.colorScheme.error)
            }
        }
    }
}
