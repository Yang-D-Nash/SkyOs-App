package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Edit
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import com.nash.skyos.ui.theme.SkydownSectionTitleTextStyle
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R

/** Orientation only. Does not claim presence or read/unread counts. */
@Composable
fun DirectChatInboxHeader(canCompose: Boolean, compact: Boolean = false, onCompose: () -> Unit) {
    if (compact) {
        Text(stringResource(R.string.direct_chat_inbox_header_your_conversations), style = SkydownSectionTitleTextStyle,
            color = MaterialTheme.colorScheme.onSurface, modifier = Modifier.padding(16.dp).semantics { heading() })
        return
    }
    SkydownWorldSectionHeader(section = "Chats", title = stringResource(R.string.direct_chat_inbox_header_your_conversations),
        message = "Du entscheidest, welche Anfragen du annimmst. Hilfe und Support findest du direkt darunter.",
        world = SkydownAtmosphereWorld.Connection) {
        BrandActionButton("Neues Gespräch", onCompose, MaterialTheme.colorScheme.primary,
            icon = Icons.Default.Edit, enabled = canCompose,
            modifier = Modifier.fillMaxWidth().testTag("chat.inbox.compose"))
    }
}
