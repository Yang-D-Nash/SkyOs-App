package com.nash.skyos.ui.screen

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Checkbox
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.nash.skyos.R
import com.nash.skyos.data.AppSessionStore
import com.nash.skyos.data.OwnerNetReviewGateway
import com.nash.skyos.ui.component.BrandActionButton
import com.nash.skyos.ui.component.OwnerNetReviewDetails
import com.nash.skyos.ui.component.SkydownAtmosphereWorld
import com.nash.skyos.ui.component.SkydownFeedbackTone
import com.nash.skyos.ui.component.SkydownPremiumStatePanel
import com.nash.skyos.ui.component.SkydownUiTokens
import com.nash.skyos.ui.component.SkydownWorkspaceHeader
import com.nash.skyos.ui.component.skydownAtmosphereBackground
import com.nash.skyos.ui.model.OwnerNetReviewContext
import com.nash.skyos.ui.model.OwnerNetReviewPhase
import com.nash.skyos.ui.viewmodel.OwnerNetReviewStore
import com.skydown.shared.model.isPlatformOwner
import kotlinx.coroutines.launch

@Composable fun OwnerNetReviewDialog(onDismiss: () -> Unit) {
    val user by AppSessionStore.currentUser.collectAsStateWithLifecycle()
    val epoch by AppSessionStore.sessionGeneration.collectAsStateWithLifecycle()
    val context = user?.takeIf { it.isPlatformOwner }?.id?.takeIf { it.isNotEmpty() }?.let { OwnerNetReviewContext(it, epoch) }
    key(context) { OwnerNetReviewContent(context, onDismiss) }
}
@Composable private fun OwnerNetReviewContent(context: OwnerNetReviewContext?, onDismiss: () -> Unit) {
    val scope = rememberCoroutineScope()
    val store = remember { OwnerNetReviewStore(OwnerNetReviewGateway(), current = {
        AppSessionStore.currentUser.value?.takeIf { it.isPlatformOwner }?.id?.takeIf { it.isNotEmpty() }?.let { OwnerNetReviewContext(it, AppSessionStore.sessionGeneration.value) }
    }) }
    val state by store.state.collectAsStateWithLifecycle()
    var confirms by remember { mutableStateOf(false) }
    LaunchedEffect(context) { store.bind(context); store.load() }
    DisposableEffect(store) { onDispose { store.invalidate() } }
    Dialog(onDismissRequest = onDismiss, properties = DialogProperties(usePlatformDefaultWidth = false)) {
        Surface(Modifier.fillMaxSize(), color = MaterialTheme.colorScheme.background) {
            Column(Modifier.fillMaxSize().skydownAtmosphereBackground(world = SkydownAtmosphereWorld.Administration)
                .safeDrawingPadding().imePadding().verticalScroll(rememberScrollState()).padding(20.dp),
                verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
                TextButton(onClick = onDismiss) { Text(stringResource(R.string.billing_review_close)) }
                SkydownWorkspaceHeader(section = "Owner / Apple", title = stringResource(R.string.owner_net_title), message = stringResource(R.string.owner_net_intro))
                if (context == null) Text(stringResource(R.string.owner_net_owner_only)) else {
                    OwnerNetReviewStatus(state.phase)
                    if (state.phase != OwnerNetReviewPhase.Unavailable) {
                        BrandActionButton(stringResource(R.string.owner_net_reload), onClick = { scope.launch { store.load() } },
                            accent = MaterialTheme.colorScheme.primary, enabled = !state.busy, isLoading = state.phase == OwnerNetReviewPhase.Loading, filled = false)
                        state.review?.let { review ->
                            OwnerNetReviewDetails(review)
                            if (state.phase == OwnerNetReviewPhase.Review && review.status == "ready") {
                                OwnerNetAcknowledgement(stringResource(R.string.owner_net_pooled), state.pooled) { store.acknowledge(it, state.notPayout) }
                                OwnerNetAcknowledgement(stringResource(R.string.owner_net_not_payout), state.notPayout) { store.acknowledge(state.pooled, it) }
                                BrandActionButton(stringResource(R.string.owner_net_approve), onClick = { confirms = true },
                                    accent = MaterialTheme.colorScheme.primary, enabled = store.canApprove, modifier = Modifier.fillMaxWidth())
                            }
                        }
                        if (state.reports.isNotEmpty()) {
                            Text(stringResource(R.string.owner_net_scope), style = MaterialTheme.typography.bodySmall)
                            state.reports.forEach { report ->
                                TextButton(onClick = { confirms = false; scope.launch { store.inspect(report.reportKey) } }, enabled = !state.busy,
                                    modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp)) { Text("${report.reportMonth}  ›") }
                            }
                        } else if (state.phase == OwnerNetReviewPhase.List) Text(stringResource(R.string.owner_net_empty))
                    }
                }
            }
        }
    }
    if (confirms) AlertDialog(onDismissRequest = { confirms = false }, title = { Text(stringResource(R.string.owner_net_confirm)) },
        text = { Text(stringResource(R.string.owner_net_confirm_body)) },
        confirmButton = { TextButton(onClick = { confirms = false; scope.launch { store.approve() } }) { Text(stringResource(R.string.owner_net_approve)) } },
        dismissButton = { TextButton(onClick = { confirms = false }) { Text(stringResource(R.string.shop_admin_cancel_action)) } })
}
@Composable private fun OwnerNetAcknowledgement(text: String, checked: Boolean, onChecked: (Boolean) -> Unit) {
    Row(Modifier.fillMaxWidth().heightIn(min = 48.dp), horizontalArrangement = Arrangement.spacedBy(12.dp)) {
        Checkbox(checked, onCheckedChange = onChecked); Text(text, modifier = Modifier.weight(1f))
    }
}
@Composable private fun OwnerNetReviewStatus(phase: OwnerNetReviewPhase) {
    val copy = when (phase) {
        OwnerNetReviewPhase.Unavailable -> R.string.owner_net_unavailable to R.string.owner_net_unavailable_body
        OwnerNetReviewPhase.Failed -> R.string.owner_net_failed to R.string.owner_net_failed_body
        OwnerNetReviewPhase.NeedsCheck -> R.string.owner_net_needs_check to R.string.owner_net_needs_check_body
        OwnerNetReviewPhase.Expired -> R.string.owner_net_expired to R.string.owner_net_expired_body
        OwnerNetReviewPhase.Confirmed -> R.string.owner_net_confirmed to R.string.owner_net_confirmed_body
        OwnerNetReviewPhase.Loading, OwnerNetReviewPhase.Submitting -> R.string.owner_net_checking to R.string.owner_net_wait
        else -> null
    }
    copy?.let { SkydownPremiumStatePanel(stringResource(it.first), stringResource(it.second),
        loading = phase == OwnerNetReviewPhase.Loading || phase == OwnerNetReviewPhase.Submitting,
        tone = when (phase) { OwnerNetReviewPhase.Failed -> SkydownFeedbackTone.Error
            OwnerNetReviewPhase.Confirmed -> SkydownFeedbackTone.Success
            OwnerNetReviewPhase.Unavailable, OwnerNetReviewPhase.NeedsCheck, OwnerNetReviewPhase.Expired -> SkydownFeedbackTone.Warning
            else -> SkydownFeedbackTone.Neutral }) }
}
