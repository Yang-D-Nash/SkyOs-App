package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Delete
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R

@Composable
internal fun AiConversationActiveSessionEditor(activeTitle: String, renameDraft: String, accent: Color,
    enabled: Boolean, onRenameDraftChanged: (String) -> Unit, onRename: () -> Boolean, onDelete: () -> Unit) {
    var renameResult by remember { mutableStateOf<Boolean?>(null) }
    var reportedDraft by remember { mutableStateOf("") }
    LaunchedEffect(renameDraft) { if (renameDraft != reportedDraft) renameResult = null }
    Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro)) {
        Text(stringResource(R.string.ai_active_chat), style = MaterialTheme.typography.labelMedium, color = accent)
        SkydownPremiumTextField(value = renameDraft, onValueChange = onRenameDraftChanged,
            label = stringResource(R.string.ai_active_chat), modifier = Modifier.fillMaxWidth(),
            enabled = enabled, singleLine = true, supportingText = activeTitle)
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill, Alignment.End),
            verticalAlignment = Alignment.CenterVertically) {
            BrandActionButton(text = stringResource(R.string.ai_action_delete), onClick = onDelete,
                accent = MaterialTheme.colorScheme.error, icon = Icons.Default.Delete,
                filled = false, compact = true, enabled = enabled)
            BrandActionButton(text = stringResource(R.string.ai_action_rename), onClick = {
                val applied = onRename()
                reportedDraft = if (applied) renameDraft.trim() else renameDraft
                renameResult = applied
            },
                accent = accent, compact = true, enabled = enabled && renameDraft.trim().isNotBlank())
        }
        renameResult?.let { AiConversationRenameFeedback(it) }
    }
}
