package com.nash.skyos.data

import android.app.Activity
import android.content.Context
import com.android.billingclient.api.ProductDetails
import com.google.firebase.auth.FirebaseAuth
import com.google.firebase.firestore.ListenerRegistration
import com.nash.skyos.model.MembershipFlowPolicy
import com.nash.skyos.model.MembershipOperationGate
import com.nash.skyos.model.MembershipPurchaseIntent
import com.nash.skyos.model.MembershipRecoveryState
import com.nash.skyos.model.MembershipRecoveryReason
import com.skydown.shared.model.User
import com.skydown.shared.model.resolvedRole
import java.util.UUID
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.ensureActive
import kotlinx.coroutines.launch
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.collect
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.flow.update

enum class MembershipOpenReason { Manual, CriticalUsage, FeatureLocked, WorkflowLocked, AgentLimit, Settings }
data class MembershipProduct(val planLabel: String, val monthly: ProductDetails?, val yearly: ProductDetails?)
data class AiMembershipUiState(
    val isOpen: Boolean = false, val reason: MembershipOpenReason = MembershipOpenReason.Manual,
    val products: List<MembershipProduct> = emptyList(), val isLoading: Boolean = false,
    val isPurchasing: Boolean = false, val selectedAnnual: Boolean = false, val currentPlan: String = "Free",
    val surface: String = "ai_chat", val successMessage: String = "", val errorMessage: String = "",
    val annualDiscountCopy: String = "", val highlightedPlan: String = "creator",
    val recovery: MembershipRecoveryState = MembershipRecoveryState(),
)

class AiMembershipCoordinator(context: Context,
    private val syncClient: AiSubscriptionSyncClient = AiSubscriptionSyncClient(),
    private val admission: MembershipPurchaseAdmission = FirebaseMembershipPurchaseAdmission(),
    private val runtimeConfigRepository: AiMembershipRuntimeConfigRepository = AiMembershipRuntimeConfigRepository()) {
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)
    private val recovery = AiSubscriptionRecovery.get(context)
    private val billing = recovery.billing
    private val analytics = MembershipAnalyticsTracker(context)
    private var runtimeConfig = AiMembershipRuntimeConfig()
    private var runtimeConfigListener: ListenerRegistration? = null
    private val gate = MembershipOperationGate()
    private var configRevision = 0L
    private var loadRevision = 0L
    private var disposed = false
    private var hasSelectedPeriod = false
    private val mutable = MutableStateFlow(AiMembershipUiState())
    val uiState = mutable.asStateFlow()

    init {
        scope.launch {
            AppSessionStore.sessionGeneration.collect {
                gate.invalidate(); loadRevision++
                mutable.value = AiMembershipUiState(currentPlan = canonicalPlan(AppSessionStore.currentUser.value), recovery = recovery.state.value)
            }
        }
        scope.launch { recovery.state.collect { state -> mutable.update { it.copy(recovery = state) } } }
        scope.launch { AppSessionStore.currentUser.collect { user -> updateCurrentPlan(user) } }
        runtimeConfigListener = runtimeConfigRepository.observe { result ->
            result.onSuccess { config ->
                if (config != runtimeConfig) {
                    runtimeConfig = config; configRevision++; loadRevision++; gate.invalidate()
                    mutable.update { it.copy(products = emptyList(), isLoading = false, isPurchasing = false,
                        successMessage = "", selectedAnnual = if (hasSelectedPeriod) it.selectedAnnual else config.defaultAnnualToggle, annualDiscountCopy = config.annualDiscountCopy) }
                    if (mutable.value.isOpen) loadProducts()
                }
            }.onFailure {
                runtimeConfig = AiMembershipRuntimeConfig(); configRevision++; loadRevision++; gate.invalidate()
                mutable.update { it.copy(products = emptyList(), isLoading = false, isPurchasing = false,
                    errorMessage = "Abo-Konfiguration nicht bestätigt. Neue Käufe bleiben gesperrt; Wiederherstellen bleibt verfügbar.") }
            }
        }
    }
    private fun context(): String {
        if (disposed) return ""
        val user = AppSessionStore.currentUser.value ?: return ""
        val uid = user.id?.takeIf(String::isNotBlank) ?: return ""
        if (FirebaseAuth.getInstance().currentUser?.uid != uid) return ""
        return uid + "|" + AppSessionStore.sessionGeneration.value + "|" + configRevision
    }
    private fun requireCurrent(ticket: MembershipOperationGate.Ticket) {
        check(gate.accepts(ticket, context())) { "Konto oder Abo-Konfiguration geändert. Storestatus vor Wiederholung prüfen." }
    }
    private fun canonicalPlan(user: User?) = when (user?.quotaPlan?.lowercase()) { "creator" -> "Creator"; "studio" -> "Studio"; "owner_unlimited" -> "Owner Unlimited"; "internal_team" -> "Internal Team"; "free", null -> "Free"; else -> "Kontostatus prüfen" }
    fun updateCurrentPlan(user: User?) { mutable.update { it.copy(currentPlan = canonicalPlan(user)) } }
    fun analyticsSource(reason: MembershipOpenReason) = when (reason) {
        MembershipOpenReason.Manual -> "manual"; MembershipOpenReason.CriticalUsage -> "critical_usage"
        MembershipOpenReason.FeatureLocked -> "feature_locked"; MembershipOpenReason.WorkflowLocked -> "workflow_locked"
        MembershipOpenReason.AgentLimit -> "agent_limit"; MembershipOpenReason.Settings -> "settings"
    }
    fun openMembership(reason: MembershipOpenReason, surface: String = "ai_chat") {
        mutable.update { it.copy(isOpen = true, reason = reason, surface = surface, successMessage = "", errorMessage = "") }
        analytics.track("membership_open", reason = analyticsSource(reason), surface = surface, currentPlan = mutable.value.currentPlan)
        loadProducts()
        recovery.request()
    }
    fun trackUpgradeAfterDeny(surface: String) { analytics.track("upgrade_after_deny", surface = surface, currentPlan = mutable.value.currentPlan) }
    fun closeMembership() { mutable.update { it.copy(isOpen = false) } }
    fun reloadProducts() { if (!mutable.value.isPurchasing && !mutable.value.isLoading) loadProducts() }
    fun hostUnavailable() { mutable.update { it.copy(errorMessage = "Storefenster gerade nicht verfügbar. Ansicht erneut öffnen und noch einmal versuchen.") } }
    fun setAnnualOption(enabled: Boolean) {
        if (!mutable.value.isPurchasing && !mutable.value.isLoading) {
            hasSelectedPeriod = true; mutable.update { it.copy(selectedAnnual = enabled, successMessage = "", errorMessage = "") }
        }
    }
    private fun loadProducts() {
        if (!runtimeConfig.canSell) {
            mutable.update { it.copy(products = emptyList(), isLoading = false, errorMessage = "Neue KI-Abos sind derzeit pausiert. Bestehende Käufe kannst du wiederherstellen.") }; return
        }
        if (context().isEmpty()) { mutable.update { it.copy(errorMessage = "Bitte zuerst anmelden.") }; return }
        val revision = ++loadRevision; val origin = context(); val config = runtimeConfig
        mutable.update { it.copy(isLoading = true, errorMessage = "", products = emptyList()) }
        scope.launch {
            try {
                val products = billing.queryMembershipProducts(config)
                ensureActive()
                if (revision == loadRevision && origin == context()) mutable.update { it.copy(products = products, isLoading = false) }
            } catch (error: Exception) {
                if (revision == loadRevision && origin == context()) mutable.update { it.copy(isLoading = false, errorMessage = "Storepreise konnten nicht geladen werden. Bitte erneut öffnen.") }
                if (error is CancellationException) throw error
            }
        }
    }
    fun purchaseSelectedPlan(activity: Activity, planLabel: String, onRefreshEntitlement: suspend () -> Unit) {
        if (!MembershipFlowPolicy.mayPurchase(AppSessionStore.currentUser.value?.resolvedRole?.rawValue)) {
            mutable.update { it.copy(errorMessage = "Kontostatus zuerst prüfen. Owner- und Teamkontingente werden zentral verwaltet; dafür keinen zusätzlichen Kauf starten.") }; return
        }
        if (!runtimeConfig.canSell || mutable.value.isPurchasing || mutable.value.isLoading) return
        val annual = mutable.value.selectedAnnual
        val selected = mutable.value.products.singleOrNull { it.planLabel == planLabel }
        val product = if (annual) selected?.yearly else selected?.monthly
        if (product == null || product.membershipOffer(annual) == null) {
            mutable.update { it.copy(errorMessage = "Die gewählte Laufzeit ist nicht verfügbar. Es wird keine andere Laufzeit gestartet.") }; return
        }
        val origin = context(); val uid = AppSessionStore.currentUser.value?.id?.takeIf(String::isNotBlank) ?: return
        if (origin != context()) return
        val ticket = gate.begin(origin, UUID.randomUUID().toString()) ?: return
        val recoveryTicket = recovery.beginPurchase() ?: run {
            gate.end(ticket); recovery.request(MembershipRecoveryReason.Manual)
            mutable.update { it.copy(errorMessage = "Vor einem neuen Kauf zuerst den vorhandenen Kaufstatus prüfen.") }; return
        }
        val accountID = MembershipFlowPolicy.accountID(uid)
        mutable.update { it.copy(isPurchasing = true, errorMessage = "", successMessage = "") }
        scope.launch {
            try {
                requireCurrent(ticket)
                val owned = billing.queryOwnedSubscriptions()
                ensureActive(); requireCurrent(ticket)
                // Any owned subscription in this app must be restored/reviewed first, including legacy or pending receipts.
                check(owned.isEmpty()) { "Es liegt bereits ein Storekauf vor. Käufe wiederherstellen oder im ursprünglichen Store verwalten." }
                val intent = MembershipPurchaseIntent(uid, UUID.randomUUID().toString(), "play_store", planLabel.lowercase(),
                    if (annual) "yearly" else "monthly", product.productId)
                admission.reserve(intent)
                ensureActive(); requireCurrent(ticket)
                val purchase = billing.launchSubscriptionPurchase(activity, product, annual, accountID)
                ensureActive(); requireCurrent(ticket)
                if (purchase == null) { admission.cancel(intent); ensureActive(); requireCurrent(ticket) }
                val message = when {
                    purchase == null -> "Kauf wurde abgebrochen."
                    purchase.pending -> MembershipFlowPolicy.purchaseMessage("pending", null)
                    else -> {
                        check(purchase.productId == product.productId) { "Unerwartetes Storeprodukt. Storestatus prüfen." }
                        val result = syncClient.requestAndroidSubscriptionSync(purchase.productId, purchase.purchaseToken, activity.packageName, purchase.orderId)
                        ensureActive(); requireCurrent(ticket)
                        onRefreshEntitlement(); ensureActive(); requireCurrent(ticket)
                        recovery.recordVerified(recoveryTicket, purchase.purchaseToken, result)
                        MembershipFlowPolicy.purchaseMessage(result.status, result.plan)
                    }
                }
                mutable.update { it.copy(successMessage = message) }
            } catch (error: Exception) {
                if (gate.accepts(ticket, context())) mutable.update { it.copy(errorMessage = "Kauf nicht bestätigt. Storestatus vor Wiederholung prüfen. " + error.message.orEmpty()) }
                if (error is CancellationException) throw error
            } finally {
                if (gate.end(ticket)) mutable.update { it.copy(isPurchasing = false) }
                recovery.endPurchase(recoveryTicket)
            }
        }
    }
    fun restore() { if (!mutable.value.isPurchasing) recovery.request(MembershipRecoveryReason.Manual) }
    fun dispose() { disposed = true; gate.invalidate(); runtimeConfigListener?.remove(); scope.cancel() }
    fun manageSubscriptions(activity: Activity) {
        if (mutable.value.isPurchasing) return
        try { activity.startActivity(android.content.Intent(android.content.Intent.ACTION_VIEW,
            android.net.Uri.parse("https://play.google.com/store/account/subscriptions"))) }
        catch (_: Exception) { mutable.update { it.copy(errorMessage = "Play-Store-Aboverwaltung konnte nicht geöffnet werden.") } }
    }
}
