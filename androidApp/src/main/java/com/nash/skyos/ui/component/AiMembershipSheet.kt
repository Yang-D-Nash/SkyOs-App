package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.nash.skyos.data.AiMembershipUiState
import com.nash.skyos.data.membershipOffer
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R

/** One price/period surface for bot and agent; callbacks retain purchase ownership. */
@OptIn(ExperimentalMaterial3Api::class)
@Composable fun AiMembershipSheet(state: AiMembershipUiState, onDismiss: () -> Unit,
    onToggleAnnual: (Boolean) -> Unit, onUpgradeCreator: () -> Unit, onUpgradeStudio: () -> Unit, onRestore: () -> Unit, onManage: () -> Unit, onReload: () -> Unit) {
    ModalBottomSheet(onDismissRequest = onDismiss, shape = skydownPremiumSheetShape(), containerColor = skydownPremiumSheetContainerColor(),
        contentColor = skydownPremiumSheetContentColor(), scrimColor = skydownPremiumSheetScrimColor(), tonalElevation = 0.dp,
        dragHandle = { SkydownPremiumSheetDragHandle() }) {
        Column(Modifier.fillMaxWidth().verticalScroll(rememberScrollState()).padding(20.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            SkydownWorkspaceHeader(section = "KI · Membership", title = "Dein KI-Zugang", world = SkydownAtmosphereWorld.Intelligence,
                message = "Creator und Studio. Verbindlich sind Storepreis, Laufzeit und anschließend geprüfter Kontostatus – kein Kauf allein durch Antippen.")
            AiMembershipFeedback(state)
            MembershipRecoveryPanel(state.recovery, isBusy = state.isPurchasing, onCheck = onRestore)
            TextButton(onClick = onReload, enabled = !state.isPurchasing && !state.isLoading) { Text(stringResource(R.string.ai_membership_sheet_reload_store_prices)) }
            Text("Aktuelles Kontingent: " + state.currentPlan)
            Row { Text(stringResource(R.string.ai_membership_sheet_yearly_term), Modifier.weight(1f)); SkydownPremiumSwitch(state.selectedAnnual, onToggleAnnual, enabled = !state.isPurchasing && !state.isLoading) }
            for ((plan, action) in listOf("Creator" to onUpgradeCreator, "Studio" to onUpgradeStudio)) {
                val product = state.products.singleOrNull { it.planLabel == plan }?.let { if (state.selectedAnnual) it.yearly else it.monthly }
                val offer = product?.membershipOffer(state.selectedAnnual)
                Text(plan, style = MaterialTheme.typography.titleMedium)
                Text(offer?.let { it.displayPrice + if (state.selectedAnnual) " / Jahr" else " / Monat" }
                    ?: "Preis für diese Laufzeit nicht verfügbar", style = MaterialTheme.typography.bodyMedium)
                BrandActionButton(plan + " im Play Store auswählen", action, MaterialTheme.colorScheme.primary,
                    modifier = Modifier.fillMaxWidth(), enabled = offer != null && !state.isPurchasing && !state.isLoading && !state.recovery.blocksPurchase, isLoading = state.isPurchasing)
            }
            BrandActionButton("Käufe wiederherstellen", onRestore, MaterialTheme.colorScheme.primary,
                modifier = Modifier.fillMaxWidth(), filled = false, enabled = !state.isPurchasing && !state.isLoading)
            BrandActionButton("Abo im Play Store verwalten", onManage, MaterialTheme.colorScheme.primary,
                modifier = Modifier.fillMaxWidth(), filled = false, enabled = !state.isPurchasing)
            Text(stringResource(R.string.ai_membership_sheet_no_automatic_switch_to), style = MaterialTheme.typography.bodySmall)
            TextButton(onClick = onDismiss) { Text(stringResource(R.string.membership_decide_later)) }
        }
    }
}
