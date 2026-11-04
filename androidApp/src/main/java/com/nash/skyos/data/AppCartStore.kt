package com.nash.skyos.data

import com.skydown.shared.model.CartItem
import com.nash.skyos.model.catalog.MerchCartBlocker
import com.nash.skyos.model.catalog.MerchCartAdditionCommit
import com.nash.skyos.model.catalog.MerchCartSelectionFailure
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import com.google.firebase.auth.FirebaseAuth
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.Job
import kotlinx.coroutines.launch
import kotlinx.coroutines.CancellationException

data class CartPersistenceState(val restoring: Boolean = true, val needsReview: Boolean = false,
    val message: String? = null)

object AppCartStore {
    private val mutableItems = MutableStateFlow<List<CartItem>>(emptyList())
    val items: StateFlow<List<CartItem>> = mutableItems
    private val mutablePersistence = MutableStateFlow(CartPersistenceState())
    val persistence: StateFlow<CartPersistenceState> = mutablePersistence
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)
    private var auth: FirebaseAuth? = null
    private var boundUid: String? = null
    private var bound = false
    private var generation = 0L
    private val mutableSessionGeneration = MutableStateFlow(0L)
    val sessionGeneration: StateFlow<Long> = mutableSessionGeneration

    @ConsistentCopyVisibility
    data class SessionLease internal constructor(val uid: String, internal val generation: Long)

    fun captureSession(uid: String): SessionLease {
        check(bound && boundUid == uid && auth?.currentUser?.uid == uid) { "Anmeldung wird aktualisiert." }
        return SessionLease(uid, generation)
    }

    fun isCurrent(lease: SessionLease): Boolean = bound && boundUid == lease.uid &&
        auth?.currentUser?.uid == lease.uid && generation == lease.generation
    private var pendingGuestMerge = false
    private var restoreJob: Job? = null
    private fun storageScope() = boundUid?.let { "account/$it" } ?: "guest"

    fun initialize() {
        if (auth != null) return
        auth = FirebaseAuth.getInstance()
        auth?.addAuthStateListener { session ->
                val uid = session.currentUser?.uid
                if (!bound || boundUid != uid) {
                    val carryGuest = bound && boundUid == null && uid != null
                    val guest = if (carryGuest) mutableItems.value else emptyList()
                    boundUid = uid; bound = true; generation += 1
                    mutableSessionGeneration.value = generation
                    pendingGuestMerge = carryGuest
                    mutableItems.value = emptyList()
                    restore(guest, carryGuest)
                }
            }
    }

    private fun restore(guest: List<CartItem> = emptyList(), includeGuest: Boolean = false) {
        restoreJob?.cancel()
        val epoch = generation
        val uid = boundUid
        val storage = storageScope()
        mutablePersistence.value = CartPersistenceState(restoring = true)
        restoreJob = scope.launch {
            try {
                val saved = CheckoutPendingStore.loadCart(storage).orEmpty()
                val guestSaved = if (includeGuest) CheckoutPendingStore.loadCart("guest").orEmpty() else emptyList()
                val merged = (saved + guestSaved + guest.map { CheckoutSelection.from(it) })
                    .groupBy { it.productId to it.variantId }.values.map { lines ->
                        val first = lines.first()
                        check(lines.all { it.size == first.size && it.color == first.color }) { "Auswahl benötigt eine Prüfung." }
                        first.copy(quantity = lines.maxOf { it.quantity })
                    }
                val restored = CheckoutSelectionRevalidation().restore(uid, merged)
                if (epoch != generation) return@launch
                check(auth?.currentUser?.uid == uid)
                CheckoutPendingStore.saveCart(storage, restored.map { CheckoutSelection.from(it) })
                if (includeGuest) CheckoutPendingStore.saveCart("guest", emptyList())
                mutableItems.value = restored
                pendingGuestMerge = false
                mutablePersistence.value = CartPersistenceState(restoring = false)
            } catch (error: Exception) {
                if (error is CancellationException) throw error
                if (epoch == generation) {
                    mutableItems.value = guest
                    mutablePersistence.value = CartPersistenceState(restoring = false, needsReview = true,
                        message = "Gesicherte Auswahl konnte nicht vollständig geprüft werden. Sie wurde nicht überschrieben. Bitte erneut laden oder ausdrücklich verwerfen.")
                }
            }
        }
    }

    fun retryPersistence() {
        if (!bound || mutablePersistence.value.restoring) return
        if (mutablePersistence.value.needsReview) restore(mutableItems.value, pendingGuestMerge) else setItems(mutableItems.value)
    }

    fun discardSavedCart() {
        if (!bound || mutablePersistence.value.restoring || auth?.currentUser?.uid != boundUid) return
        try {
            CheckoutPendingStore.saveCart(storageScope(), emptyList())
            if (pendingGuestMerge) CheckoutPendingStore.saveCart("guest", emptyList())
            pendingGuestMerge = false
            mutableItems.value = emptyList()
            mutablePersistence.value = CartPersistenceState(restoring = false)
        } catch (error: Exception) {
            android.util.Log.w("CartPersistence", "discard_cart_failed: ${error.javaClass.simpleName}")
            mutablePersistence.value = CartPersistenceState(restoring = false, needsReview = true,
                message = "Auswahl konnte nicht sicher zurückgesetzt werden. Offene Checkouts bleiben unabhängig davon erhalten.")
        }
    }

    fun setItems(items: List<CartItem>) {
        check(bound && auth?.currentUser?.uid == boundUid && !mutablePersistence.value.restoring && !mutablePersistence.value.needsReview) {
            "Warenkorb wird wiederhergestellt oder benötigt eine Prüfung. Bitte im Warenkorb fortfahren."
        }
        mutableItems.value = items
        try {
            CheckoutPendingStore.saveCart(storageScope(), items.map { CheckoutSelection.from(it) })
            mutablePersistence.value = CartPersistenceState(restoring = false)
        } catch (error: Exception) {
            android.util.Log.w("CartPersistence", "save_cart_failed: ${error.javaClass.simpleName}")
            mutablePersistence.value = CartPersistenceState(restoring = false,
                message = "Auswahl ist sichtbar, konnte aber nicht dauerhaft gesichert werden. Bitte vor der Bestellung erneut sichern.")
        }
    }

    fun update(transform: (List<CartItem>) -> List<CartItem>) {
        setItems(transform(mutableItems.value))
    }

    /** Add only: do not publish or acknowledge an unsaved selection. Other cart/recovery paths are unchanged. */
    fun commitAddition(expectedUID: String, transform: (List<CartItem>) -> List<CartItem>) {
        if (!bound || boundUid != expectedUID || auth?.currentUser?.uid != expectedUID ||
            mutablePersistence.value.restoring || mutablePersistence.value.needsReview) {
            throw MerchCartSelectionFailure(MerchCartBlocker.STATE_CHANGED)
        }
        val epoch = generation
        requireNoPendingAddition(expectedUID)
        val updated = transform(mutableItems.value)
        // Freeze the destination to the initiating account; never resolve another account's scope later.
        val additionScope = "account/$expectedUID"
        MerchCartAdditionCommit.commit(updated,
            isCurrent = { generation == epoch && boundUid == expectedUID && auth?.currentUser?.uid == expectedUID },
            persist = { CheckoutPendingStore.saveCart(additionScope, it.map { line -> CheckoutSelection.from(line) }) },
            publish = {
                mutableItems.value = it
                mutablePersistence.value = CartPersistenceState(restoring = false)
            },
        )
    }

    private fun requireNoPendingAddition(expectedUID: String) {
        val pending = try { CheckoutPendingStore.load(expectedUID) }
        catch (_: Exception) { throw MerchCartSelectionFailure(MerchCartBlocker.STORAGE) }
        if (pending != null) throw MerchCartSelectionFailure(MerchCartBlocker.STATE_CHANGED)
    }

    /** Pending intent has already been saved. Do not expose an unpersisted empty cart or start IO on failure. */
    fun commitReservedCheckout(lease: SessionLease, selection: List<CheckoutSelection>, isContextCurrent: () -> Boolean = { true }) {
        check(mutableItems.value.map { CheckoutSelection.from(it) }.groupingBy { it }.eachCount() ==
            selection.groupingBy { it }.eachCount()) { "Die Auswahl hat sich geändert. Bitte erneut prüfen." }
        commitRecoveredCheckout(lease, emptyList(), selection, isContextCurrent) {}
    }

    /** Checkout recovery/reservation only; pending is retained until its replacement cart is safely accepted. */
    fun commitRecoveredCheckout(lease: SessionLease, restored: List<CartItem>,
        selection: List<CheckoutSelection>, isContextCurrent: () -> Boolean = { true }, finishPending: () -> Unit) {
        val before = mutableItems.value
        val beforeSelection = before.map { CheckoutSelection.from(it) }
        check(before.isEmpty() || beforeSelection.groupingBy { it }.eachCount() == selection.groupingBy { it }.eachCount()) {
            "Warenkorb enthält eine andere Auswahl. Nichts wird überschrieben."
        }
        val replacement = restored.map { CheckoutSelection.from(it) }
        com.nash.skyos.model.catalog.CheckoutRecoveryCommit.run(
            isCurrent = { isCurrent(lease) && isContextCurrent() && mutableItems.value == before &&
                !mutablePersistence.value.restoring && !mutablePersistence.value.needsReview },
            persist = { CheckoutPendingStore.saveCart("account/${lease.uid}", replacement) },
            finishPending = finishPending,
            publish = {
                mutableItems.value = restored
                mutablePersistence.value = CartPersistenceState(restoring = false)
            },
        )
    }

    fun clear() {
        setItems(emptyList())
    }
}
