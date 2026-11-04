package com.nash.skyos.data

import com.google.firebase.auth.FirebaseAuth
import com.skydown.shared.model.isPlatformOwner
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.launch

/** Existing local auth/owner checks, separate from the testable fulfillment state machine. */
class FirebaseManualFulfillmentAccess(private val auth: FirebaseAuth = FirebaseAuth.getInstance()) : ManualFulfillmentAccess {
    private val openingUID = auth.currentUser?.uid
    private val openingLease = openingUID?.let(AppSessionStore::captureSession)

    override fun isCurrent(): Boolean = openingUID != null && openingLease != null &&
        AppSessionStore.isCurrent(openingLease) && auth.currentUser?.uid == openingUID &&
        AppSessionStore.currentUser.value?.id == openingUID && AppSessionStore.currentUser.value?.isPlatformOwner == true

    override fun observe(scope: CoroutineScope, onInvalidated: () -> Unit): () -> Unit {
        val observer = FirebaseAuth.AuthStateListener { if (!isCurrent()) onInvalidated() }
        auth.addAuthStateListener(observer)
        val generation = scope.launch { AppSessionStore.sessionGeneration.collect { if (!isCurrent()) onInvalidated() } }
        val user = scope.launch { AppSessionStore.currentUser.collect { if (!isCurrent()) onInvalidated() } }
        return { auth.removeAuthStateListener(observer); generation.cancel(); user.cancel() }
    }
}
