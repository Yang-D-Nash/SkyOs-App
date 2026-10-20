package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Notifications
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.nash.skyos.R

/** System authorization is displayed, not simulated by an application toggle. */
@Composable
fun SettingsNotificationCard(enabled: Boolean, onManage: () -> Unit) {
    Column(verticalArrangement = Arrangement.spacedBy(12.dp),
        modifier = Modifier.testTag("settings.notifications.status")) {
        SectionHeader(stringResource(R.string.settings_notifications_title))
        Icon(Icons.Default.Notifications, contentDescription = null,
            tint = MaterialTheme.colorScheme.primary)
        Text(stringResource(if (enabled) R.string.settings_notifications_system_allowed
            else R.string.settings_notifications_system_disabled),
            style = MaterialTheme.typography.titleMedium)
        Text(stringResource(R.string.settings_notifications_system_detail),
            style = MaterialTheme.typography.bodyMedium,
            color = MaterialTheme.colorScheme.onSurfaceVariant)
        TextButton(onClick = onManage, modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp)
            .testTag("settings.notifications.action")) {
            Text(stringResource(R.string.settings_notifications_system_manage))
        }
    }
}
