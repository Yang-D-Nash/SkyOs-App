package com.nash.skyos.ui.component

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.AutoAwesome
import androidx.compose.material.icons.filled.Bolt
import androidx.compose.material.icons.filled.Close
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.ui.model.AiAgentIntentKind
import com.nash.skyos.ui.model.AiChatIntent
import com.nash.skyos.ui.theme.skydownAccentMystic

/**
 * KI-Seite, ein Chat (Phase 9): zeigt über dem Eingabefeld den erkannten Weg (iOS: `AIIntentChip`).
 * Antippen schaltet für diesen Entwurf auf normalen Text zurück – nichts geschieht ungefragt.
 */
@Composable
fun AiIntentChip(intent: AiChatIntent, onRevertToText: () -> Unit, modifier: Modifier = Modifier) {
    val accent = if (intent is AiChatIntent.Agent) MaterialTheme.colorScheme.skydownAccentMystic() else MaterialTheme.colorScheme.primary
    val label = when (intent) {
        AiChatIntent.Text -> stringResource(R.string.ai_intent_text)
        AiChatIntent.Image -> stringResource(R.string.ai_intent_image)
        is AiChatIntent.Agent -> when (intent.kind) {
            AiAgentIntentKind.Task -> stringResource(R.string.ai_intent_agent_task)
            AiAgentIntentKind.Note -> stringResource(R.string.ai_intent_agent_note)
            AiAgentIntentKind.Reminder -> stringResource(R.string.ai_intent_agent_reminder)
            AiAgentIntentKind.Briefing -> stringResource(R.string.ai_intent_agent_briefing)
        }
    }
    Row(
        modifier = modifier.clip(RoundedCornerShape(50)).background(accent.copy(alpha = 0.14f))
            .clickable(onClick = onRevertToText).padding(horizontal = 12.dp, vertical = 7.dp).testTag("ai.intent.chip"),
        horizontalArrangement = Arrangement.spacedBy(6.dp), verticalAlignment = Alignment.CenterVertically,
    ) {
        SkydownAnimatedIcon(if (intent is AiChatIntent.Agent) Icons.Default.Bolt else Icons.Default.AutoAwesome, null, Modifier.size(14.dp), tint = accent)
        Text(label, style = MaterialTheme.typography.labelMedium, color = accent)
        Icon(Icons.Default.Close, stringResource(R.string.ai_intent_revert_hint), Modifier.size(12.dp), tint = accent.copy(alpha = 0.7f))
    }
}
