package com.nash.skyos.ui.screen

import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Delete
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.MutableState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.setValue
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.platform.LocalSoftwareKeyboardController
import com.nash.skyos.R
import com.nash.skyos.data.ArtistPageUi
import com.nash.skyos.ui.component.BrandActionButton
import com.nash.skyos.ui.component.SkydownFeedbackTone
import com.nash.skyos.ui.component.SkydownPremiumStatePanel
import com.nash.skyos.ui.model.ArtistPageDeletionState
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.launch
import java.util.UUID

@Composable
internal fun SettingsArtistDeleteAction(page: ArtistPageUi, allowed: Boolean, saveBusy: Boolean,
    deletion: MutableState<ArtistPageDeletionState>, onDelete: suspend (ArtistPageUi) -> Boolean) {
    var state by deletion
    var target by remember { mutableStateOf<Pair<UUID, ArtistPageUi>?>(null) }
    val currentPage by rememberUpdatedState(page)
    val currentAllowed by rememberUpdatedState(allowed)
    val currentSaveBusy by rememberUpdatedState(saveBusy)
    val scope = rememberCoroutineScope()
    val focus = LocalFocusManager.current
    val keyboard = LocalSoftwareKeyboardController.current
    LaunchedEffect(page) {
        target = null
        state = state.observing(page.slug, page.mutationVersion?.source?.exists ?: !page.isPlaceholder,
            page.mutationVersion?.source?.fingerprint)
    }
    if (allowed) BrandActionButton(stringResource(R.string.settings_artist_page_delete_action), onClick = {
        if (!currentSaveBusy && state.allowsEditing) {
            focus.clearFocus(); keyboard?.hide()
            target = UUID.randomUUID() to currentPage
        }
    }, accent = MaterialTheme.colorScheme.error, filled = false,
        enabled = !saveBusy && state.allowsEditing, isLoading = state.pending != null,
        icon = Icons.Default.Delete, modifier = Modifier.fillMaxWidth())
    if (state.failed || state.confirmed) SkydownPremiumStatePanel(
        title = stringResource(if (state.confirmed) R.string.settings_artist_page_delete_done else R.string.settings_artist_page_delete_unconfirmed),
        body = stringResource(if (state.confirmed) R.string.settings_artist_page_delete_done_body else R.string.settings_artist_page_delete_unconfirmed_body),
        tone = if (state.confirmed) SkydownFeedbackTone.Success else SkydownFeedbackTone.Warning)
    target?.let { confirmedTarget ->
        AlertDialog(onDismissRequest = { target = null },
            title = { Text(stringResource(R.string.settings_artist_page_delete_title)) },
            text = { Text(stringResource(R.string.settings_artist_page_delete_body, confirmedTarget.second.artistName)) },
            confirmButton = { TextButton(onClick = {
                if (target?.first != confirmedTarget.first) return@TextButton
                target = null
                if (confirmedTarget.second != currentPage) return@TextButton
                val started = state.starting(currentPage.slug, currentAllowed, currentSaveBusy, currentPage.mutationVersion?.source?.fingerprint)
                val attempt = started.pending?.takeIf { state.pending == null } ?: return@TextButton
                state = started
                val remove = onDelete
                scope.launch {
                    val succeeded = try { remove(confirmedTarget.second) }
                    catch (cancel: CancellationException) { state = state.finished(attempt, false); throw cancel }
                    catch (_: Exception) { false }
                    val current = currentPage
                    val matches = ArtistPageDeletionState.receiptMatches(attempt, current.slug,
                        current.mutationVersion?.source?.exists ?: !current.isPlaceholder, current.mutationVersion?.source?.fingerprint)
                    state = state.finished(attempt, succeeded, matches)
                }
            }) { Text(stringResource(R.string.settings_artist_page_delete_action), color = MaterialTheme.colorScheme.error) } },
            dismissButton = { TextButton(onClick = { target = null }) { Text(stringResource(R.string.common_cancel)) } })
    }
}
