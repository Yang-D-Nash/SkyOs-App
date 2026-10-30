package com.nash.skyos.data

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertThrows
import org.junit.Test

class ServerAiStreamAccumulatorTest {
    @Test fun accumulatesAndRequiresMatchingFinalText() {
        val stream = ServerAiStreamAccumulator()
        assertEquals("Hello ", stream.append("Hello "))
        assertEquals("Hello world", stream.append("world"))
        assertThrows(IllegalArgumentException::class.java) { stream.finish("Different") }
        assertFalse(stream.completed)
        assertEquals("Hello world", stream.finish(" Hello world "))
        assertThrows(IllegalArgumentException::class.java) { stream.append("late") }
        assertThrows(IllegalArgumentException::class.java) { stream.finish("Hello world") }
    }
    @Test fun rejectsOversizedDeltaAndAllowsFinalOnlyResponse() {
        val stream = ServerAiStreamAccumulator()
        assertThrows(IllegalArgumentException::class.java) { stream.append("😀".repeat(32_001)) }
        assertEquals("", stream.text)
        assertEquals("Complete response", stream.finish("Complete response"))
    }
}
