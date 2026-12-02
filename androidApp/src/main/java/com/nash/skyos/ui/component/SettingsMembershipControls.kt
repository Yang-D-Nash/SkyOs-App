package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.nash.skyos.R
import com.nash.skyos.data.AiSubscriptionRecovery
import com.nash.skyos.model.MembershipRecoveryReason
import com.nash.skyos.model.MembershipRecoveryPhase
import com.nash.skyos.ui.theme.skydownAccent

/** Membership state host; supplied service/actions own transport, support and navigation. */
@Composable fun SettingsMembershipControls(isOwner: Boolean, membershipState: String,
    recovery: AiSubscriptionRecovery, onManage: () -> Unit, onSupport: () -> Unit) {
    val state by recovery.state.collectAsStateWithLifecycle()
    MembershipRecoveryPanel(state, onCheck = { recovery.request(MembershipRecoveryReason.Manual) })
    BrandActionButton(
        text = stringResource(if (isOwner) R.string.settings_membership_plan_manage else R.string.settings_membership_billing_help, membershipState),
        onClick = if (isOwner) onManage else onSupport, accent = MaterialTheme.colorScheme.skydownAccent(),
        modifier = Modifier.fillMaxWidth(), filled = false,
    )
    BrandActionButton(text = stringResource(R.string.settings_check_restore),
        onClick = { recovery.request(MembershipRecoveryReason.Manual) },
        accent = MaterialTheme.colorScheme.skydownAccent(), modifier = Modifier.fillMaxWidth(), filled = false,
        enabled = state.phase != MembershipRecoveryPhase.Checking)
}
