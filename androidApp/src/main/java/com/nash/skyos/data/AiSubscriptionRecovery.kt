package com.nash.skyos.data

import android.content.Context
import com.google.firebase.auth.FirebaseAuth
import com.nash.skyos.model.MembershipFlowPolicy
import com.nash.skyos.model.MembershipOperationGate
import com.nash.skyos.model.MembershipRecoveryConfirmation
import com.nash.skyos.model.MembershipRecoveryContext
import com.nash.skyos.model.MembershipRecoveryReason
import com.nash.skyos.model.MembershipRecoveryReceipt
import com.nash.skyos.model.MembershipRecoveryServing
import com.nash.skyos.model.MembershipRecoveryStore
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.currentCoroutineContext
import kotlinx.coroutines.ensureActive
import kotlinx.coroutines.launch
import kotlinx.coroutines.withTimeout
import kotlinx.coroutines.flow.collect

/** One app-owned Play connection and recovery lifetime; screen dismissal never loses pending completion. */
class AiSubscriptionRecovery private constructor(context: Context) {
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)
    val billing = AiNativeBillingManager(context.applicationContext)
    private val admission = FirebaseMembershipPurchaseAdmission()
    private val sync = AiSubscriptionSyncClient()
    private var config = AiMembershipRuntimeConfig()
    private var revision = 0L
    private var foreground = false
    private val store = MembershipRecoveryStore(object : MembershipRecoveryServing {
        override suspend fun inspect(accountID: String) = admission.inspect(accountID)
        override suspend fun owned() = billing.queryOwnedSubscriptions().map {
            MembershipRecoveryReceipt(it.productId, it.purchaseToken, it.accountID, it.pending)
        }
        override suspend fun sync(receipts: List<MembershipRecoveryReceipt>, accountID: String): MembershipRecoveryConfirmation {
            val receipt = receipts.single()
            val result = sync.requestAndroidSubscriptionSync(receipt.productID, receipt.proof, billing.packageName)
            return MembershipRecoveryConfirmation(result.status, result.provider, result.plan)
        }
        override suspend fun refresh(context: MembershipRecoveryContext) {
            check(currentContext() == context)
            val user = AppContainer.authService.currentUser()
            currentCoroutineContext().ensureActive()
            check(currentContext() == context && user?.id == context.accountID) { "Kontostatus nicht bestätigt." }
            AppSessionStore.update(user)
        }
    }, ::currentContext, MembershipFlowPolicy::accountID, { configuredIDs() }, "play_store")
    val state = store.state
    init {
        AiMembershipRuntimeConfigRepository().observe { result ->
            result.onSuccess { next -> if (next != config) { config = next; revision++; store.invalidate(); request(MembershipRecoveryReason.Event) } }
                .onFailure { revision++; config = AiMembershipRuntimeConfig(); store.invalidate() }
        }
        scope.launch { AppSessionStore.sessionGeneration.collect { store.invalidate(); request(MembershipRecoveryReason.Event) } }
        scope.launch { billing.purchaseChanges.collect { request(MembershipRecoveryReason.Event) } }
    }
    private fun currentContext(): MembershipRecoveryContext? {
        val uid = AppSessionStore.currentUser.value?.id?.takeIf(String::isNotBlank) ?: return null
        if (FirebaseAuth.getInstance().currentUser?.uid != uid) return null
        return MembershipRecoveryContext(uid, "${AppSessionStore.sessionGeneration.value}|$revision")
    }
    private fun configuredIDs() = setOf(config.androidProMonthlySku, config.androidProYearlySku,
        config.androidCreatorMonthlySku, config.androidCreatorYearlySku).filter(String::isNotBlank).toSet()
    fun setForeground(active: Boolean) { foreground = active; if (active) request(MembershipRecoveryReason.Foreground) }
    fun request(reason: MembershipRecoveryReason = MembershipRecoveryReason.Automatic) {
        if (foreground && currentContext() != null) scope.launch { withTimeout(30_000L) { store.resume(reason) } }
    }
    fun beginPurchase() = if (billing.hasOpenPurchaseFlow) null else store.beginPurchase()
    fun recordVerified(ticket: MembershipOperationGate.Ticket, proof: String, result: AndroidSubscriptionSyncResult) {
        store.recordVerified(ticket, listOf(proof), MembershipRecoveryConfirmation(result.status, result.provider, result.plan))
    }
    fun endPurchase(ticket: MembershipOperationGate.Ticket) { store.endPurchase(ticket); request(MembershipRecoveryReason.Event) }
    companion object {
        @Volatile private var instance: AiSubscriptionRecovery? = null
        fun get(context: Context): AiSubscriptionRecovery = instance ?: synchronized(this) {
            instance ?: AiSubscriptionRecovery(context.applicationContext).also { instance = it }
        }
    }
}
