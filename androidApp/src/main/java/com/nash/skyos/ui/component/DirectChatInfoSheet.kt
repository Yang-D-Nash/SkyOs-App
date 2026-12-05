package com.nash.skyos.ui.component

import android.content.Intent
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.nash.skyos.model.chat.ChatProfile
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R

/** Secondary account/help/legal details stay accessible without preceding actual conversations. */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
internal fun DirectChatInfoSheet(profile: ChatProfile?, canSupport: Boolean, owner: Boolean,
    onFAQ: () -> Unit, onSupport: (String) -> Unit, onModeration: () -> Unit, onClose: () -> Unit) {
    val context = LocalContext.current
    // Phase 6: gleiches Sheet-Vokabular wie überall (Ecken 26, Premium-Griff, Fläche).
    ModalBottomSheet(onDismissRequest = onClose, shape = skydownPremiumSheetShape(),
        containerColor = skydownPremiumSheetContainerColor(), dragHandle = { SkydownPremiumSheetDragHandle() }) {
        Column(Modifier.fillMaxWidth().verticalScroll(rememberScrollState()).padding(horizontal = 20.dp)
            .padding(bottom = 32.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            Text(stringResource(R.string.direct_chat_info_sheet_help_chat_info), style = MaterialTheme.typography.titleLarge,
                modifier = Modifier.semantics { heading() })
            profile?.let { own ->
                Text(own.name, style = MaterialTheme.typography.titleMedium)
                TextButton(onClick = {
                    context.startActivity(Intent.createChooser(Intent(Intent.ACTION_SEND).apply {
                        type = "text/plain"; putExtra(Intent.EXTRA_TEXT, own.handle)
                    }, "Chatname teilen"))
                }) { Text(stringResource(R.string.direct_chat_info_sheet_share, own.handle)) }
                Text(stringResource(R.string.direct_chat_info_sheet_with_your_chat_name),
                    style = MaterialTheme.typography.bodyMedium, color = MaterialTheme.colorScheme.onSurfaceVariant)
                if (own.disabled) Text(stringResource(R.string.direct_chat_info_sheet_your_chat_account_is),
                    style = MaterialTheme.typography.bodyMedium, color = MaterialTheme.colorScheme.error)
            }
            HorizontalDivider()
            DirectChatSupportLinks(canSupport, owner,
                onFAQ = { onClose(); onFAQ() }, onSupport = { onClose(); onSupport(it) },
                onModeration = { onClose(); onModeration() })
            HorizontalDivider()
            Text(stringResource(R.string.direct_chat_info_sheet_privacy_messages), style = MaterialTheme.typography.titleSmall,
                modifier = Modifier.semantics { heading() })
            Text("Cloud-Chat · nicht Ende-zu-Ende-verschlüsselt. Neue Nachrichten erscheinen live bei geöffneter Ansicht. " +
                "Das einzelne Häkchen bestätigt den Serverempfang, nicht die Zustellung oder das Lesen beim Kontakt.",
                style = MaterialTheme.typography.bodyMedium, color = MaterialTheme.colorScheme.onSurfaceVariant)
        }
    }
}
