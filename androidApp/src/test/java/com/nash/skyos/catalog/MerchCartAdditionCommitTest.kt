package com.nash.skyos.catalog

import com.nash.skyos.model.catalog.MerchCartAdditionCommit
import com.nash.skyos.model.catalog.MerchCartBlocker
import com.nash.skyos.model.catalog.MerchCartSelectionFailure
import com.skydown.shared.model.CartItem
import com.skydown.shared.model.MerchandiseItem
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class MerchCartAdditionCommitTest {
    private val item = MerchandiseItem(id = "piece", name = "Test", price = 40.0,
        description = "", imageUrls = emptyList(), available = true)
    private val previous = listOf(CartItem(item, "M", "Black", 1))
    private val next = listOf(previous.single().copy(quantity = 2))

    @Test fun successfulSavePrecedesVisibleSuccess() {
        val events = mutableListOf<String>()
        var cart = previous
        MerchCartAdditionCommit.commit(next, { true }, { events += "persist" }, {
            assertEquals(listOf("persist"), events)
            cart = it
            events += "publish"
        })
        assertEquals(listOf("persist", "publish"), events)
        assertEquals(2, cart.single().quantity)
    }

    @Test fun failedSavePreservesVisibleCartAndNeverAcknowledgesSuccess() {
        var cart = previous
        val result = runCatching { MerchCartAdditionCommit.commit(next, { true },
            { throw IllegalStateException("simulated write failure") }, { cart = it }) }
        assertEquals(MerchCartBlocker.STORAGE, (result.exceptionOrNull() as MerchCartSelectionFailure).blocker)
        assertEquals(previous, cart)
        assertEquals(1, cart.single().quantity)
    }

    @Test fun invalidInitialSessionDoesNotWriteOrPublish() {
        var touched = false
        val result = runCatching { MerchCartAdditionCommit.commit(next, { false }, { touched = true }, { touched = true }) }
        assertEquals(MerchCartBlocker.STATE_CHANGED, (result.exceptionOrNull() as MerchCartSelectionFailure).blocker)
        assertTrue(!touched)
    }

    @Test fun lostSessionAfterSaveCannotPublishAnOldAccountSuccess() {
        var current = true
        var cart = previous
        val result = runCatching { MerchCartAdditionCommit.commit(next, { current }, { current = false }, { cart = it }) }
        assertEquals(MerchCartBlocker.STATE_CHANGED, (result.exceptionOrNull() as MerchCartSelectionFailure).blocker)
        assertEquals(previous, cart)
    }

    @Test fun returningToSameAccountStillRejectsTheOldGeneration() {
        var generation = 1
        val originalGeneration = generation
        var cart = previous
        val result = runCatching { MerchCartAdditionCommit.commit(next,
            { generation == originalGeneration }, { generation = 3 }, { cart = it }) }
        assertEquals(MerchCartBlocker.STATE_CHANGED, (result.exceptionOrNull() as MerchCartSelectionFailure).blocker)
        assertEquals(previous, cart)
    }
}
