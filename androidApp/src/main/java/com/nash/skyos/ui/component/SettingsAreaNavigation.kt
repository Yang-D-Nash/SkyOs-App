package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.nash.skyos.R

/** iOS settings root menu: readable at large text; no role authority in UI. */
@Composable
fun SettingsAreaNavigation(selection: Int, signedIn: Boolean, owner: Boolean, onSelect: (Int) -> Unit) {
    val labels = listOf(stringResource(R.string.settings_root_personal),
        stringResource(R.string.settings_root_studio), stringResource(R.string.settings_root_command))
    Column(Modifier.fillMaxWidth().testTag("settings.area_navigation"), verticalArrangement = Arrangement.spacedBy(4.dp)) {
        com.nash.skyos.ui.help.AppQuickStartEntry()
        val areas = listOf(0) + (if (signedIn) listOf(1) else emptyList()) + (if (signedIn && owner) listOf(2) else emptyList())
        val visibleSelection = selection.takeIf { it in areas } ?: 0
        val largeText = LocalDensity.current.fontScale >= 1.5f
        // Nur eine Wahl (Gast) = keine Wahl: kein Auswahlkasten, keine Erklärung (iOS gleich, Audit 04.12.).
        // Eine Zeile Textsegmente statt Kachelraster (Premium-Audit 04.12., wie iOS); große Schrift untereinander.
        if (areas.size > 1) {
        if (largeText) Column(verticalArrangement = Arrangement.spacedBy(SettingsAreaTokens.gap.dp)) {
            areas.forEach { index -> SettingsAreaButton(labels[index], visibleSelection == index) { onSelect(index) } }
        } else Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(SettingsAreaTokens.gap.dp)) {
            areas.forEach { index -> SettingsAreaButton(labels[index], visibleSelection == index, Modifier.weight(1f)) { onSelect(index) } }
        }
        Text(stringResource(when (visibleSelection) {
            1 -> R.string.settings_area_tools_detail
            2 -> R.string.settings_area_owner_detail
            else -> R.string.settings_area_account_detail
        }), style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
        }
    }
}
