package com.nash.skyos.catalog

import com.nash.skyos.model.catalog.MerchCartAccess
import com.nash.skyos.model.catalog.MerchCartBlocker
import com.nash.skyos.model.catalog.MerchCartSelectionFailure
import com.nash.skyos.model.catalog.MerchCartSelectionPolicy
import com.skydown.shared.model.MerchandiseItem
import com.skydown.shared.model.MerchandiseVariant
import com.skydown.shared.usecase.MerchandiseVariantResolver
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class MerchCartSelectionPolicyTest {
    private val access = MerchCartAccess(isStoreOpen = true, isLoggedIn = true)
    private val item = MerchandiseItem(id = "piece", name = "Test piece", price = 40.0,
        description = "", imageUrls = emptyList(), available = true, variants = listOf(
            MerchandiseVariant(id = "m-black", size = "M", color = "Black", price = 42.0, sku = "M-BLACK"),
            MerchandiseVariant(id = "m-blue", size = "M", color = "Blue", price = 43.0, availableForSale = false),
            MerchandiseVariant(id = "l-blue", size = "L", color = "Blue", price = 44.0),
        ))

    @Test fun exactPurchasableSelectionKeepsIdentityAndExistingPrice() {
        val result = MerchCartSelectionPolicy.addSelection(emptyList(), item, "M", " Black ", 2, access).getOrThrow()
        val line = result.single()
        assertEquals("m-black", line.catalogVariantId)
        assertEquals("M-BLACK", line.sku)
        assertEquals(42.0, requireNotNull(line.unitPrice), 0.0)
        assertEquals(2, line.quantity)
        assertEquals("Black", line.color)
    }

    @Test fun nonsaleVariantRemainsPreviewableButCannotBeAddedOrSubstituted() {
        assertEquals("m-blue", MerchandiseVariantResolver.resolveVariant(item, "M", "Blue").getOrThrow().id)
        val result = MerchCartSelectionPolicy.addSelection(emptyList(), item, "M", "Blue", 1, access)
        assertEquals(MerchCartBlocker.VARIANT_UNAVAILABLE,
            (result.exceptionOrNull() as MerchCartSelectionFailure).blocker)
    }

    @Test fun missingExactColorSizeDoesNotPickAnotherVariant() {
        val result = MerchCartSelectionPolicy.addSelection(emptyList(), item, "L", "Black", 1, access)
        assertTrue(result.isFailure)
    }

    @Test fun closedOrSignedOutCartAttemptFailsBeforeMutationAndKeepsExistingSelection() {
        val cart = MerchCartSelectionPolicy.addSelection(emptyList(), item, "M", "Black", 1, access).getOrThrow()
        for (blockedAccess in listOf(access.copy(isStoreOpen = false), access.copy(isLoggedIn = false))) {
            var retainedCart = cart
            val result = MerchCartSelectionPolicy.addSelection(retainedCart, item, "L", "Blue", 1, blockedAccess)
            result.onSuccess { retainedCart = it }
            assertEquals(MerchCartBlocker.LOGIN_OR_CLOSED,
                (result.exceptionOrNull() as MerchCartSelectionFailure).blocker)
            assertEquals(cart, retainedCart)
            assertEquals("m-black", retainedCart.single().catalogVariantId)
        }
    }

    @Test fun eachProductPublicationBlockerPreventsAdd() {
        for (blockedItem in listOf(item.copy(available = false), item.copy(availableForSale = false), item.copy(isArchived = true))) {
            val result = MerchCartSelectionPolicy.addSelection(emptyList(), blockedItem, "M", "Black", 1, access)
            assertEquals(MerchCartBlocker.PRODUCT_UNAVAILABLE,
                (result.exceptionOrNull() as MerchCartSelectionFailure).blocker)
        }
    }

    @Test fun invalidQuantityStillFailsAndUnvariantedItemsKeepExistingFallbackContract() {
        assertTrue(MerchCartSelectionPolicy.addSelection(emptyList(), item, "M", "Black", 0, access).isFailure)
        val line = MerchCartSelectionPolicy.addSelection(emptyList(), item.copy(variants = emptyList()),
            "One Size", null, 1, access).getOrThrow().single()
        assertEquals(null, line.catalogVariantId)
        assertEquals(null, line.unitPrice)
        assertEquals(40.0, line.item.price, 0.0)
    }

    @Test fun mergingCannotExceedTenAndANewVariantCannotExceedCapacity() {
        val fullLine = MerchCartSelectionPolicy.addSelection(emptyList(), item, "M", "Black", 10, access).getOrThrow()
        val quantityResult = MerchCartSelectionPolicy.addSelection(fullLine, item, "M", "Black", 1, access)
        assertEquals(MerchCartBlocker.QUANTITY_LIMIT,
            (quantityResult.exceptionOrNull() as MerchCartSelectionFailure).blocker)
        assertEquals(10, fullLine.single().quantity)
        val fullCart = List(100) { fullLine.single() }
        val capacityResult = MerchCartSelectionPolicy.addSelection(fullCart, item, "L", "Blue", 1, access)
        assertEquals(MerchCartBlocker.CAPACITY_LIMIT,
            (capacityResult.exceptionOrNull() as MerchCartSelectionFailure).blocker)
        assertEquals(100, fullCart.size)
    }

    @Test fun invalidExistingPriceOrCurrencyCannotBecomeAnAddedSelection() {
        for (variant in listOf(item.variants.first().copy(price = 0.0),
            item.variants.first().copy(price = Double.NaN), item.variants.first().copy(currency = "USD"))) {
            val invalidItem = item.copy(variants = listOf(variant))
            val result = MerchCartSelectionPolicy.addSelection(emptyList(), invalidItem, "M", "Black", 1, access)
            assertEquals(MerchCartBlocker.PRODUCT_UNAVAILABLE,
                (result.exceptionOrNull() as MerchCartSelectionFailure).blocker)
        }
    }
}
