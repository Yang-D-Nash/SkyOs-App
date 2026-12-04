package com.nash.skyos.data.repository

import com.google.firebase.firestore.FirebaseFirestore
import com.google.firebase.firestore.FirebaseFirestoreException
import com.nash.skyos.R
import com.nash.skyos.data.AppTextResolver
import com.skydown.shared.model.MerchandiseItem
import com.skydown.shared.model.MerchandiseVariant
import com.skydown.shared.model.MerchSizeGuide
import com.skydown.shared.model.MerchSizeGuideRow
import com.skydown.shared.repository.MerchandiseRepository
import kotlinx.coroutines.tasks.await

class AndroidMerchandiseRepository(
    private val firestore: FirebaseFirestore = FirebaseFirestore.getInstance(),
) : MerchandiseRepository {
    override suspend fun loadItems(): Result<List<MerchandiseItem>> {
        return runCatching {
            // The shop drops archived pieces for every role; every catalog writer sets `isArchived`, so the
            // server filter returns the same items without reading the archived legacy imports.
            firestore.collection("merchandise").whereEqualTo("isArchived", false)
                .get().await().documents.mapNotNull { document ->
                document.toSharedMerchandiseItem()
            }.sortedWith(
                compareBy<MerchandiseItem> { !it.featured }
                    .thenBy { it.sortOrder }
                    .thenBy { it.name.lowercase() },
            )
        }.recoverCatching { error ->
            if (error is FirebaseFirestoreException && error.code == FirebaseFirestoreException.Code.PERMISSION_DENIED) {
                throw IllegalStateException(AppTextResolver.string(R.string.merch_error_load_failed_permissions))
            }
            throw error
        }
    }

}

internal fun com.google.firebase.firestore.DocumentSnapshot.toSharedMerchandiseItem(): MerchandiseItem? {
    val data = data ?: return null
    return MerchandiseItem(
        id = id,
        name = data["name"] as? String ?: return null,
        price = (data["price"] as? Number)?.toDouble() ?: return null,
        description = data["description"] as? String ?: "",
        imageUrls = (data["imageURLs"] as? List<*>)?.mapNotNull { it as? String }
            ?: (data["imageUrls"] as? List<*>)?.mapNotNull { it as? String }
            ?: emptyList(),
        available = data["available"] as? Boolean ?: true,
        currency = data["currency"] as? String ?: "EUR",
        sku = data["sku"] as? String,
        shopifyProductId = data["shopifyProductId"] as? String,
        shopifyHandle = data["shopifyHandle"] as? String,
        availableForSale = data["availableForSale"] as? Boolean ?: (data["available"] as? Boolean ?: true),
        shopifySyncActive = data["shopifySyncActive"] as? Boolean ?: false,
        variants = (data["variants"] as? List<*>)?.mapNotNull { rawVariant ->
            val variant = rawVariant as? Map<*, *> ?: return@mapNotNull null
            MerchandiseVariant(
                id = variant["id"] as? String ?: "",
                title = variant["title"] as? String ?: "",
                size = variant["size"] as? String,
                color = variant["color"] as? String,
                shopifyVariantId = variant["shopifyVariantId"] as? String,
                sku = variant["sku"] as? String,
                price = (variant["price"] as? Number)?.toDouble() ?: 0.0,
                currency = variant["currency"] as? String ?: "EUR",
                availableForSale = variant["availableForSale"] as? Boolean ?: true,
                unitCost = (variant["unitCost"] as? Number)?.toDouble(),
                stockQuantity = (variant["stockQuantity"] as? Number)?.toInt(),
                imageURLs = (variant["imageURLs"] as? List<*>)?.filterIsInstance<String>().orEmpty(),
            )
        } ?: emptyList(),
        source = data["source"] as? String ?: "manual",
        isVisibleInApp = data["isVisibleInApp"] as? Boolean ?: true,
        isArchived = data["isArchived"] as? Boolean ?: false,
        featured = data["featured"] as? Boolean ?: false,
        sortOrder = (data["sortOrder"] as? Number)?.toInt() ?: 0,
        customBadge = data["customBadge"] as? String ?: "",
        customImageOverride = data["customImageOverride"] as? String ?: "",
        categoryId = data["categoryId"] as? String ?: "",
        category = data["category"] as? String
            ?: data["collabCategory"] as? String
            ?: data["collection"] as? String
            ?: "",
        collabPartner = data["collabPartner"] as? String
            ?: data["collab"] as? String
            ?: "",
        shopifyCollectionHandles = (data["shopifyCollectionHandles"] as? List<*>)?.mapNotNull { it as? String } ?: emptyList(),
        fulfillmentProvider = data["fulfillmentProvider"] as? String
            ?: if ((data["shopifyProductId"] as? String).isNullOrBlank()) "manual" else "podpartner",
        unitCost = (data["unitCost"] as? Number)?.toDouble(),
        costCurrency = data["costCurrency"] as? String ?: (data["currency"] as? String ?: "EUR"),
        minimumProfitAmount = (data["minimumProfitAmount"] as? Number)?.toDouble(),
        trackInventory = data["trackInventory"] as? Boolean ?: false,
        stockQuantity = (data["stockQuantity"] as? Number)?.toInt(),
        sizeGuide = data["sizeGuide"].toSizeGuide(),
    )
}

private fun Any?.toSizeGuide(): MerchSizeGuide? {
    val raw = this as? Map<*, *> ?: return null
    val sizes = (raw["sizes"] as? List<*>)?.map { it as? String ?: return null } ?: return null
    val rows = (raw["rows"] as? List<*>)?.map { item ->
        val row = item as? Map<*, *> ?: return null
        val label = row["label"] as? String ?: return null
        val values = (row["values"] as? List<*>)?.map { it as? String ?: return null } ?: return null
        MerchSizeGuideRow(label, values)
    } ?: return null
    return MerchSizeGuide(
        unit = raw["unit"] as? String ?: return null,
        sizes = sizes,
        rows = rows,
        note = raw["note"] as? String ?: return null,
        verifiedOn = raw["verifiedOn"] as? String ?: return null,
    ).takeIf { it.isValid }
}
