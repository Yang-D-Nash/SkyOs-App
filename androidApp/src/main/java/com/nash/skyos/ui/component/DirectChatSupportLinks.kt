package com.nash.skyos.ui.component

import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.size
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.KeyboardArrowRight
import androidx.compose.material.icons.automirrored.outlined.HelpOutline
import androidx.compose.material.icons.outlined.Flag
import androidx.compose.material.icons.outlined.Inbox
import androidx.compose.material.icons.outlined.MoveToInbox
import androidx.compose.material.icons.outlined.QuestionAnswer
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.unit.dp

/** Premium-Audit 04.12.: Zeilen mit Symbol, Text und Chevron wie auf iOS – keine nackten Textbuttons, keine Kästen. */
@Composable
fun DirectChatSupportLinks(canSupport: Boolean, owner: Boolean,
    onFAQ: () -> Unit, onSupport: (String) -> Unit, onModeration: () -> Unit) {
    Column {
        DirectChatInfoRow("FAQ-Helfer · sofortige App-Hilfe", Icons.AutoMirrored.Outlined.HelpOutline, onFAQ)
        DirectChatInfoRow("Kontakt & Support", Icons.Outlined.QuestionAnswer) { onSupport("listMine") }
        if (canSupport) DirectChatInfoRow("Support-Arbeitsplatz", Icons.Outlined.MoveToInbox) { onSupport("assigned") }
        if (owner) DirectChatInfoRow("Support-Eingang", Icons.Outlined.Inbox) { onSupport("queue") }
        if (owner) DirectChatInfoRow("Chat-Meldungen & Betrieb", Icons.Outlined.Flag, onModeration)
    }
}

@Composable
private fun DirectChatInfoRow(title: String, icon: ImageVector, onClick: () -> Unit) {
    val interaction = remember { MutableInteractionSource() }
    Row(Modifier.fillMaxWidth().heightIn(min = 52.dp)
        .skydownPressable(interaction)
        .clickable(interactionSource = interaction, indication = null, role = Role.Button, onClick = onClick),
        verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(14.dp)) {
        Icon(icon, contentDescription = null, tint = MaterialTheme.colorScheme.primary, modifier = Modifier.size(22.dp))
        Text(title, style = MaterialTheme.typography.bodyLarge, color = MaterialTheme.colorScheme.onSurface,
            modifier = Modifier.weight(1f))
        Icon(Icons.AutoMirrored.Filled.KeyboardArrowRight, contentDescription = null,
            tint = MaterialTheme.colorScheme.onSurfaceVariant, modifier = Modifier.size(20.dp))
    }
}
