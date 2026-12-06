package com.nash.skyos.data

import com.google.firebase.auth.FirebaseAuth
import com.google.firebase.firestore.CollectionReference
import com.google.firebase.firestore.FirebaseFirestore
import com.google.firebase.firestore.SetOptions
import com.google.firebase.firestore.Transaction
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.Job
import kotlinx.coroutines.currentCoroutineContext
import kotlinx.coroutines.ensureActive
import kotlinx.coroutines.tasks.await

internal class FirebaseArtistPageMutationWriter(private val firestore: FirebaseFirestore) {
    suspend fun save(page: ArtistPageUi, previous: ArtistPageUi? = null) {
        currentCoroutineContext().ensureActive()
        val baseline = previous ?: page
        val version = baseline.mutationVersion ?: if (baseline.isPlaceholder)
            ArtistPageMutationVersion(ArtistPageExpectedDocument(baseline.slug, false, null), baseline.artistName)
        else throw ArtistPageMutationFailure(ArtistPageMutationFailure.Reason.MissingBaseline)
        val name = page.artistName.trim()
        val destination = version.source.id
        if (name.isEmpty() || !version.source.id.startsWith(page.brand.rawValue + "-") ||
            version.source.id.contains('/') || destination.contains('/')) throw ArtistPageMutationFailure(ArtistPageMutationFailure.Reason.InvalidIdentity)
        val mirror = ArtistPageMutationPayload.mirrorID(page)?.let { id ->
            version.related.firstOrNull { it.id == id } ?: ArtistPageExpectedDocument(id, false, null)
        }
        val request = ArtistPageMutationRequest.preservingIdentity(version.source, artistPageDocumentId(page.brand, name),
            name != version.baselineName.trim(), mirror)
        val payload = ArtistPageMutationPayload.make(page, destination, version)
        val mirrorPayload = ArtistPageMutationPayload.mirror(page)
        transaction { transaction, check ->
            ArtistPageMutationDriver.save(request, FirestoreArtistPageMutationPort(transaction,
                firestore.collection("artistPages"), check, destination, payload, mirror?.id, mirrorPayload))
        }
    }
    suspend fun delete(page: ArtistPageUi) {
        val expected = page.mutationVersion?.source ?: throw ArtistPageMutationFailure(ArtistPageMutationFailure.Reason.MissingBaseline)
        if (expected.id != page.slug || expected.id.isEmpty() || expected.id.contains('/'))
            throw ArtistPageMutationFailure(ArtistPageMutationFailure.Reason.InvalidIdentity)
        transaction { transaction, check ->
            ArtistPageMutationDriver.delete(expected, FirestoreArtistPageMutationPort(transaction, firestore.collection("artistPages"), check))
        }
    }
    private suspend fun transaction(operation: (Transaction, () -> Unit) -> Unit) {
        val uid = FirebaseAuth.getInstance().currentUser?.uid
        val lease = uid?.let(AppSessionStore::captureSession) ?: throw CancellationException("Account changed")
        val job = currentCoroutineContext()[Job]
        val check: () -> Unit = {
            job?.ensureActive()
            if (!AppSessionStore.isCurrent(lease) || FirebaseAuth.getInstance().currentUser?.uid != uid)
                throw CancellationException("Account changed")
        }
        check()
        firestore.runTransaction { transaction -> check(); operation(transaction, check); check() }.await()
        check()
    }
}

private class FirestoreArtistPageMutationPort(
    val transaction: Transaction, val collection: CollectionReference, val check: () -> Unit,
    val destinationID: String? = null, val payload: Map<String, Any?> = emptyMap(),
    val mirrorID: String? = null, val mirrorPayload: Map<String, Any?> = emptyMap(),
) : ArtistPageMutationPort {
    /** Fields read inside this transaction, so legacy fields can be removed on write. */
    private val storedData = mutableMapOf<String, Map<String, Any?>?>()
    override fun read(id: String): ArtistPageMutationDocument {
        check()
        val document = transaction.get(collection.document(id))
        check()
        storedData[id] = document.data
        val desired = if (id == destinationID) payload else if (id == mirrorID) mirrorPayload else emptyMap()
        return ArtistPageMutationDocument(document.exists(), ArtistPageDocumentFingerprint.token(document.data),
            desired.isNotEmpty() && ArtistPageDocumentFingerprint.matches(document.data, desired))
    }
    override fun writeDestination(id: String) { check(); transaction.set(collection.document(id),
        ArtistPageMutationPayload.removingLegacyFields(payload, storedData[id]), SetOptions.merge()) }
    override fun writeMirror(id: String) { check(); transaction.update(collection.document(id),
        ArtistPageMutationPayload.removingLegacyFields(mirrorPayload, storedData[id])) }
    override fun remove(id: String) { check(); transaction.delete(collection.document(id)) }
}
