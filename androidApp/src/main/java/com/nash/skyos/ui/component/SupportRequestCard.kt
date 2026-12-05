package com.nash.skyos.ui.component

import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.expandVertically
import androidx.compose.animation.shrinkVertically
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.Chat
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.nash.skyos.model.chat.SupportTicket
import com.nash.skyos.ui.model.SupportRequestActions
import com.nash.skyos.ui.theme.SkydownSectionHeadlineTextStyle
import java.text.DateFormat
import java.util.Date
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R

@Composable
fun SupportRequestCard(item: SupportTicket, queue: Boolean, assigned: Boolean, busy: Boolean,
    onAssign: (String?) -> Unit, onTake: () -> Unit, onClose: () -> Unit, onOpen: () -> Unit) {
    var target by rememberSaveable(item.id) { mutableStateOf("") }
    var expanded by rememberSaveable(item.id) { mutableStateOf(false) }
    var showsDetails by rememberSaveable(item.id) { mutableStateOf(false) }
    val reduceMotion = rememberSkydownReduceMotion()
    val scheme = MaterialTheme.colorScheme
    Column(Modifier.fillMaxWidth().skydownPanelSurface(accent = scheme.primary, cornerRadius = SkydownUiTokens.elevatedPanelRadius,
        appearance = SkydownPanelAppearance.Quiet).padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp)) {
        Text(item.title, style = SkydownSectionHeadlineTextStyle)
        Text(when (item.status) { "requested" -> "Eingegangen"; "assigned" -> "Zugewiesen"; "in_progress" -> "In Bearbeitung";
            "closed" -> "Geschlossen"; else -> "Status unbekannt" }, style = MaterialTheme.typography.labelMedium, color = scheme.onSurfaceVariant)
        if (item.liveRequested) Text(stringResource(R.string.support_request_card_live_support_requested_no), style = MaterialTheme.typography.bodySmall)
        Text(DateFormat.getDateInstance().format(Date(item.createdAt)), style = MaterialTheme.typography.bodySmall)
        VideoDisclosureSection("Anliegen anzeigen", showsDetails, { showsDetails = !showsDetails }) {
            androidx.compose.foundation.text.selection.SelectionContainer { Text(item.body, style = MaterialTheme.typography.bodyLarge) }
        }
        BrandActionButton("Unterhaltung öffnen", onOpen, scheme.primary, icon = Icons.AutoMirrored.Filled.Chat, enabled = !busy, modifier = Modifier.fillMaxWidth())
        if (queue && SupportRequestActions.canManage(item.status)) {
            TextButton(onClick = { expanded = !expanded }, enabled = !busy) { Text(if (expanded) "Zuweisung zuklappen" else "Zuweisung bearbeiten") }
            AnimatedVisibility(expanded, enter = expandVertically(animationSpec = skydownTween(if (reduceMotion) 0 else 240)),
                exit = shrinkVertically(animationSpec = skydownTween(if (reduceMotion) 0 else 240))) {
                Column {
                    TextButton(onClick = { onAssign(null) }, enabled = !busy) { Text(stringResource(R.string.support_request_card_assign_to_me)) }
                    SkydownPremiumTextField(value = target, onValueChange = { target = it }, label = "Supportkonto-ID", enabled = !busy, modifier = Modifier.fillMaxWidth())
                    TextButton(onClick = { onAssign(target.trim()) }, enabled = !busy && target.isNotBlank()) { Text(stringResource(R.string.support_request_card_assign_to_this_support)) }
                }
            }
        }
        if ((queue || assigned) && item.status == "assigned") TextButton(onClick = onTake, enabled = !busy) { Text(stringResource(R.string.support_request_card_take_over_handling)) }
        if (SupportRequestActions.canManage(item.status)) TextButton(onClick = onClose, enabled = !busy) { Text(stringResource(R.string.support_request_card_close_request), color = scheme.error) }
    }
}
