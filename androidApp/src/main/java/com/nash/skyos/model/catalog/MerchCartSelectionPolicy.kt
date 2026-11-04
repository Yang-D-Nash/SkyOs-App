package com.nash.skyos.model.catalog

import com.skydown.shared.model.CartItem
import com.skydown.shared.model.MerchandiseItem
import com.skydown.shared.usecase.CartUseCase
import com.skydown.shared.usecase.MerchandiseVariantResolver

data class MerchCartAccess(val isStoreOpen: Boolean, val isLoggedIn: Boolean)

enum class MerchCartBlocker {
    LOGIN_OR_CLOSED, PRODUCT_UNAVAILABLE, VARIANT_UNAVAILABLE, QUANTITY_LIMIT, CAPACITY_LIMIT, STORAGE, STATE_CHANGED, PRICE_CHANGED,
}

class MerchCartSelectionFailure(val blocker: MerchCartBlocker) : IllegalStateException(blocker.name)

/** Local cart eligibility, not payment authority. Preview uses the resolver separately. */
object MerchCartSelectionPolicy {
    fun addSelection(
        currentItems: List<CartItem>,
        item: MerchandiseItem,
        size: String,
        color: String?,
        quantity: Int,
        access: MerchCartAccess,
    ): Result<List<CartItem>> = runCatching {
        if (!access.isStoreOpen || !access.isLoggedIn) {
            throw MerchCartSelectionFailure(MerchCartBlocker.LOGIN_OR_CLOSED)
        }
        if (!item.available || !item.availableForSale || item.isArchived) {
            throw MerchCartSelectionFailure(MerchCartBlocker.PRODUCT_UNAVAILABLE)
        }
        if (quantity !in 1..10) throw MerchCartSelectionFailure(MerchCartBlocker.QUANTITY_LIMIT)
        val variant = if (item.variants.isEmpty()) null else {
            MerchandiseVariantResolver.resolveVariant(item, size, color).getOrThrow().also {
                if (!it.availableForSale) {
                    throw MerchCartSelectionFailure(MerchCartBlocker.VARIANT_UNAVAILABLE)
                }
            }
        }
        val price = variant?.price ?: item.price
        val currency = (variant?.currency ?: item.currency).trim().uppercase(java.util.Locale.ROOT)
        if (size.isBlank() || !price.isFinite() || price <= 0 || !(price * quantity).isFinite() ||
            currency != item.currency.trim().uppercase(java.util.Locale.ROOT)) {
            throw MerchCartSelectionFailure(MerchCartBlocker.PRODUCT_UNAVAILABLE)
        }
        val existing = currentItems.firstOrNull {
            it.item.id == item.id && it.catalogVariantId == variant?.id && it.size.trim().equals(size.trim(), true) &&
                it.color?.trim()?.takeIf(String::isNotEmpty).equals(color?.trim()?.takeIf(String::isNotEmpty), true)
        }
        if (existing != null && ((existing.unitPrice ?: existing.item.price) != price ||
                existing.item.currency.trim().uppercase(java.util.Locale.ROOT) != currency)) {
            throw MerchCartSelectionFailure(MerchCartBlocker.PRICE_CHANGED)
        }
        if (existing != null) {
            if (existing.quantity !in 1..10 || existing.quantity > 10 - quantity) {
                throw MerchCartSelectionFailure(MerchCartBlocker.QUANTITY_LIMIT)
            }
            if (!(price * (existing.quantity + quantity)).isFinite()) {
                throw MerchCartSelectionFailure(MerchCartBlocker.PRODUCT_UNAVAILABLE)
            }
        }
        val updated = CartUseCase.addItem(
            currentItems = currentItems, item = item, size = size, color = color, quantity = quantity,
            shopifyVariantId = variant?.shopifyVariantId, catalogVariantId = variant?.id,
            sku = variant?.sku, unitPrice = variant?.price,
        )
        if (updated.size > 100) throw MerchCartSelectionFailure(MerchCartBlocker.CAPACITY_LIMIT)
        if (updated.any { it.quantity !in 1..10 }) throw MerchCartSelectionFailure(MerchCartBlocker.QUANTITY_LIMIT)
        updated
    }
}
