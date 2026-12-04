package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.nash.skyos.R

/**
 * „KI-Zugang und Hinweise“ – lag als eigene Klappzeile über dem Chat und ist jetzt im Hilfe-Menü (Premium-Audit 04.12.,
 * wie iOS `AIAccessNoticeSheet`). Inhalt unverändert: der Anbieter-Hinweis.
 */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
internal fun AiAccessNoticeSheet(onDismiss: () -> Unit) {
    ModalBottomSheet(onDismissRequest = onDismiss, modifier = Modifier.testTag("ai.hub.access_details")) {
        Column(
            Modifier.fillMaxWidth().navigationBarsPadding()
                .padding(horizontal = SkydownUiTokens.screenHorizontalPadding).padding(bottom = 24.dp),
            verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact),
        ) {
            Text(stringResource(R.string.ai_hub_access_details), style = MaterialTheme.typography.titleMedium,
                color = MaterialTheme.colorScheme.onSurface, modifier = Modifier.semantics { heading() })
            Text(stringResource(R.string.ai_legal_disclosure_short), style = MaterialTheme.typography.bodyLarge,
                color = MaterialTheme.colorScheme.onSurfaceVariant)
        }
    }
}
