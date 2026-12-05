package com.nash.skyos.ui.component

import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import com.nash.skyos.model.MembershipRecoveryPhase
import com.nash.skyos.model.MembershipRecoveryState
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R

/** Supplied state/actions only; no store launch or entitlement authority. */
@Composable fun MembershipRecoveryPanel(state: MembershipRecoveryState, isBusy: Boolean = false, onCheck: () -> Unit) {
    if (state.phase != MembershipRecoveryPhase.None) {
        SkydownPremiumStatePanel(title = state.title, body = state.message, loading = state.phase == MembershipRecoveryPhase.Checking,
            tone = if (state.phase in listOf(MembershipRecoveryPhase.Retry, MembershipRecoveryPhase.Review)) SkydownFeedbackTone.Warning else SkydownFeedbackTone.Neutral)
    }
    TextButton(onClick = onCheck, enabled = !isBusy && state.phase != MembershipRecoveryPhase.Checking) { Text(stringResource(R.string.membership_recovery_panel_check_purchase_status)) }
}
