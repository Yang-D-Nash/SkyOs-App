package com.nash.skyos.model.catalog

import com.skydown.shared.model.CartItem
import com.skydown.shared.model.MerchandiseItem
import com.skydown.shared.usecase.CartUseCase
import com.skydown.shared.usecase.MerchandiseVariantResolver

data class MerchCartAccess(val isStoreOpen: Boolean, val isLoggedIn: Boolean)

enum class MerchCartBlocker {
    LOGIN_OR_CLOSED, PRODUCT_UNAVAILABLE, VARIANT_UNAVAILABLE, QUANTITY_LIMIT, CAPACITY_LIMIT, STORAGE, STATE_CHANGED,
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
        if (size.isBlank() || !price.isFinite() || price <= 0 || currency != item.currency.trim().uppercase(java.util.Locale.ROOT)) {
            throw MerchCartSelectionFailure(MerchCartBlocker.PRODUCT_UNAVAILABLE)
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
