package com.nash.skyos.catalog

import com.nash.skyos.model.catalog.CheckoutReturnLink
import com.nash.skyos.model.catalog.CheckoutRedirectStatus
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class CheckoutReturnLinkTest {
    @Test fun parsesSuccessAndCancelWithoutClaimingPayment() {
        val success = requireNotNull(CheckoutReturnLink.parse("com.nash.skyos://checkout-success?orderId=a&sessionId=s"))
        assertEquals(CheckoutRedirectStatus.Success, success.status)
        assertEquals("a", success.orderId)
        assertEquals("s", success.sessionId)
        assertEquals(CheckoutRedirectStatus.Cancel, CheckoutReturnLink.parse("com.nash.skyos://checkout-cancel")?.status)
    }
    @Test fun rejectsAmbiguousAndForeignReturns() {
        listOf("https://checkout-success?orderId=a", "com.nash.skyos://checkout-success/other",
            "com.nash.skyos://user@checkout-success", "com.nash.skyos://checkout-success:443",
            "com.nash.skyos://checkout-success?orderId=a&orderId=b",
            "com.nash.skyos://checkout-cancel?sessionId=a&sessionId=b",
            "com.nash.skyos://checkout-success?orderId=a&order%49d=b",
            "com.nash.skyos://checkout-success?sessionId=${"a".repeat(257)}",
            "com.nash.skyos://checkout-success?orderId=%QQ").forEach { assertNull(it, CheckoutReturnLink.parse(it)) }
    }
    @Test fun trimsAndDecodesOnlyExplicitReferences() {
        val event = requireNotNull(CheckoutReturnLink.parse("com.nash.skyos://checkout-success/?orderId=%20a%20&sessionId="))
        assertEquals("a", event.orderId)
        assertNull(event.sessionId)
    }
}
