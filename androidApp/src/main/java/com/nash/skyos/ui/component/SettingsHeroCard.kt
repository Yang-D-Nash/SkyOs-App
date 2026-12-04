package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R

/** Account context; none of these badges changes a permission or a paid entitlement. */
@OptIn(ExperimentalLayoutApi::class)
@Composable
fun SettingsHeroCard(username: String?, isLoggedIn: Boolean, isOwner: Boolean, appearance: String) {
    val scheme = MaterialTheme.colorScheme
    SkydownWorldSectionHeader(section = "22KYDWN / ACCOUNT",
        title = username?.trim()?.takeIf { isLoggedIn && it.isNotEmpty() } ?: stringResource(R.string.settings_hero_title),
        message = stringResource(R.string.settings_hero_subtitle), world = SkydownAtmosphereWorld.Administration,
        role = SkydownWorldHeaderRole.Workspace, flush = true) {
        // Ruhige Statuszeile statt gerahmter Chips (Premium-Audit 04.12.); iOS: SettingsHeroCard.swift.
        val parts = listOfNotNull(stringResource(if (isLoggedIn) R.string.settings_hero_signed_in else R.string.settings_hero_guest),
            appearance, if (isLoggedIn && isOwner) stringResource(R.string.settings_hero_owner) else null)
        androidx.compose.material3.Text(parts.joinToString(" · "), style = MaterialTheme.typography.labelLarge,
            color = scheme.onSurfaceVariant, maxLines = 1)
    }
}
