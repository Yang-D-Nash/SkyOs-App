package com.nash.skyos.ui.model

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class MerchCartAddStateTest {
    @Test fun successRequiresAnAcceptedResultAndFailureRetainsItsVisibleReason() {
        assertEquals(MerchCartAddState.Added, MerchCartAddState.completed(Result.success(Unit)))
        val failed = MerchCartAddState.completed(Result.failure(IllegalStateException("storage rejected")))
        assertTrue(failed is MerchCartAddState.Failed)
        assertEquals("storage rejected", (failed as MerchCartAddState.Failed).message)
    }
}
