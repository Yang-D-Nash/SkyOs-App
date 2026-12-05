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
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.nash.skyos.data.MerchMaintenanceCategory
import java.util.UUID
import kotlinx.coroutines.launch
import com.nash.skyos.model.catalog.CatalogCreateReceipt
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R

/** Creates only hidden, unsellable products; never treats missing costs as zero. */
@Composable
fun MerchDraftCreation(categories: List<MerchMaintenanceCategory>, busy: Boolean, error: String?,
    onCreate: suspend (String, String, String, List<String>, List<String>, String) -> Boolean) {
    var open by rememberSaveable { mutableStateOf(false) }
    var id by rememberSaveable { mutableStateOf("") }
    var name by rememberSaveable { mutableStateOf("") }
    var description by rememberSaveable { mutableStateOf("") }
    var colors by rememberSaveable { mutableStateOf("") }
    var sizes by rememberSaveable { mutableStateOf("") }
    var categoryId by rememberSaveable { mutableStateOf("") }
    var categoryMenu by remember { mutableStateOf(false) }
    var submitted by remember { mutableStateOf(false) }
    val scope = rememberCoroutineScope()
    var discard by remember { mutableStateOf(false) }
    Button(onClick = {
        if (busy || submitted) return@Button
        id = "draft-${UUID.randomUUID()}"; name = ""; description = ""; colors = ""; sizes = ""; categoryId = ""; open = true
    }, enabled = !busy && !submitted, modifier = Modifier.fillMaxWidth()) { Text(stringResource(R.string.merch_draft_creation_create_new_piece)) }
    if (discard) AlertDialog(onDismissRequest = { discard = false }, title = { Text(stringResource(R.string.merch_draft_creation_discard_draft)) },
        confirmButton = { TextButton(onClick = { discard = false; open = false }) { Text(stringResource(R.string.settings_membership_ops_reject)) } },
        dismissButton = { TextButton(onClick = { discard = false }) { Text(stringResource(R.string.project_draft_keep)) } })
    if (open) {
        val locked = busy || submitted
        val dismiss = { if (name.isNotBlank() || description.isNotBlank() || colors.isNotBlank() || sizes.isNotBlank() || categoryId.isNotBlank()) discard = true else open = false }
        AlertDialog(onDismissRequest = { if (!locked) dismiss() }, title = { Text(stringResource(R.string.merch_draft_creation_new_piece_draft)) },
            text = { Column(Modifier.heightIn(max = 440.dp).verticalScroll(rememberScrollState()), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                Text(stringResource(R.string.merch_draft_creation_starts_hidden_and_not))
                OutlinedTextField(name, { name = it }, label = { Text(stringResource(R.string.merch_draft_creation_product_name)) }, enabled = !locked)
                OutlinedTextField(description, { description = it }, label = { Text(stringResource(R.string.merch_draft_creation_description)) }, enabled = !locked, minLines = 2)
                OutlinedTextField(colors, { colors = it }, label = { Text(stringResource(R.string.merch_draft_creation_colors_one_per_line)) }, enabled = !locked, minLines = 2)
                OutlinedTextField(sizes, { sizes = it }, label = { Text(stringResource(R.string.merch_draft_creation_sizes_one_per_line)) }, enabled = !locked, minLines = 2)
                Text(stringResource(R.string.merch_draft_creation_every_entered_size_is))
                Box {
                    OutlinedButton(onClick = { categoryMenu = true }, enabled = !locked) {
                        Text(categories.firstOrNull { it.id == categoryId }?.name ?: "Kategorie wählen · optional")
                    }
                    DropdownMenu(categoryMenu, { categoryMenu = false }) {
                        DropdownMenuItem(text = { Text(stringResource(R.string.merch_draft_creation_no_category)) }, onClick = { categoryId = ""; categoryMenu = false })
                        categories.forEach { category -> DropdownMenuItem(text = { Text(category.name) },
                            onClick = { categoryId = category.id; categoryMenu = false }) }
                    }
                }
                error?.let { Text(it, color = MaterialTheme.colorScheme.error) }
                if (locked) LinearProgressIndicator(Modifier.fillMaxWidth())
            } },
            confirmButton = { TextButton(onClick = {
                if (busy || submitted) return@TextButton
                submitted = true
                val submittedId = id; val savedName = name; val savedDescription = description
                val savedColors = colors.lines().map(String::trim).filter(String::isNotEmpty)
                val savedSizes = sizes.lines().map(String::trim).filter(String::isNotEmpty); val savedCategory = categoryId
                val create = onCreate
                scope.launch {
                    try { if (CatalogCreateReceipt.mayClose(submittedId, id, create(submittedId, savedName, savedDescription, savedColors, savedSizes, savedCategory))) open = false }
                    finally { submitted = false }
                }
            }, enabled = !locked && name.isNotBlank() && colors.isNotBlank() && sizes.isNotBlank()) { Text(stringResource(R.string.merch_draft_creation_create_draft)) } },
            dismissButton = { TextButton(onClick = dismiss, enabled = !locked) { Text(stringResource(R.string.video_action_cancel)) } })
    }
}
