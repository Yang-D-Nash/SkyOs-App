package com.nash.skyos.ui.component

import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.HelpOutline
import androidx.compose.material.icons.filled.AccountCircle
import androidx.compose.material.icons.filled.CreditCard
import androidx.compose.material.icons.filled.GridView
import androidx.compose.material.icons.filled.NotificationsNone
import androidx.compose.material.icons.filled.Palette
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.selected
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle
import com.nash.skyos.ui.theme.SkydownSectionTitleTextStyle

private val SettingsPersonalArea.titleResource get() = when (this) {
    SettingsPersonalArea.Profile -> R.string.settings_personal_profile
    SettingsPersonalArea.Membership -> R.string.settings_personal_membership
    SettingsPersonalArea.Notifications -> R.string.settings_personal_notifications
    SettingsPersonalArea.Appearance -> R.string.settings_personal_appearance
    SettingsPersonalArea.Help -> R.string.settings_personal_help
}
private val SettingsPersonalArea.contextResource get() = when (this) {
    SettingsPersonalArea.Profile -> R.string.settings_personal_context_profile
    SettingsPersonalArea.Membership -> R.string.settings_personal_context_membership
    SettingsPersonalArea.Notifications -> R.string.settings_personal_context_notifications
    SettingsPersonalArea.Appearance -> R.string.settings_personal_context_appearance
    SettingsPersonalArea.Help -> R.string.settings_personal_context_help
}
private val SettingsPersonalArea.icon get() = when (this) {
    SettingsPersonalArea.Profile -> Icons.Default.AccountCircle
    SettingsPersonalArea.Membership -> Icons.Default.CreditCard
    SettingsPersonalArea.Notifications -> Icons.Default.NotificationsNone
    SettingsPersonalArea.Appearance -> Icons.Default.Palette
    SettingsPersonalArea.Help -> Icons.AutoMirrored.Filled.HelpOutline
}

@Composable
fun settingsPersonalTitle(selection: SettingsPersonalArea): String = stringResource(selection.titleResource)

/** Context only. This menu cannot save, grant permissions or switch account. */
@Composable
fun SettingsPersonalMenu(selection: SettingsPersonalArea, contextKey: Long, onSelect: (SettingsPersonalArea) -> Unit) {
    var expanded by remember(selection, contextKey) { mutableStateOf(false) }
    val menuInteraction = remember { MutableInteractionSource() }
    val currentArea = settingsPersonalTitle(selection)
    Box {
        IconButton(
            onClick = { expanded = true },
            interactionSource = menuInteraction,
            modifier = Modifier.skydownPressable(menuInteraction)
                .testTag("settings.personal.choose")
                .semantics { stateDescription = currentArea },
        ) {
            Icon(Icons.Default.GridView, stringResource(R.string.settings_personal_choose))
        }
        DropdownMenu(expanded = expanded, onDismissRequest = { expanded = false }) {
            SettingsPersonalArea.entries.forEach { area ->
                DropdownMenuItem(text = { Text(stringResource(area.titleResource)) },
                    leadingIcon = { Icon(area.icon, null) },
                    modifier = Modifier.semantics { selected = selection == area },
                    onClick = { expanded = false; onSelect(area) })
            }
        }
    }
}

@Composable
fun SettingsPersonalContextHeader(selection: SettingsPersonalArea) {
    Row(Modifier.fillMaxWidth().padding(vertical = SkydownUiTokens.stackSpacingMicro).testTag("settings.personal.context"),
        horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
        Icon(selection.icon, null, Modifier.size(21.dp), tint = MaterialTheme.colorScheme.primary)
        Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
            Text(stringResource(selection.titleResource), style = SkydownSectionTitleTextStyle,
                modifier = Modifier.semantics { heading() })
            Text(stringResource(selection.contextResource), style = SkydownBodyCaptionTextStyle,
                color = MaterialTheme.colorScheme.onSurfaceVariant)
        }
    }
}
