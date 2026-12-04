package com.nash.skyos.ui.component

import androidx.compose.animation.animateColorAsState
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.defaultMinSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.AccessTime
import androidx.compose.material.icons.outlined.DeleteOutline
import androidx.compose.material.icons.outlined.Lock
import androidx.compose.material.icons.outlined.NorthEast
import androidx.compose.material.icons.outlined.PanTool
import androidx.compose.material.icons.outlined.Verified
import androidx.compose.material.icons.outlined.WarningAmber
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.data.AiSensitiveDataHint

private val warningAmber = Color(0xFFE0A341)

/**
 * Ruhige Zeile unter dem Eingabefeld wie bei ChatGPT, Claude und Gemini (Owner 04.12.2026).
 * Erkennt der Entwurf Bankdaten oder ein Passwort, wird daraus eine sichtbare Warnung. Antippen erklärt die Daten.
 */
@Composable
fun AiPrivacyHintLine(draft: String, modifier: Modifier = Modifier) {
    val hint = remember(draft) { AiSensitiveDataHint.detect(draft) }
    var showingInfo by rememberSaveable { mutableStateOf(false) }
    val color by animateColorAsState(
        if (hint == null) MaterialTheme.colorScheme.onSurfaceVariant else warningAmber, label = "aiPrivacyHint",
    )
    val message = when (hint) {
        AiSensitiveDataHint.Bank -> stringResource(R.string.ai_privacy_hint_bank)
        AiSensitiveDataHint.Secret -> stringResource(R.string.ai_privacy_hint_secret)
        null -> stringResource(R.string.ai_privacy_hint_default)
    }
    Row(
        modifier = modifier
            .defaultMinSize(minHeight = 24.dp)
            .clickable(role = Role.Button, onClickLabel = stringResource(R.string.ai_privacy_info_open)) { showingInfo = true }
            .testTag("ai.privacy.hint"),
        horizontalArrangement = Arrangement.Center,
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Icon(
            imageVector = if (hint == null) Icons.Outlined.Lock else Icons.Outlined.WarningAmber,
            contentDescription = null,
            tint = color,
            modifier = Modifier.size(13.dp),
        )
        Spacer(Modifier.width(5.dp))
        Text(
            text = message,
            style = MaterialTheme.typography.labelSmall,
            color = color,
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
            textAlign = TextAlign.Center,
        )
    }
    if (showingInfo) AiPrivacyInfoSheet(onClose = { showingInfo = false })
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun AiPrivacyInfoSheet(onClose: () -> Unit) {
    val points: List<Triple<ImageVector, Int, Int>> = listOf(
        Triple(Icons.Outlined.NorthEast, R.string.ai_privacy_info_sent_title, R.string.ai_privacy_info_sent_body),
        Triple(Icons.Outlined.AccessTime, R.string.ai_privacy_info_stored_title, R.string.ai_privacy_info_stored_body),
        Triple(Icons.Outlined.PanTool, R.string.ai_privacy_info_never_title, R.string.ai_privacy_info_never_body),
        Triple(Icons.Outlined.DeleteOutline, R.string.ai_privacy_info_control_title, R.string.ai_privacy_info_control_body),
        Triple(Icons.Outlined.Verified, R.string.ai_privacy_info_mistakes_title, R.string.ai_privacy_info_mistakes_body),
    )
    ModalBottomSheet(
        onDismissRequest = onClose,
        sheetState = rememberSkydownSheetState(skipPartiallyExpanded = false),
        shape = skydownPremiumSheetShape(),
        containerColor = skydownPremiumSheetContainerColor(),
        dragHandle = { SkydownPremiumSheetDragHandle() },
    ) {
        Column(
            modifier = Modifier.fillMaxWidth().verticalScroll(rememberScrollState())
                .padding(horizontal = 24.dp).padding(bottom = 36.dp).testTag("ai.privacy.info"),
            verticalArrangement = Arrangement.spacedBy(18.dp),
        ) {
            Text(
                text = stringResource(R.string.ai_privacy_info_title),
                style = MaterialTheme.typography.titleLarge,
                color = MaterialTheme.colorScheme.onSurface,
            )
            points.forEach { (icon, title, body) ->
                Row(horizontalArrangement = Arrangement.spacedBy(14.dp)) {
                    Icon(icon, contentDescription = null, tint = MaterialTheme.colorScheme.primary,
                        modifier = Modifier.padding(top = 2.dp).size(22.dp))
                    Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
                        Text(stringResource(title), style = MaterialTheme.typography.titleSmall,
                            color = MaterialTheme.colorScheme.onSurface)
                        Text(stringResource(body), style = MaterialTheme.typography.bodyMedium,
                            color = MaterialTheme.colorScheme.onSurfaceVariant)
                    }
                }
            }
        }
    }
}
