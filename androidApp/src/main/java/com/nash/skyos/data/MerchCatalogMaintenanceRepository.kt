package com.nash.skyos.data

import com.google.firebase.auth.FirebaseAuth
import com.google.firebase.firestore.FieldValue
import com.google.firebase.firestore.FirebaseFirestore
import com.google.firebase.firestore.Source
import kotlinx.coroutines.tasks.await

data class MerchMaintenanceRecord(val id: String, val name: String, val description: String,
    val category: String, val colors: Int, val variants: Int, val images: Int,
    val visible: Boolean, val archived: Boolean)

/** Owner-only maintenance. No price, cost, availability or payment mutation. */
class MerchCatalogMaintenanceRepository {
    private val db = FirebaseFirestore.getInstance()
    private val auth = FirebaseAuth.getInstance()
    private var originals = emptyMap<String, Map<String, Any>>()

    suspend fun load(uid: String): List<MerchMaintenanceRecord> {
        check(auth.currentUser?.uid == uid) { "Konto hat sich geändert." }
        val snapshot = db.collection("merchandise").get(Source.SERVER).await()
        check(auth.currentUser?.uid == uid) { "Konto hat sich geändert." }
        check(!snapshot.metadata.isFromCache && !snapshot.metadata.hasPendingWrites()) { "Vollständige Serverdaten fehlen." }
        originals = snapshot.documents.associate { it.id to it.data.orEmpty() }
        return originals.map { (id, data) ->
            val variants = (data["variants"] as? List<*>)?.filterIsInstance<Map<*, *>>().orEmpty()
            MerchMaintenanceRecord(id, data["name"] as? String ?: "", data["description"] as? String ?: "",
                data["category"] as? String ?: data["categoryId"] as? String ?: "",
                variants.mapNotNull { it["color"] as? String }.distinct().size, variants.size,
                variants.sumOf { (it["imageURLs"] as? List<*>)?.size ?: 0 },
                data["isVisibleInApp"] == true, data["isArchived"] == true)
        }.sortedBy { it.name.lowercase() }
    }

    suspend fun saveText(uid: String, id: String, name: String, description: String) {
        require(name.trim().isNotEmpty() && name.length <= 200 && description.length <= 10000) { "Name oder Beschreibung ungültig." }
        val expected = originals[id] ?: error("Bitte Katalog erneut laden.")
        val reference = db.collection("merchandise").document(id)
        db.runTransaction { transaction ->
            check(auth.currentUser?.uid == uid) { "Konto hat sich geändert." }
            val current = transaction.get(reference)
            check(current.exists() && current.data == expected) { "Das Piece wurde inzwischen geändert. Bitte neu laden." }
            transaction.update(reference, mapOf("name" to name.trim(), "description" to description.trim(),
                "updatedAt" to FieldValue.serverTimestamp()))
        }.await()
        check(auth.currentUser?.uid == uid) { "Konto hat sich geändert." }
    }
}
