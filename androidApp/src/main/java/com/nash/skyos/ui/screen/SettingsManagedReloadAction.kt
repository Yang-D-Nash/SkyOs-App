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
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R

/** Explicit local replacement only; does not read the server or write a profile. */
@Composable
internal fun SettingsManagedReloadAction(onReload: () -> Unit) {
    var asksToReload by remember { mutableStateOf(false) }
    Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro)) {
        Text(stringResource(R.string.settings_managed_reload_action_profile_state_updated), style = SkydownSectionHeadlineTextStyle)
        Text(stringResource(R.string.settings_managed_reload_action_your_draft_is_kept), style = SkydownBodyCaptionTextStyle)
        TextButton(onClick = { asksToReload = true }) { Text(stringResource(R.string.settings_managed_reload_action_apply_loaded_profile_state)) }
    }
    if (asksToReload) AlertDialog(onDismissRequest = { asksToReload = false },
        title = { Text(stringResource(R.string.settings_managed_reload_action_replace_draft_with_loaded)) },
        text = { Text(stringResource(R.string.settings_managed_reload_action_unsaved_changes_for_this)) },
        confirmButton = { TextButton(onClick = { asksToReload = false; onReload() }) { Text(stringResource(R.string.settings_managed_reload_action_discard_draft_and_apply)) } },
        dismissButton = { TextButton(onClick = { asksToReload = false }) { Text(stringResource(R.string.settings_managed_reload_action_keep_viewing)) } })
}
