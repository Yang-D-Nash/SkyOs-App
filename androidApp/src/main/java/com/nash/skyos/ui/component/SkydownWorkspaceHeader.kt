package com.nash.skyos.ui.component

import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier

/** Compact editor context, not a role check or a saved-state indicator. */
@Composable
fun SkydownWorkspaceHeader(section: String, title: String, message: String,
    modifier: Modifier = Modifier, world: SkydownAtmosphereWorld = SkydownAtmosphereWorld.Administration) {
    SkydownWorldSectionHeader(section = section, title = title, message = message,
        world = world, modifier = modifier, role = SkydownWorldHeaderRole.Workspace)
}
