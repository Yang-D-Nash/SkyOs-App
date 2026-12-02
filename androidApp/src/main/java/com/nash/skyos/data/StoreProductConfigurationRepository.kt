package com.nash.skyos.data

import com.google.firebase.firestore.FieldValue
import com.google.firebase.firestore.FirebaseFirestore
import com.google.firebase.firestore.Source
import com.google.firebase.firestore.SetOptions
import com.nash.skyos.model.StoreProductConfiguration
import com.nash.skyos.model.StoreProductConfigurationServing
import com.nash.skyos.model.StoreProductConfigurationSnapshot
import com.nash.skyos.model.StoreProductConfigurationMutation
import java.util.UUID
import kotlinx.coroutines.tasks.await

/** Fixed public configuration path; CAS guards the entire subscription map, never other payment routes. */
class StoreProductConfigurationRepository(private val session: OwnerOperationSession,
    private val db: FirebaseFirestore = FirebaseFirestore.getInstance()) : StoreProductConfigurationServing {
    private var token: String? = null
    private var original: Any? = null
    override suspend fun load(): StoreProductConfigurationSnapshot = session.run {
        val snapshot = db.collection("appConfig").document("paymentMethods").get(Source.SERVER).await()
        check(!snapshot.metadata.isFromCache && !snapshot.metadata.hasPendingWrites()) { "Bestätigte Serverdaten fehlen." }
        val raw = snapshot.get("aiSubscriptions")
        check(raw == null || raw is Map<*, *>) { "Unbekanntes Abo-Konfigurationsformat. Nicht überschreiben." }
        val data = raw.orEmpty()
        val decoded = StoreProductConfiguration.decode(data)
        val id = UUID.randomUUID().toString(); original = raw; token = id
        StoreProductConfigurationSnapshot(decoded, id)
    }
    override suspend fun save(draft: StoreProductConfiguration, expectedToken: String) = session.run {
        require(draft.issue == null) { draft.issue.orEmpty() }
        check(token == expectedToken) { "Serverstand zuerst laden." }
        val expected = original; val submitted = draft.normalized()
        val reference = db.collection("appConfig").document("paymentMethods")
        db.runTransaction { transaction ->
            session.validate()
            val actual = transaction.get(reference).get("aiSubscriptions")
            check(actual == null || actual is Map<*, *>) { "Unbekanntes Abo-Konfigurationsformat." }
            fun mapped(value: Any?) = (value as? Map<*, *>)?.entries?.associate { it.key.toString() to it.value }
            val updated = StoreProductConfigurationMutation.prepare(mapped(actual), mapped(expected), submitted)
            transaction.set(reference, mapOf("aiSubscriptions" to updated, "updatedAt" to FieldValue.serverTimestamp()), SetOptions.merge())
            Unit
        }.await()
        token = null; original = null
    }
}
