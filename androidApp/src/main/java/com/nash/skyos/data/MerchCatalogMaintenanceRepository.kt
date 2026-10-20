package com.nash.skyos.data

import com.google.firebase.auth.FirebaseAuth
import com.google.firebase.firestore.FieldValue
import com.google.firebase.firestore.FirebaseFirestore
import com.google.firebase.firestore.Source
import kotlinx.coroutines.tasks.await

data class MerchMaintenanceRecord(val id: String, val name: String, val description: String,
    val category: String, val colors: Int, val variants: Int, val images: Int,
    val visible: Boolean, val archived: Boolean, val options: List<MerchMaintenanceOption> = emptyList(),
    val categoryId: String = "")

data class MerchMaintenanceCategory(val id: String, val name: String, val visible: Boolean)
data class MerchMaintenanceCatalog(val records: List<MerchMaintenanceRecord>, val categories: List<MerchMaintenanceCategory>)

data class MerchMaintenanceOption(val id: String, val color: String, val size: String,
    val sku: String, val images: List<String>)

/** Owner-only maintenance. No price, cost, availability or payment mutation. */
class MerchCatalogMaintenanceRepository {
    private val db = FirebaseFirestore.getInstance()
    private val auth = FirebaseAuth.getInstance()
    private var originals = emptyMap<String, Map<String, Any>>()

    suspend fun load(uid: String): MerchMaintenanceCatalog {
        check(auth.currentUser?.uid == uid) { "Konto hat sich geändert." }
        val snapshot = db.collection("merchandise").get(Source.SERVER).await()
        val categories = db.collection("merchCategories").get(Source.SERVER).await()
        check(auth.currentUser?.uid == uid) { "Konto hat sich geändert." }
        check(!snapshot.metadata.isFromCache && !snapshot.metadata.hasPendingWrites()) { "Vollständige Serverdaten fehlen." }
        check(!categories.metadata.isFromCache && !categories.metadata.hasPendingWrites()) { "Vollständige Kategorien fehlen." }
        originals = snapshot.documents.associate { it.id to it.data.orEmpty() }
        val records = originals.map { (id, data) ->
            val variants = (data["variants"] as? List<*>)?.filterIsInstance<Map<*, *>>().orEmpty()
            MerchMaintenanceRecord(id, data["name"] as? String ?: "", data["description"] as? String ?: "",
                data["category"] as? String ?: data["categoryId"] as? String ?: "",
                variants.mapNotNull { it["color"] as? String }.distinct().size, variants.size,
                variants.sumOf { (it["imageURLs"] as? List<*>)?.size ?: 0 },
                data["isVisibleInApp"] == true, data["isArchived"] == true,
                variants.map { MerchMaintenanceOption(it["id"] as? String ?: "", it["color"] as? String ?: "",
                    it["size"] as? String ?: "", it["sku"] as? String ?: "",
                    (it["imageURLs"] as? List<*>)?.filterIsInstance<String>().orEmpty()) },
                categoryId = data["categoryId"] as? String ?: "")
        }.sortedBy { it.name.lowercase() }
        return MerchMaintenanceCatalog(records, categories.documents.map {
            MerchMaintenanceCategory(it.id, it.getString("name") ?: it.id, it.getBoolean("isVisibleInApp") == true)
        }.sortedBy { it.name.lowercase() })
    }

    suspend fun saveText(uid: String, id: String, name: String, description: String,
        options: List<MerchMaintenanceOption>, categoryId: String) {
        require(name.trim().isNotEmpty() && name.length <= 200 && description.length <= 10000) { "Name oder Beschreibung ungültig." }
        val expected = originals[id] ?: error("Bitte Katalog erneut laden.")
        val originalsOptions = (expected["variants"] as? List<*>)?.filterIsInstance<Map<*, *>>().orEmpty()
        require(options.size == originalsOptions.size && options.map { it.id }.toSet().size == options.size &&
            options.none { it.id.isBlank() }) { "Varianten sind nicht eindeutig. Bitte neu laden." }
        val updatedOptions = originalsOptions.map { original ->
            val option = options.single { it.id == original["id"] }
            require(option.color.length <= 100 && option.size.isNotBlank() && option.size.length <= 100 &&
                option.sku.isNotBlank() && option.sku.length <= 200 && option.images.size <= 8) { "Variantenangaben ungültig." }
            option.images.forEach {
                val uri = java.net.URI(it)
                require(uri.scheme.equals("https", true) && !uri.host.isNullOrBlank() && uri.userInfo == null) { "Bilder benötigen gültige HTTPS-Adressen." }
            }
            original.entries.associate { it.key.toString() to it.value }.toMutableMap().apply {
                put("color", option.color.trim()); put("size", option.size.trim()); put("sku", option.sku.trim())
                put("imageURLs", option.images)
            }
        }
        require(options.map { it.color.trim().lowercase() to it.size.trim().lowercase() }.distinct().size == options.size) {
            "Farbe und Größe dürfen nicht doppelt vorkommen."
        }
        require(options.map { it.sku.trim().lowercase() }.distinct().size == options.size) { "SKUs müssen innerhalb des Pieces eindeutig sein." }
        val reference = db.collection("merchandise").document(id)
        require(categoryId.isBlank() || (categoryId.length <= 200 && '/' !in categoryId)) { "Kategorie ungültig." }
        db.runTransaction { transaction ->
            check(auth.currentUser?.uid == uid) { "Konto hat sich geändert." }
            val current = transaction.get(reference)
            check(current.exists() && current.data == expected) { "Das Piece wurde inzwischen geändert. Bitte neu laden." }
            if (categoryId.isNotBlank()) {
                val category = transaction.get(db.collection("merchCategories").document(categoryId))
                check(category.exists()) { "Kategorie wurde entfernt. Bitte neu laden." }
                check(expected["isVisibleInApp"] != true || category.getBoolean("isVisibleInApp") == true) {
                    "Sichtbare Pieces benötigen eine sichtbare Kategorie."
                }
            }
            transaction.update(reference, mapOf("name" to name.trim(), "description" to description.trim(),
                "categoryId" to categoryId,
                "variants" to updatedOptions,
                "updatedAt" to FieldValue.serverTimestamp()))
        }.await()
        check(auth.currentUser?.uid == uid) { "Konto hat sich geändert." }
    }
}
