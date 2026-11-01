package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.size
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Notifications
import androidx.compose.material.icons.filled.NotificationsOff
import androidx.compose.material.icons.automirrored.filled.OpenInNew
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.OutlinedButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.nash.skyos.R

/** System authorization is displayed, not simulated by an application toggle. */
@Composable
fun SettingsNotificationCard(enabled: Boolean, onManage: () -> Unit) {
    val interaction = remember { MutableInteractionSource() }
    Column(verticalArrangement = Arrangement.spacedBy(12.dp),
        modifier = Modifier.testTag("settings.notifications.status")) {
        SectionHeader(stringResource(R.string.settings_notifications_title))
        com.nash.skyos.ui.screen.AppNotificationSettingsEntry()
        SkydownPremiumStatePanel(
            title = stringResource(if (enabled) R.string.settings_notifications_system_allowed else R.string.settings_notifications_system_disabled),
            body = stringResource(R.string.settings_notifications_system_detail),
            icon = if (enabled) Icons.Default.Notifications else Icons.Default.NotificationsOff,
            modifier = Modifier.semantics { liveRegion = LiveRegionMode.Polite },
            tone = if (enabled) SkydownFeedbackTone.Neutral else SkydownFeedbackTone.Warning,
        )
        Text("Die Systemerlaubnis allein bestätigt keinen Pushversand. Deine Kategorien und die Serverfreigabe gelten zusätzlich.",
            style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
        OutlinedButton(onClick = onManage, interactionSource = interaction,
            modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp).skydownPressable(interaction)
            .testTag("settings.notifications.action")) {
            Text(stringResource(R.string.settings_notifications_system_manage), modifier = Modifier.weight(1f))
            Icon(Icons.AutoMirrored.Filled.OpenInNew, contentDescription = null, modifier = Modifier.size(18.dp))
        }
    }
}
