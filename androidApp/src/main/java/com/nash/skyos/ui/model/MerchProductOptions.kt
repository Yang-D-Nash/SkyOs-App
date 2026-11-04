package com.nash.skyos.ui.model

import com.skydown.shared.model.MerchandiseItem
import com.skydown.shared.model.MerchandiseVariant
import com.skydown.shared.usecase.MerchandiseVariantResolver
import java.net.URI
import java.util.Locale

/** Buyer presentation only. A preview, known price or image never authorizes a purchase. */
object MerchProductOptions {
    fun colors(item: MerchandiseItem): List<String> = item.variants
        .filter { it.id.isNotBlank() }.mapNotNull { it.color?.trim()?.takeIf(String::isNotEmpty) }
        .distinctBy { normalized(it) }

    fun sizes(item: MerchandiseItem, color: String): List<String> = item.variants
        .filter { it.id.isNotBlank() && (normalized(color) == null || normalized(it.color) == normalized(color)) }
        .mapNotNull { it.size?.trim()?.takeIf(String::isNotEmpty) }.distinctBy { normalized(it) }

    /** Preserve the actual choice through label casing changes, never substitute another option. */
    fun retained(value: String, options: List<String>): String = normalized(value)?.let { key ->
        options.firstOrNull { normalized(it) == key }
    }.orEmpty()

    fun preview(item: MerchandiseItem, size: String, color: String): MerchandiseVariant? =
        MerchandiseVariantResolver.resolveVariant(item, size, normalized(color)).getOrNull()

    fun colorImages(item: MerchandiseItem, size: String, color: String): List<String> {
        val matching = item.variants.filter { it.id.isNotBlank() && normalized(it.color) == normalized(color) }
        val candidates = matching.filter { normalized(it.size) == normalized(size) } + matching
        return candidates.asSequence().map { validatedImages(it.imageURLs) }.firstOrNull { it.isNotEmpty() }.orEmpty()
    }

    fun genericImages(item: MerchandiseItem): List<String> = validatedImages(listOf(item.customImageOverride) + item.imageUrls)

    /** Recheck the displayed purchase source against existing loaded data, not a new server read. */
    fun samePurchaseSource(shown: MerchandiseItem, current: MerchandiseItem): Boolean =
        !shown.id.isNullOrBlank() && shown.id == current.id && shown.price == current.price &&
            normalized(shown.currency) == normalized(current.currency) && shown.available == current.available &&
            shown.availableForSale == current.availableForSale && shown.isArchived == current.isArchived &&
            shown.isVisibleInApp == current.isVisibleInApp && shown.variants == current.variants

    private fun normalized(value: String?): String? = value?.trim()?.takeIf(String::isNotEmpty)?.lowercase(Locale.ROOT)

    private fun validatedImages(values: List<String>): List<String> = values.map(String::trim).filter { value ->
        runCatching { URI(value) }.getOrNull()?.let { uri ->
            uri.scheme.equals("https", true) && !uri.host.isNullOrBlank() && uri.userInfo == null
        } == true
    }.distinct().take(8)
}
