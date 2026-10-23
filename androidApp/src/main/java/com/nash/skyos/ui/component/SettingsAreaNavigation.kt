package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.*
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ExpandMore
import androidx.compose.material.icons.filled.Check
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.selected

/** iOS settings root menu: readable at large text; no role authority in UI. */
@Composable
fun SettingsAreaNavigation(selection: Int, signedIn: Boolean, owner: Boolean, onSelect: (Int) -> Unit) {
    var open by remember { mutableStateOf(false) }
    val labels = listOf(stringResource(R.string.settings_root_personal),
        stringResource(R.string.settings_root_studio), stringResource(R.string.settings_root_command))
    Column(Modifier.fillMaxWidth().testTag("settings.area_navigation"), verticalArrangement = Arrangement.spacedBy(4.dp)) {
        Box {
            TextButton(onClick = { open = true }, modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp)) {
                Text(labels[selection.coerceIn(0, 2)], modifier = Modifier.weight(1f), style = MaterialTheme.typography.titleMedium)
                Icon(Icons.Default.ExpandMore, contentDescription = null)
            }
            DropdownMenu(expanded = open, onDismissRequest = { open = false }) {
                labels.forEachIndexed { index, label ->
                    if (index == 0 || index == 1 && signedIn || index == 2 && owner) {
                        DropdownMenuItem(text = { Text(label) },
                            modifier = Modifier.semantics { selected = selection == index },
                            trailingIcon = { if (selection == index) Icon(Icons.Default.Check, contentDescription = null) },
                            onClick = { onSelect(index); open = false })
                    }
                }
            }
        }
        Text(stringResource(when (selection) {
            1 -> R.string.settings_area_tools_detail
            2 -> R.string.settings_area_owner_detail
            else -> R.string.settings_area_account_detail
        }), style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
    }
}
