package com.nash.skyos.data

import com.google.firebase.auth.FirebaseAuth
import com.google.firebase.firestore.FieldValue
import com.google.firebase.firestore.FirebaseFirestore
import com.google.firebase.firestore.Source
import kotlinx.coroutines.tasks.await
import com.skydown.shared.model.MerchSizeGuide
import com.skydown.shared.model.MerchSizeGuideRow
import com.nash.skyos.model.catalog.MerchCategoryInput
import com.nash.skyos.model.catalog.CategoryReferenceSummary

data class MerchMaintenanceRecord(val id: String, val name: String, val description: String,
    val category: String, val colors: Int, val variants: Int, val images: Int,
    val visible: Boolean, val archived: Boolean, val options: List<MerchMaintenanceOption> = emptyList(),
    val categoryId: String = "", val productImages: List<String> = emptyList(), val coverImage: String = "",
    val sizeGuide: MerchSizeGuide? = null)

data class MerchMaintenanceCategory(val id: String, val name: String, val visible: Boolean,
    val subtitle: String = "", val sortOrder: Int = 0, val imageURL: String = "", val slug: String = "", val loadedRevision: String = "")
data class MerchMaintenanceCatalog(val records: List<MerchMaintenanceRecord>, val categories: List<MerchMaintenanceCategory>)

data class MerchMaintenanceOption(val id: String, val color: String, val size: String,
    val sku: String, val images: List<String>)

/** Owner-only maintenance. No price, cost, availability or payment mutation. */
class MerchCatalogMaintenanceRepository {
    private val db = FirebaseFirestore.getInstance()
    private val auth = FirebaseAuth.getInstance()
    private var originals = emptyMap<String, Map<String, Any>>()
    private var originalCategories = emptyMap<String, Map<String, Any>>()
    private var categoryRevisions = emptyMap<String, String>()

    suspend fun archive(uid: String, id: String) {
        val expected = originals[id] ?: error("Bitte Bestand neu laden.")
        val reference = db.collection("merchandise").document(id)
        db.runTransaction { transaction ->
            check(auth.currentUser?.uid == uid) { "Konto hat sich geändert." }
            check(transaction.get(reference).data == expected) { "Piece wurde inzwischen geändert. Bitte neu laden." }
            transaction.update(reference, mapOf("isArchived" to true, "isVisibleInApp" to false,
                "available" to false, "availableForSale" to false, "updatedAt" to FieldValue.serverTimestamp()))
        }.await()
        check(auth.currentUser?.uid == uid) { "Konto hat sich geändert." }
    }

    suspend fun createDraft(uid: String, id: String, name: String, description: String,
        colors: List<String>, sizes: List<String>, categoryId: String) {
        require(id.matches(Regex("draft-[a-f0-9-]{36}")) && name.trim().isNotEmpty() && name.length <= 200 &&
            description.length <= 10000) { "Produktangaben ungültig." }
        require(colors.isNotEmpty() && sizes.isNotEmpty() && colors.size <= 10 && sizes.size <= 20 &&
            colors.all { it.isNotBlank() && it.length <= 100 } && sizes.all { it.isNotBlank() && it.length <= 100 } &&
            colors.map { it.lowercase(java.util.Locale.ROOT) }.distinct().size == colors.size &&
            sizes.map { it.lowercase(java.util.Locale.ROOT) }.distinct().size == sizes.size) { "Farben und Größen müssen eindeutig sein." }
        require(categoryId.isBlank() || categoryId.matches(Regex("[A-Za-z0-9_-]{1,200}"))) { "Kategorie ungültig." }
        val variants = colors.flatMapIndexed { colorIndex, color -> sizes.mapIndexed { sizeIndex, size ->
            val variantId = "$id-c${colorIndex + 1}-s${sizeIndex + 1}"
            mapOf("id" to variantId, "title" to "$color / $size", "color" to color.trim(), "size" to size.trim(),
                "sku" to variantId.uppercase(java.util.Locale.ROOT), "price" to 0.0, "currency" to "EUR",
                "availableForSale" to false, "imageURLs" to emptyList<String>())
        } }
        val reference = db.collection("merchandise").document(id)
        db.runTransaction { transaction ->
            check(auth.currentUser?.uid == uid) { "Konto hat sich geändert." }
            check(!transaction.get(reference).exists()) { "Dieser Entwurf wurde bereits angelegt. Bitte Bestand neu laden." }
            if (categoryId.isNotBlank()) check(transaction.get(db.collection("merchCategories").document(categoryId)).exists()) {
                "Kategorie wurde entfernt. Bitte neu laden."
            }
            transaction.set(reference, mapOf("name" to name.trim(), "description" to description.trim(),
                "price" to 0.0, "currency" to "EUR", "source" to "manual", "isVisibleInApp" to false,
                "available" to false, "availableForSale" to false, "isArchived" to false,
                "featured" to false, "sortOrder" to 0, "categoryId" to categoryId,
                "imageURLs" to emptyList<String>(), "imageUrls" to emptyList<String>(), "variants" to variants,
                "fulfillmentProvider" to "manual", "trackInventory" to false,
                "createdAt" to FieldValue.serverTimestamp(), "updatedAt" to FieldValue.serverTimestamp()))
        }.await()
        check(auth.currentUser?.uid == uid) { "Konto hat sich geändert." }
    }

    suspend fun load(uid: String): MerchMaintenanceCatalog {
        check(auth.currentUser?.uid == uid) { "Konto hat sich geändert." }
        val snapshot = db.collection("merchandise").get(Source.SERVER).await()
        val categories = db.collection("merchCategories").get(Source.SERVER).await()
        check(auth.currentUser?.uid == uid) { "Konto hat sich geändert." }
        check(!snapshot.metadata.isFromCache && !snapshot.metadata.hasPendingWrites()) { "Vollständige Serverdaten fehlen." }
        check(!categories.metadata.isFromCache && !categories.metadata.hasPendingWrites()) { "Vollständige Kategorien fehlen." }
        originals = snapshot.documents.associate { it.id to it.data.orEmpty() }
        originalCategories = categories.documents.associate { it.id to it.data.orEmpty() }
        categoryRevisions = originalCategories.keys.associateWith { java.util.UUID.randomUUID().toString() }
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
                categoryId = data["categoryId"] as? String ?: "",
                productImages = ((data["imageURLs"] ?: data["imageUrls"]) as? List<*>)?.filterIsInstance<String>().orEmpty(),
                coverImage = data["customImageOverride"] as? String ?: "",
                sizeGuide = (data["sizeGuide"] as? Map<*, *>)?.let { guide ->
                    MerchSizeGuide(guide["unit"] as? String ?: "",
                        (guide["sizes"] as? List<*>)?.filterIsInstance<String>().orEmpty(),
                        (guide["rows"] as? List<*>)?.filterIsInstance<Map<*, *>>()?.map { row ->
                            MerchSizeGuideRow(row["label"] as? String ?: "", (row["values"] as? List<*>)?.filterIsInstance<String>().orEmpty())
                        }.orEmpty(), guide["note"] as? String ?: "", guide["verifiedOn"] as? String ?: "")
                })
        }.sortedBy { it.name.lowercase() }
        return MerchMaintenanceCatalog(records, categories.documents.map {
            MerchMaintenanceCategory(it.id, it.getString("name") ?: it.id, it.getBoolean("isVisibleInApp") ?: true,
                it.getString("subtitle").orEmpty(), (it.getLong("sortOrder") ?: 0).toInt(),
                it.getString("imageURL").orEmpty(), it.getString("slug").orEmpty(), categoryRevisions.getValue(it.id))
        }.sortedWith(compareBy<MerchMaintenanceCategory> { it.sortOrder }.thenBy { it.name.lowercase() }))
    }

    suspend fun saveCategory(uid: String, category: MerchMaintenanceCategory, creating: Boolean) {
        require(category.id.matches(Regex("[A-Za-z0-9_-]{1,200}")) && category.name.trim().isNotEmpty() &&
            category.name.length <= 100 && category.subtitle.length <= 1000 && category.sortOrder in 0..100000) {
            "Name, Beschreibung oder Sortierung ungültig."
        }
        if (category.imageURL.isNotBlank()) {
            val uri = java.net.URI(category.imageURL.trim())
            require(uri.scheme.equals("https", true) && !uri.host.isNullOrBlank() && uri.userInfo == null) { "Bild benötigt eine HTTPS-Adresse." }
        }
        val expected = originalCategories[category.id]
        check(creating || expected != null) { "Kategorie bitte neu laden." }
        check(creating || CategoryReferenceSummary.matchesLoadedRevision(category.loadedRevision, categoryRevisions[category.id])) {
            "Der geladene Katalogstand hat sich geändert. Kategorie schließen und neu öffnen; Entwurf vorher sichern."
        }
        val reference = db.collection("merchCategories").document(category.id)
        db.runTransaction { transaction ->
            check(auth.currentUser?.uid == uid) { "Konto hat sich geändert." }
            val current = transaction.get(reference)
            check(if (creating) !current.exists() else current.exists() && current.data == expected) {
                "Kategorie wurde inzwischen geändert. Bitte neu laden."
            }
            // Soft visibility only: keep the category document and every product reference.
            val payload = mapOf("name" to category.name.trim(), "subtitle" to category.subtitle.trim(),
                "slug" to MerchCategoryInput.slug(category.slug, category.name, category.id), "imageURL" to category.imageURL.trim(),
                "sortOrder" to category.sortOrder, "isVisibleInApp" to category.visible,
                "updatedAt" to FieldValue.serverTimestamp())
            if (creating) transaction.set(reference, payload) else transaction.update(reference, payload)
        }.await()
        check(auth.currentUser?.uid == uid) { "Konto hat sich geändert." }
    }

    suspend fun saveText(uid: String, id: String, name: String, description: String,
        options: List<MerchMaintenanceOption>, categoryId: String, productImages: List<String>, coverImage: String,
        sizeGuide: MerchSizeGuide?) {
        require(sizeGuide == null || sizeGuide.isValid) { "Größentabelle ungültig: Maße in cm, vollständige Werte und Hinweis erforderlich." }
        require(productImages.size <= 8) { "Maximal acht Produktbilder." }
        productImages.forEach {
            val uri = java.net.URI(it)
            require(uri.scheme.equals("https", true) && !uri.host.isNullOrBlank() && uri.userInfo == null) { "Produktbilder benötigen HTTPS-Adressen." }
        }
        if (coverImage.isNotBlank()) {
            val uri = java.net.URI(coverImage)
            require(uri.scheme.equals("https", true) && !uri.host.isNullOrBlank() && uri.userInfo == null) { "Titelbild benötigt eine HTTPS-Adresse." }
        }
        require(name.trim().isNotEmpty() && name.length <= 200 && description.length <= 10000) { "Name oder Beschreibung ungültig." }
        val expected = originals[id] ?: error("Bitte Katalog erneut laden.")
        val originalsOptions = (expected["variants"] as? List<*>)?.filterIsInstance<Map<*, *>>().orEmpty()
        val originalIds = originalsOptions.map { it["id"] as? String ?: "" }
        require(options.size in originalsOptions.size..200 && originalIds.distinct().size == originalIds.size &&
            originalIds.none(String::isBlank) && options.map { it.id }.toSet().size == options.size &&
            originalIds.all { id -> options.any { it.id == id } } &&
            options.none { it.id.isBlank() }) { "Varianten sind nicht eindeutig. Bitte neu laden." }
        val updatedOptions = options.map { option ->
            val original = originalsOptions.singleOrNull { it["id"] == option.id }
            if (original == null) require(option.id.matches(Regex("variant-[a-f0-9-]{36}"))) { "Neue Varianten-ID ungültig." }
            require(option.color.length <= 100 && option.size.isNotBlank() && option.size.length <= 100 &&
                option.sku.isNotBlank() && option.sku.length <= 200 && option.images.size <= 8) { "Variantenangaben ungültig." }
            option.images.forEach {
                val uri = java.net.URI(it)
                require(uri.scheme.equals("https", true) && !uri.host.isNullOrBlank() && uri.userInfo == null) { "Bilder benötigen gültige HTTPS-Adressen." }
            }
            (original?.entries?.associate { it.key.toString() to it.value }.orEmpty()).toMutableMap().apply {
                if (original == null) {
                    put("id", option.id); put("title", "${option.color.trim()} / ${option.size.trim()}")
                    put("price", 0.0); put("currency", expected["currency"] as? String ?: "EUR")
                    put("availableForSale", false)
                }
                put("color", option.color.trim()); put("size", option.size.trim()); put("sku", option.sku.trim())
                put("imageURLs", option.images)
            }
        }
        require(options.map { it.color.trim().lowercase(java.util.Locale.ROOT) to it.size.trim().lowercase(java.util.Locale.ROOT) }.distinct().size == options.size) {
            "Farbe und Größe dürfen nicht doppelt vorkommen."
        }
        require(options.map { it.sku.trim().lowercase(java.util.Locale.ROOT) }.distinct().size == options.size) { "SKUs müssen innerhalb des Pieces eindeutig sein." }
        val reference = db.collection("merchandise").document(id)
        require(categoryId.isBlank() || (categoryId.length <= 200 && '/' !in categoryId)) { "Kategorie ungültig." }
        db.runTransaction { transaction ->
            check(auth.currentUser?.uid == uid) { "Konto hat sich geändert." }
            val current = transaction.get(reference)
            check(current.exists() && current.data == expected) { "Das Piece wurde inzwischen geändert. Bitte neu laden." }
            if (categoryId.isNotBlank()) {
                val category = transaction.get(db.collection("merchCategories").document(categoryId))
                check(category.exists()) { "Kategorie wurde entfernt. Bitte neu laden." }
                check(expected["isVisibleInApp"] != true || category.getBoolean("isVisibleInApp") != false) {
                    "Sichtbare Pieces benötigen eine sichtbare Kategorie."
                }
            }
            transaction.update(reference, mapOf("name" to name.trim(), "description" to description.trim(),
                "categoryId" to categoryId,
                "imageURLs" to productImages, "imageUrls" to productImages,
                "customImageOverride" to coverImage.trim(),
                "variants" to updatedOptions,
                "updatedAt" to FieldValue.serverTimestamp()))
            if (sizeGuide != null) transaction.update(reference, "sizeGuide", mapOf(
                "unit" to sizeGuide.unit, "sizes" to sizeGuide.sizes,
                "rows" to sizeGuide.rows.map { mapOf("label" to it.label, "values" to it.values) },
                "note" to sizeGuide.note, "verifiedOn" to sizeGuide.verifiedOn))
        }.await()
        check(auth.currentUser?.uid == uid) { "Konto hat sich geändert." }
    }
}
