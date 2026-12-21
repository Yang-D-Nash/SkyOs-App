package com.nash.skyos.ui.component

import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.Notifications
import androidx.compose.material3.Badge
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.stateDescription
import com.nash.skyos.R
import com.nash.skyos.model.chat.AppNotificationItem
import java.text.DateFormat
import java.util.Date

/** Navigation and read acknowledgement are separate controls, not nested click targets. */
@Composable
internal fun NotificationInboxRow(
    item: AppNotificationItem,
    enabled: Boolean,
    onOpen: () -> Unit,
    onMarkRead: () -> Unit,
    modifier: Modifier = Modifier,
) {
    val unreadLabel = stringResource(R.string.app_notification_feature_unread)
    Column(modifier.fillMaxWidth()) {
        Row(verticalAlignment = Alignment.Top) {
            Column(
                modifier = Modifier.weight(1f)
                    .heightIn(min = SkydownActionTokens.minimumTarget)
                    .clickable(enabled = enabled, role = Role.Button, onClick = onOpen)
                    .semantics { if (!item.read) stateDescription = unreadLabel }
                    .padding(vertical = SkydownUiTokens.stackSpacingDense),
                verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingDense),
            ) {
                Row(
                    horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingDense),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Icon(Icons.Default.Notifications, contentDescription = null,
                        tint = if (item.read) MaterialTheme.colorScheme.onSurfaceVariant else MaterialTheme.colorScheme.primary)
                    Text(item.title, style = MaterialTheme.typography.titleMedium, modifier = Modifier.weight(1f, fill = false))
                    if (!item.read) Badge(containerColor = MaterialTheme.colorScheme.primary)
                }
                Text(item.body, style = MaterialTheme.typography.bodyMedium)
                Text(
                    DateFormat.getDateTimeInstance(DateFormat.SHORT, DateFormat.SHORT).format(Date(item.createdAt)),
                    style = MaterialTheme.typography.labelSmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                )
            }
            if (!item.read) {
                IconButton(onClick = onMarkRead, enabled = enabled, modifier = Modifier.size(SkydownActionTokens.minimumTarget)) {
                    Icon(Icons.Default.CheckCircle, stringResource(R.string.app_notification_feature_mark_read))
                }
            }
        }
        HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
    }
}
