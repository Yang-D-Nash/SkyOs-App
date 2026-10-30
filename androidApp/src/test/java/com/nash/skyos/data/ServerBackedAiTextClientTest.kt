package com.nash.skyos.data

import java.util.UUID
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.currentCoroutineContext
import kotlinx.coroutines.cancel
import kotlinx.coroutines.async
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.fail
import org.junit.Test

class ServerBackedAiTextClientTest {
    @Test fun acceptsOwnerQuotaAndExhaustedValidResponse() = runBlocking {
        for ((remaining, limit) in listOf(999_999 to 1_000_000, 0 to 5)) {
            val client = ServerBackedAiTextClient {
                valid() + ("usage" to mapOf("remainingForKind" to remaining, "limitForKind" to limit))
            }
            val response = client.generateText("Question", "general", "standard")
            assertEquals(remaining, response.usage?.remainingForKind)
            assertEquals(limit, response.usage?.limitForKind)
        }
    }
    @Test fun invalidInputNeverReachesTransport() = runBlocking {
        var calls = 0
        val client = ServerBackedAiTextClient { calls++; valid() }
        val invalid = listOf(Triple(" ", "general", "standard"), Triple("Hi", "unsupported", "standard"),
            Triple("Hi", "general", "unsupported"), Triple("😀".repeat(6001), "general", "standard"))
        for ((prompt, mode, level) in invalid) {
            try { client.generateText(prompt, mode, level); fail("Invalid request accepted") }
            catch (_: IllegalArgumentException) { }
        }
        assertEquals(0, calls)
    }
    private fun valid(): Map<String, Any> = mapOf("reply" to "  Answer  ",
        "historyRetentionDays" to 7, "usage" to mapOf("remainingForKind" to 4, "limitForKind" to 5))

    @Test fun completeResponsePreservesQuotaAndPublishesOnce() = runBlocking {
        val requests = mutableListOf<Map<String, Any>>()
        val outputs = mutableListOf<String>()
        val client: AiTextService = ServerBackedAiTextClient { request -> requests.add(request); valid() }
        assertEquals(AiTextDelivery.CompleteResponse, client.delivery)
        val reply = client.generateText("Question", "general", "standard", outputs::add)
        assertEquals("Answer", reply.text)
        assertEquals(7, reply.historyRetentionDays)
        assertEquals(4, reply.usage?.remainingForKind)
        assertEquals(listOf("Answer"), outputs)
        assertEquals(1, requests.size)
        assertNotNull(UUID.fromString(requests.single()["requestId"] as String))
    }

    @Test fun rejectsMissingOrInvalidMetadata() = runBlocking {
        val invalid = listOf(valid() - "usage", valid() + ("historyRetentionDays" to -1),
            valid() + ("historyRetentionDays" to 1.5),
            valid() + ("usage" to mapOf("remainingForKind" to 6, "limitForKind" to 5))) +
            listOf(true, -1, 1.5, Double.POSITIVE_INFINITY, Double.NaN, Int.MAX_VALUE.toLong() + 1).map { quota ->
                valid() + ("usage" to mapOf("remainingForKind" to 0, "limitForKind" to quota))
            }
        for (payload in invalid) {
            try {
                ServerBackedAiTextClient { payload }.generateText("Question", "general", "standard")
                fail("Malformed response must be rejected")
            } catch (_: IllegalStateException) { } catch (_: IllegalArgumentException) { }
        }
    }

    @Test fun propagatesCancellationWithoutRetryOrFinalCallback() = runBlocking {
        var calls = 0
        var published = false
        val client = ServerBackedAiTextClient { calls++; throw CancellationException("stopped") }
        try {
            client.generateText("Question", "general", "standard") { published = true }
            fail("Cancellation must propagate")
        } catch (_: CancellationException) { }
        assertEquals(1, calls)
        assertFalse(published)
    }

    @Test fun cancellationAfterTransportPreventsPublication() = runBlocking {
        var calls = 0
        var published = false
        val client = ServerBackedAiTextClient {
            calls++
            currentCoroutineContext().cancel()
            valid()
        }
        val task = async {
            client.generateText("Question", "general", "standard") { published = true }
        }
        try { task.await(); fail("Cancelled answer must not be returned") }
        catch (_: CancellationException) { }
        assertEquals(1, calls)
        assertFalse(published)
    }
}
