package com.nash.skyos.catalog

import com.nash.skyos.model.catalog.CheckoutReturnLink
import com.nash.skyos.model.catalog.CheckoutReturnContext
import com.nash.skyos.model.catalog.CheckoutRedirectEvent
import com.nash.skyos.model.catalog.CheckoutRedirectStatus
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class CheckoutReturnLinkTest {
    @Test fun correlatesOnlyExplicitMatchingReferencesForEitherReturnStatus() {
        // Paired with the vectors in scripts/tests/checkout-return-context.swift.
        data class Vector(val id: String, val order: String, val session: String?,
            val returnedOrder: String?, val returnedSession: String?, val expected: Boolean)
        val vectors = listOf(
            Vector("exact", "order-a", "session-a", "order-a", "session-a", true),
            Vector("order-only", "order-a", "session-a", "order-a", null, true),
            Vector("session-only", "order-a", "session-a", null, "session-a", true),
            Vector("no-ids", "order-a", "session-a", null, null, false),
            Vector("wrong-order-matching-session", "order-a", "session-a", "order-b", "session-a", false),
            Vector("matching-order-wrong-session", "order-a", "session-a", "order-a", "session-b", false),
            Vector("both-wrong", "order-a", "session-a", "order-b", "session-b", false),
            Vector("reused-old-event-new-context", "order-b", "session-b", "order-a", "session-a", false),
            Vector("unknown-stored-session-both-ids", "order-a", null, "order-a", "session-a", false),
            Vector("unknown-stored-session-session-only", "order-a", null, null, "session-a", false),
            Vector("unknown-stored-session-order-only", "order-a", null, "order-a", null, true),
            Vector("unknown-stored-session-no-ids", "order-a", null, null, null, false),
            Vector("missing-stored-order", "", "session-a", null, "session-a", false),
            Vector("empty-returned-order", "order-a", "session-a", "", "session-a", false),
            Vector("reused-old-session-same-order", "order-a", "session-new", "order-a", "session-a", false),
            Vector("foreign-order-only", "order-a", "session-a", "order-b", null, false),
            Vector("foreign-session-only", "order-a", "session-a", null, "session-b", false),
        )
        for (status in CheckoutRedirectStatus.entries) for (vector in vectors) {
            val context = CheckoutReturnContext(vector.order, vector.session)
            val event = CheckoutRedirectEvent(status, vector.returnedOrder, vector.returnedSession)
            assertEquals("${vector.id}/$status", vector.expected, context.accepts(event))
        }
    }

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
