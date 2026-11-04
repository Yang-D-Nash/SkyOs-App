package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.nash.skyos.R

/** Account context; none of these badges changes a permission or a paid entitlement. */
@OptIn(ExperimentalLayoutApi::class)
@Composable
fun SettingsHeroCard(username: String?, isLoggedIn: Boolean, isOwner: Boolean, appearance: String) {
    val scheme = MaterialTheme.colorScheme
    SkydownWorldSectionHeader(section = "22KYDWN / ACCOUNT",
        title = username?.trim()?.takeIf { isLoggedIn && it.isNotEmpty() } ?: stringResource(R.string.settings_hero_title),
        message = stringResource(R.string.settings_hero_subtitle), world = SkydownAtmosphereWorld.Administration,
        role = SkydownWorldHeaderRole.Workspace) {
        FlowRow(horizontalArrangement = Arrangement.spacedBy(10.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
            BrandStatusChip(stringResource(if (isLoggedIn) R.string.settings_hero_signed_in else R.string.settings_hero_guest), scheme.primary)
            BrandStatusChip(appearance, scheme.primary)
            if (isLoggedIn && isOwner) BrandStatusChip(stringResource(R.string.settings_hero_owner), scheme.primary)
        }
    }
}
