package com.nash.skyos.ui.screen

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import com.nash.skyos.ui.component.SkydownUiTokens
import com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle
import com.nash.skyos.ui.theme.SkydownSectionHeadlineTextStyle

/** Explicit local replacement only; does not read the server or write a profile. */
@Composable
internal fun SettingsManagedReloadAction(onReload: () -> Unit) {
    var asksToReload by remember { mutableStateOf(false) }
    Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro)) {
        Text("Profilstand aktualisiert", style = SkydownSectionHeadlineTextStyle)
        Text("Dein Entwurf bleibt erhalten. Übernimm den zuletzt geladenen Profilstand ausdrücklich, bevor du weiter speicherst.", style = SkydownBodyCaptionTextStyle)
        TextButton(onClick = { asksToReload = true }) { Text("Geladenen Profilstand übernehmen") }
    }
    if (asksToReload) AlertDialog(onDismissRequest = { asksToReload = false },
        title = { Text("Entwurf durch geladenen Profilstand ersetzen?") },
        text = { Text("Nicht gespeicherte Änderungen dieses Kontos werden ersetzt. Es wird kein Abo gekauft und keine Serveränderung ausgelöst.") },
        confirmButton = { TextButton(onClick = { asksToReload = false; onReload() }) { Text("Entwurf verwerfen und übernehmen") } },
        dismissButton = { TextButton(onClick = { asksToReload = false }) { Text("Weiter ansehen") } })
}
