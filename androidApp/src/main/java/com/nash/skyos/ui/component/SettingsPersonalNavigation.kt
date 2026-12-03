package com.nash.skyos.ui.component

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.AccountCircle
import androidx.compose.material.icons.filled.CreditCard
import androidx.compose.material.icons.automirrored.filled.HelpOutline
import androidx.compose.material.icons.filled.NotificationsNone
import androidx.compose.material.icons.filled.Palette
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.Alignment
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.selected
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.nash.skyos.R

enum class SettingsPersonalArea { Profile, Membership, Notifications, Appearance, Help }

/** Short, labelled account destinations. No state, permission or network ownership. */
@Composable
fun SettingsPersonalNavigation(selection: SettingsPersonalArea, onSelect: (SettingsPersonalArea) -> Unit) {
    val labels = listOf(R.string.settings_personal_profile, R.string.settings_personal_membership,
        R.string.settings_personal_notifications, R.string.settings_personal_appearance, R.string.settings_personal_help)
    val icons = listOf(Icons.Default.AccountCircle, Icons.Default.CreditCard, Icons.Default.NotificationsNone,
        Icons.Default.Palette, Icons.AutoMirrored.Filled.HelpOutline)
    val largeText = LocalDensity.current.fontScale >= 1.3f
    BoxWithConstraints(Modifier.fillMaxWidth().testTag("settings.personal.navigation")) {
        // SKYDOWN Deep, Phase 7: eine ruhige Reihe statt 3+2-Raster; Auswahl als Lichtstrich (wie iOS).
        val columns = if (largeText) 1 else SettingsPersonalArea.entries.size
        Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
            SettingsPersonalArea.entries.chunked(columns).forEach { areas ->
                Row(horizontalArrangement = Arrangement.spacedBy(if (columns > 3) 0.dp else 8.dp)) {
                    areas.forEach { area ->
                        TextButton(onClick = { onSelect(area) }, shape = RoundedCornerShape(12.dp),
                            colors = ButtonDefaults.textButtonColors(
                                containerColor = Color.Transparent,
                                contentColor = if (selection == area) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.onSurfaceVariant),
                            modifier = Modifier.weight(1f).heightIn(min = 56.dp)
                                .testTag("settings.personal.${area.name.lowercase()}").semantics { selected = selection == area }) {
                            Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(6.dp)) {
                                Icon(icons[area.ordinal], null, Modifier.size(20.dp))
                                Text(stringResource(labels[area.ordinal]), style = MaterialTheme.typography.labelMedium, textAlign = TextAlign.Center,
                                    maxLines = if (largeText) Int.MAX_VALUE else 1, softWrap = largeText)
                                androidx.compose.foundation.layout.Box(Modifier.size(width = 18.dp, height = 3.dp)
                                    .settingsMarker(selection == area, MaterialTheme.colorScheme.primary))
                            }
                        }
                    }
                    if (areas.size < columns) Spacer(Modifier.weight(1f))
                }
            }
        }
    }
}

/** Lichtstrich unter dem gewählten Bereich. */
private fun Modifier.settingsMarker(selected: Boolean, color: Color): Modifier =
    if (selected) this.background(color, RoundedCornerShape(50)) else this
