package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.runtime.Composable
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R

@Composable
fun SupportInboxHeader(queue: Boolean, assigned: Boolean, compact: Boolean) {
    val title = stringResource(if (queue) R.string.support_inbox_queue
        else if (assigned) R.string.support_inbox_assigned else R.string.support_inbox_contact)
    val world = if (queue || assigned) SkydownAtmosphereWorld.Administration else SkydownAtmosphereWorld.Connection
    Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
        SkydownCinemaHorizon(world = world)
        SkydownWorkspaceHeader(section = stringResource(R.string.support_app_support_request_sheet_support), title = title,
            message = stringResource(if (compact) R.string.support_inbox_compact
                else if (queue || assigned) R.string.support_inbox_team_body else R.string.support_inbox_contact_body),
            world = world)
    }
}
