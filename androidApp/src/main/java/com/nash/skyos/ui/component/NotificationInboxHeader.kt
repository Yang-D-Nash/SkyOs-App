package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.padding
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.ui.theme.SkydownSectionTitleTextStyle

/** No guessed permission state or unread totals. */
@Composable
fun NotificationInboxHeader(compact: Boolean) {
    if (compact) Text(stringResource(R.string.notifications_inbox_title), style = SkydownSectionTitleTextStyle,
        color = MaterialTheme.colorScheme.onSurface, modifier = Modifier.padding(16.dp).semantics { heading() })
    else SkydownWorldSectionHeader(section = "Inbox", title = stringResource(R.string.notifications_inbox_title),
        message = stringResource(R.string.notifications_inbox_subtitle), world = SkydownAtmosphereWorld.Connection) {}
}
