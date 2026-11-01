package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ArrowUpward
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.foundation.selection.toggleable
import androidx.compose.foundation.layout.heightIn
import androidx.compose.ui.Alignment
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.platform.LocalSoftwareKeyboardController
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import com.nash.skyos.model.chat.ChatDraftEligibility

/** Stateless draft editing. The parent owns request IDs and confirmed success. */
@Composable
fun SupportRequestComposerDialog(title: String, details: String, wantsLive: Boolean, busy: Boolean, error: String?,
    onTitle: (String) -> Unit, onDetails: (String) -> Unit, onLive: (Boolean) -> Unit, onSend: () -> Unit, onClose: () -> Unit) {
    val scheme = MaterialTheme.colorScheme
    val focus = LocalFocusManager.current
    val keyboard = LocalSoftwareKeyboardController.current
    val valid = ChatDraftEligibility.support(title, details, busy)
    Dialog(onDismissRequest = { if (!busy) onClose() }, properties = DialogProperties(usePlatformDefaultWidth = false,
        decorFitsSystemWindows = false, dismissOnBackPress = !busy)) {
        Surface(color = Color.Transparent, modifier = Modifier.fillMaxSize()) {
            Column(Modifier.fillMaxSize().skydownAtmosphereBackground(world = SkydownAtmosphereWorld.Connection)
                .safeDrawingPadding().imePadding().verticalScroll(rememberScrollState()).padding(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                TextButton(onClick = onClose, enabled = !busy) { Text("Abbrechen") }
                SkydownWorldSectionHeader(section = "Support", title = "Support anfragen",
                    message = "Beschreibe kurz, wobei du Hilfe brauchst. Bitte keine Passwörter oder Zahlungsdaten senden.",
                    world = SkydownAtmosphereWorld.Connection) {}
                SkydownPremiumTextField(value = title, onValueChange = onTitle, label = "Worum geht es?", enabled = !busy, modifier = Modifier.fillMaxWidth())
                Text("${title.length} / 120", color = if (title.length > 120) scheme.error else scheme.onSurfaceVariant, style = MaterialTheme.typography.bodySmall)
                SkydownPremiumTextField(value = details, onValueChange = onDetails, label = "Dein Anliegen", enabled = !busy,
                    singleLine = false, minLines = 4, maxLines = 10, modifier = Modifier.fillMaxWidth())
                Text("${details.length} / 2000", color = if (details.length > 2000) scheme.error else scheme.onSurfaceVariant, style = MaterialTheme.typography.bodySmall)
                Row(Modifier.fillMaxWidth().heightIn(min = 48.dp)
                    .toggleable(value = wantsLive, enabled = !busy, role = Role.Switch, onValueChange = onLive),
                    verticalAlignment = Alignment.CenterVertically) {
                    Text("Live-Unterstützung anfragen", Modifier.weight(1f))
                    Switch(wantsLive, onCheckedChange = null, enabled = !busy, modifier = Modifier.clearAndSetSemantics {})
                }
                Text("Die Anfrage wartet auf Übernahme. Eine sofortige Antwort ist nicht garantiert.", style = MaterialTheme.typography.bodySmall)
                SupportOperationFeedback(busy, error)
                BrandActionButton("Anfrage senden", { focus.clearFocus(force = true); keyboard?.hide(); onSend() },
                    scheme.primary, icon = Icons.Default.ArrowUpward, enabled = valid, isLoading = busy, modifier = Modifier.fillMaxWidth())
            }
        }
    }
}
