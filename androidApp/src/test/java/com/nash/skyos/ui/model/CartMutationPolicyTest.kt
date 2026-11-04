package com.nash.skyos.ui.model

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class CartMutationPolicyTest {
    @Test fun normalSelectionCanBeEdited() {
        assertTrue(CartMutationPolicy.canEdit(false, false, false, false, false))
    }

    @Test fun everyUnfinishedCheckoutOrRestoreBlocksEdits() {
        for (blockedIndex in 0..4) {
            val flags = List(5) { it == blockedIndex }
            assertFalse(CartMutationPolicy.canEdit(flags[0], flags[1], flags[2], flags[3], flags[4]))
        }
        assertFalse(CartMutationPolicy.canEdit(true, true, true, true, true))
    }

    @Test fun quantityChangesStayInsideTheSameBoundsAsIos() {
        assertEquals(1, CartMutationPolicy.nextQuantity(1, -1))
        assertEquals(10, CartMutationPolicy.nextQuantity(10, 1))
        assertEquals(4, CartMutationPolicy.nextQuantity(3, 1))
        assertEquals(2, CartMutationPolicy.nextQuantity(3, -1))
    }

    @Test fun extremeDeltaAndInvalidPriorQuantityCannotOverflow() {
        assertEquals(10, CartMutationPolicy.nextQuantity(10, Int.MAX_VALUE))
        assertEquals(1, CartMutationPolicy.nextQuantity(1, Int.MIN_VALUE))
        assertEquals(9, CartMutationPolicy.nextQuantity(Int.MAX_VALUE, -1))
        assertEquals(2, CartMutationPolicy.nextQuantity(Int.MIN_VALUE, 1))
    }
}
