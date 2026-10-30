package com.nash.skyos.data

import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.async
import kotlinx.coroutines.currentCoroutineContext
import kotlinx.coroutines.cancel
import kotlinx.coroutines.flow.flow
import kotlinx.coroutines.runBlocking
import kotlin.coroutines.coroutineContext
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.fail
import org.junit.Test

class ServerStreamingAiTextClientTest {
    @Test fun stopAfterFirstChunkRejectsFurtherUpdatesAndCompletion() = runBlocking {
        var calls = 0
        val partials = mutableListOf<String>()
        val client = ServerStreamingAiTextClient {
            calls++
            flow {
                emit(ServerStreamingAiTextClient.Event.Delta("Hello "))
                emit(ServerStreamingAiTextClient.Event.Delta("world"))
                emit(ServerStreamingAiTextClient.Event.Result(valid()))
            }
        }
        val task = async {
            val requestContext = coroutineContext
            client.generateText("Question", "general", "standard") {
                partials.add(it)
                requestContext.cancel()
            }
        }
        try { task.await(); fail("Stopped request returned completion") }
        catch (_: CancellationException) { }
        assertEquals(listOf("Hello "), partials)
        assertEquals(1, calls)
    }

    private fun valid() = mapOf("reply" to "Hello world", "historyRetentionDays" to 30,
        "usage" to mapOf("remainingForKind" to 4, "limitForKind" to 5))

    @Test fun publishesAccumulatedTextAndValidatesFinalResponse() = runBlocking {
        var calls = 0
        val client = ServerStreamingAiTextClient {
            calls++
            flow {
                emit(ServerStreamingAiTextClient.Event.Delta("Hello "))
                emit(ServerStreamingAiTextClient.Event.Delta("world"))
                emit(ServerStreamingAiTextClient.Event.Result(valid()))
            }
        }
        val partials = mutableListOf<String>()
        val result = client.generateText("Question", "general", "standard", partials::add)
        assertEquals(listOf("Hello ", "Hello world"), partials)
        assertEquals("Hello world", result.text)
        assertEquals(4, result.usage?.remainingForKind)
        assertEquals(1, calls)
    }

    @Test fun rejectsMissingFinalInvalidQuotaMismatchAndLateEventsWithoutRetry() = runBlocking {
        for (scenario in 0..3) {
            var calls = 0
            val client = ServerStreamingAiTextClient {
                calls++
                flow {
                    emit(ServerStreamingAiTextClient.Event.Delta("Hello world"))
                    if (scenario != 0) {
                        val payload = when (scenario) {
                            1 -> valid() + ("usage" to mapOf("remainingForKind" to true, "limitForKind" to 5))
                            2 -> valid() + ("reply" to "Different")
                            else -> valid()
                        }
                        emit(ServerStreamingAiTextClient.Event.Result(payload))
                    }
                    if (scenario == 3) emit(ServerStreamingAiTextClient.Event.Delta("late"))
                }
            }
            try { client.generateText("Question", "general", "standard"); fail("Invalid stream accepted") }
            catch (_: IllegalStateException) { } catch (_: IllegalArgumentException) { }
            assertEquals(1, calls)
        }
    }

    @Test fun cancellationBeforeStartDoesNotReachTransport() = runBlocking {
        var calls = 0
        val client = ServerStreamingAiTextClient { calls++; flow { } }
        val task = async {
            currentCoroutineContext().cancel()
            client.generateText("Question", "general", "standard")
        }
        try { task.await(); fail("Cancellation ignored") } catch (_: CancellationException) { }
        assertEquals(0, calls)
    }

    @Test fun finalOnlyResponseDoesNotPretendToStream() = runBlocking {
        val client = ServerStreamingAiTextClient { flow { emit(ServerStreamingAiTextClient.Event.Result(valid())) } }
        var published = false
        assertEquals("Hello world", client.generateText("Question", "general", "standard") { published = true }.text)
        assertFalse(published)
    }
}
