package com.nash.skyos.data

import com.google.firebase.auth.FirebaseAuth
import com.google.firebase.firestore.FieldValue
import com.google.firebase.firestore.FirebaseFirestore
import com.google.firebase.firestore.Source
import com.nash.skyos.model.catalog.MerchPriceGateway
import com.nash.skyos.model.catalog.MerchPriceDocuments
import com.nash.skyos.model.catalog.MerchPriceWrites
import kotlinx.coroutines.tasks.await
import com.skydown.shared.model.isPlatformOwner
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch

/** Fixed catalog paths only; rules remain the owner authority. No order/payment access. */
class FirestoreMerchPriceGateway : MerchPriceGateway {
    private val auth = FirebaseAuth.getInstance()
    private val db = FirebaseFirestore.getInstance()
    private val uid = auth.currentUser?.uid
    private val openingLease = uid?.let(AppSessionStore::captureSession)
    private var invalidated = uid == null
    private var onRevoked: (() -> Unit)? = null
    override val active: Boolean get() = !invalidated && uid != null && auth.currentUser?.uid == uid &&
        openingLease != null && AppSessionStore.isCurrent(openingLease) &&
        AppSessionStore.currentUser.value?.isPlatformOwner == true
    override fun observeInvalidation(onInvalidated: () -> Unit): AutoCloseable {
        onRevoked = onInvalidated
        val listener = FirebaseAuth.AuthStateListener {
            if (uid == null || it.currentUser?.uid != uid) { invalidated = true; onInvalidated() }
        }
        auth.addAuthStateListener(listener)
        val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)
        scope.launch {
            AppSessionStore.sessionGeneration.collect {
                if (!active) { invalidated = true; onInvalidated() }
            }
        }
        if (!active) onInvalidated()
        return AutoCloseable { onRevoked = null; scope.cancel(); auth.removeAuthStateListener(listener) }
    }
    private suspend fun <T> ownerCall(block: suspend () -> T): T = try { block() }
    catch (error: Exception) {
        if (active && MerchOwnerAccessFailure.isDenied(error)) { invalidated = true; onRevoked?.invoke() }
        throw error
    }
    override suspend fun load(id: String): MerchPriceDocuments = ownerCall {
        check(active) { "Konto hat sich geändert." }
        val product = db.collection("merchandise").document(id).get(Source.SERVER).await()
        val costs = db.collection("merchandiseCosts").document(id).get(Source.SERVER).await()
        check(active) { "Konto hat sich geändert." }
        check(!product.metadata.isFromCache && !product.metadata.hasPendingWrites() &&
            !costs.metadata.isFromCache && !costs.metadata.hasPendingWrites()) { "Vollständige Serverdaten fehlen." }
        MerchPriceDocuments(product.data, costs.data)
    }
    override suspend fun commit(id: String, categoryId: String?, transform: (MerchPriceDocuments) -> MerchPriceWrites) = ownerCall {
        val publicRef = db.collection("merchandise").document(id)
        val privateRef = db.collection("merchandiseCosts").document(id)
        val categoryRef = categoryId?.let { db.collection("merchCategories").document(it) }
        db.runTransaction { tx ->
            check(active) { "Konto hat sich geändert." }
            val publicData = tx.get(publicRef).data
            val privateData = tx.get(privateRef).data
            val categoryData = categoryRef?.let { tx.get(it).data }
            check(active) { "Konto hat sich geändert." }
            val mutation = transform(MerchPriceDocuments(publicData, privateData, categoryData))
            val publicUpdate = mutation.publicValues.toMutableMap().apply {
                mutation.publicDeletes.forEach { put(it, FieldValue.delete()) }; put("updatedAt", FieldValue.serverTimestamp())
            }
            // Replace the complete CAS-checked private document, preserving unknown keys.
            // merge=true would retain a cleared nested variant-cost entry.
            val privateUpdate = privateData.orEmpty().toMutableMap().apply {
                mutation.privateDeletes.forEach { remove(it) }; putAll(mutation.privateValues)
                put("updatedAt", FieldValue.serverTimestamp())
            }
            tx.update(publicRef, publicUpdate)
            tx.set(privateRef, privateUpdate)
        }.await()
        check(active) { "Konto hat sich geändert." }
    }
}
