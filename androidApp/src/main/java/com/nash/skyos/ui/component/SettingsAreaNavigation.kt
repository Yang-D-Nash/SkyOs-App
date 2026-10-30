package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ExpandMore
import androidx.compose.material.icons.filled.Check
import androidx.compose.material.icons.filled.AccountCircle
import androidx.compose.material.icons.filled.Build
import androidx.compose.material.icons.filled.Tune
import androidx.compose.foundation.BorderStroke
import androidx.compose.ui.Alignment
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedCard
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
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
    val labels = listOf(stringResource(R.string.settings_root_personal),
        stringResource(R.string.settings_root_studio), stringResource(R.string.settings_root_command))
    Column(Modifier.fillMaxWidth().testTag("settings.area_navigation"), verticalArrangement = Arrangement.spacedBy(4.dp)) {
        com.nash.skyos.ui.help.AppQuickStartEntry()
        val areas = listOf(0) + (if (signedIn) listOf(1) else emptyList()) + (if (owner) listOf(2) else emptyList())
        val icons = listOf(Icons.Default.AccountCircle, Icons.Default.Build, Icons.Default.Tune)
        val largeText = LocalDensity.current.fontScale >= 1.5f
        BoxWithConstraints(Modifier.fillMaxWidth()) {
            val columns = if (largeText) 1 else ((maxWidth + 8.dp) / 153.dp).toInt().coerceAtLeast(1)
            Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                areas.chunked(columns).forEach { row ->
                    Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        row.forEach { index ->
                            val active = selection == index
                            OutlinedCard(onClick = { onSelect(index) },
                                modifier = Modifier.weight(1f).heightIn(min = 48.dp).semantics { selected = active },
                                colors = CardDefaults.outlinedCardColors(containerColor = MaterialTheme.colorScheme.primary.copy(alpha = if (active) .16f else .04f)),
                                border = BorderStroke(1.dp, MaterialTheme.colorScheme.primary.copy(alpha = if (active) .6f else .12f))) {
                                Row(Modifier.padding(12.dp), verticalAlignment = Alignment.CenterVertically,
                                    horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                    Icon(icons[index], contentDescription = null, modifier = Modifier.size(20.dp))
                                    Text(labels[index], Modifier.weight(1f), style = MaterialTheme.typography.labelLarge)
                                    if (active) Icon(Icons.Default.Check, contentDescription = null, modifier = Modifier.size(18.dp))
                                }
                            }
                        }
                        repeat(columns - row.size) { Spacer(Modifier.weight(1f)) }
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
