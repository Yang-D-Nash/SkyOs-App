package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.padding
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.nash.skyos.ui.theme.SkydownSectionTitleTextStyle

@Composable
fun SupportInboxHeader(queue: Boolean, assigned: Boolean, compact: Boolean) {
    val title = if (queue) "Support-Eingang" else if (assigned) "Mir zugewiesen" else "Kontakt & Support"
    if (compact) Text(title, style = SkydownSectionTitleTextStyle,
        color = MaterialTheme.colorScheme.onSurface, modifier = Modifier.padding(16.dp).semantics { heading() })
    else SkydownWorldSectionHeader(section = "Support", title = title,
        message = if (queue || assigned) "Anfragen gezielt bearbeiten. Kein Zugriff auf private Nutzerchats."
            else "Dein Anliegen direkt an uns. Live-Unterstützung ist anfragbar, aber nicht sofort zugesagt.",
        world = if (queue || assigned) SkydownAtmosphereWorld.Administration else SkydownAtmosphereWorld.Connection) {}
}
