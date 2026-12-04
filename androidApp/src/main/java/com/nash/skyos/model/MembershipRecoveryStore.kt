package com.nash.skyos.model

import java.util.UUID
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.currentCoroutineContext
import kotlinx.coroutines.ensureActive
import kotlinx.coroutines.isActive
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow

/** Main-dispatcher caller owns lifetime. No SDKs, timers, purchase launch, cancellation or entitlement grant. */
class MembershipRecoveryStore(private val service: MembershipRecoveryServing,
    private val current: () -> MembershipRecoveryContext?, private val binding: (String) -> String,
    private val configured: () -> Set<String>, private val provider: String,
    private val now: () -> Long = System::currentTimeMillis) {
    private val gate = MembershipOperationGate()
    private var origin: MembershipRecoveryContext? = null
    private var lastAttempt: Long? = null
    private var cachedProofs: List<String>? = null
    private var cachedAt: Long? = null
    private var rerun = false
    private val mutable = MutableStateFlow(MembershipRecoveryState())
    val state = mutable.asStateFlow()
    private fun key(c: MembershipRecoveryContext) = c.accountID + "|" + c.revision
    fun invalidate() {
        gate.invalidate(); origin = null; lastAttempt = null; cachedProofs = null; cachedAt = null; rerun = false
        mutable.value = MembershipRecoveryState()
    }
    fun beginPurchase(): MembershipOperationGate.Ticket? {
        val c = current() ?: return null
        if (c != origin || state.value.blocksPurchase) return null
        return gate.begin(key(c), UUID.randomUUID().toString())?.also { mutable.value = MembershipRecoveryState(MembershipRecoveryPhase.Checking) }
    }
    fun endPurchase(ticket: MembershipOperationGate.Ticket) {
        if (gate.end(ticket) && state.value.phase != MembershipRecoveryPhase.Confirmed) { lastAttempt = null; mutable.value = MembershipRecoveryState(MembershipRecoveryPhase.Unresolved) }
    }
    fun recordVerified(ticket: MembershipOperationGate.Ticket, proofs: List<String>, result: MembershipRecoveryConfirmation) {
        val c = current() ?: return
        if (c != origin || !gate.accepts(ticket, key(c)) || result.status != "active" || result.provider != provider ||
            result.plan !in listOf("creator", "studio") || proofs.isEmpty() || proofs.any(String::isBlank)) return
        cachedProofs = proofs.sorted(); cachedAt = now(); lastAttempt = now()
        mutable.value = MembershipRecoveryState(MembershipRecoveryPhase.Confirmed)
    }
    suspend fun resume(reason: MembershipRecoveryReason = MembershipRecoveryReason.Automatic) {
        val c = current() ?: run { invalidate(); return }
        if (origin != c) { invalidate(); origin = c }
        if (gate.active != null) {
            if (reason == MembershipRecoveryReason.Event || reason == MembershipRecoveryReason.Foreground) { rerun = true }
            return
        }
        rerun = false
        val elapsed = lastAttempt?.let { now() - it }
        if (reason == MembershipRecoveryReason.Automatic && elapsed != null && elapsed in 0 until 30_000) return
        if (reason == MembershipRecoveryReason.Foreground && state.value.phase == MembershipRecoveryPhase.None &&
            elapsed != null && elapsed in 0 until 300_000) return
        val ticket = gate.begin(key(c), UUID.randomUUID().toString()) ?: return
        lastAttempt = now(); mutable.value = MembershipRecoveryState(MembershipRecoveryPhase.Checking)
        fun requireCurrent() {
            check(current() == c && gate.accepts(ticket, key(c))) { "Recovery context changed" }
        }
        fun publish(phase: MembershipRecoveryPhase) { requireCurrent(); mutable.value = MembershipRecoveryState(phase) }
        try {
            var inspectionFailed = false
            val admission = try { service.inspect(c.accountID) }
                catch (e: Exception) {
                    if (e is CancellationException) { throw e }
                    inspectionFailed = true
                    null
                }
            currentCoroutineContext().ensureActive(); requireCurrent()
            if (inspectionFailed) { publish(MembershipRecoveryPhase.Retry); return }
            val raw = service.owned().distinct()
            val owned = raw.distinctBy { it.proof to it.productID }
            currentCoroutineContext().ensureActive(); requireCurrent()
            if (raw.size != owned.size) { publish(MembershipRecoveryPhase.Review); return }
            if (admission?.provider != null && admission.provider != provider && (admission.status == "reserved" || owned.isNotEmpty())) {
                publish(MembershipRecoveryPhase.Review); return
            }
            val ids = configured()
            if (owned.any { it.productID !in ids || it.proof.isBlank() || it.binding != binding(c.accountID) } || owned.size > 1) {
                publish(MembershipRecoveryPhase.Review); return
            }
            if (owned.any { it.pending }) { publish(MembershipRecoveryPhase.Pending); return }
            if (owned.isEmpty()) {
                publish(if (admission?.status == "reserved") MembershipRecoveryPhase.Unresolved else MembershipRecoveryPhase.None); return
            }
            val proofs = owned.map { it.proof }.sorted()
            val age = cachedAt?.let { now() - it }
            if (reason != MembershipRecoveryReason.Manual && proofs == cachedProofs && age != null && age in 0 until 30_000) {
                publish(MembershipRecoveryPhase.Confirmed); return
            }
            val result = service.sync(owned, c.accountID)
            currentCoroutineContext().ensureActive(); requireCurrent()
            if (result.status == "active" && result.provider == provider && result.plan in listOf("creator", "studio")) {
                service.refresh(c); currentCoroutineContext().ensureActive(); requireCurrent()
                cachedProofs = proofs; cachedAt = now(); publish(MembershipRecoveryPhase.Confirmed)
            } else publish(if (result.status == "pending") MembershipRecoveryPhase.Pending else MembershipRecoveryPhase.Unresolved)
        } catch (e: Exception) {
            if (current() == c && gate.accepts(ticket, key(c))) mutable.value = MembershipRecoveryState(MembershipRecoveryPhase.Retry)
            if (e is CancellationException) throw e
        } finally {
            if (gate.end(ticket) && rerun && current() == c && currentCoroutineContext().isActive) {
                rerun = false; resume(MembershipRecoveryReason.Event)
            }
        }
    }
}
