package com.nash.skyos.data

import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class AiTextDeliveryTest {
    @Test fun completeAndEmptyUpdatesAreNotStreaming() {
        assertFalse(AiTextDelivery.CompleteResponse.isStreamingUpdate("Final answer"))
        assertFalse(AiTextDelivery.Streaming.isStreamingUpdate("  \n"))
        assertTrue(AiTextDelivery.Streaming.isStreamingUpdate("First content"))
    }
}
