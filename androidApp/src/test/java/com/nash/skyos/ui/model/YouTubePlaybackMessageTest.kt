package com.nash.skyos.ui.model

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class YouTubePlaybackMessageTest {
    private val packet = """{"version":1,"videoID":"AAAAAAAAAAA","token":"load-token","sequence":1,"state":"playing","seconds":7.25,"duration":120,"requestID":null}"""
    @Test fun decodesOnlyExactBoundedEnvelopeAndSeparatelyMatchesCurrentLease() {
        val decoded = checkNotNull(YouTubePlaybackMessage.decode(packet))
        val checkpoint = YouTubePlaybackCheckpoint()
        val current = checkNotNull(checkpoint.begin("AAAAAAAAAAA", "load-token"))
        assertTrue(decoded.matches(current))
        assertFalse(decoded.matches(current.copy(token = "other")))
        assertFalse(decoded.matches(current.copy(videoID = "BBBBBBBBBBB")))
        assertEquals(7.25, checkNotNull(decoded.sample.seconds), 0.0)
        assertNotNull(YouTubePlaybackMessage.decode(packet.replace("\"version\":1", "\"version\":1.0")
            .replace("\"sequence\":1", "\"sequence\":1e0")))
    }
    @Test fun rejectsWrongTypesNonfiniteOutOfRangeAndOversizeData() {
        listOf(packet.replace("\"version\":1", "\"version\":true"),
            packet.replace("\"sequence\":1", "\"sequence\":0"),
            packet.replace("\"sequence\":1", "\"sequence\":2147483648"),
            packet.replace("\"sequence\":1", "\"sequence\":1.5"),
            packet.replace("\"seconds\":7.25", "\"seconds\":\"7.25\""),
            packet.replace("\"seconds\":7.25", "\"seconds\":-1"),
            packet.replace("\"seconds\":7.25", "\"seconds\":1e999"),
            packet.replace("\"duration\":120", "\"duration\":86401"),
            packet.replace("\"state\":\"playing\"", "\"state\":\"buffering\""),
            packet.replace("AAAAAAAAAAA", "AAAAAAAAAAÄ"), " ".repeat(2049), "[]").forEach { assertNull(it, YouTubePlaybackMessage.decode(it)) }
    }
    @Test fun nullableSamplesAndCorrelatedCaptureIDRemainDistinctFromProgress() {
        val paused = packet.replace("\"state\":\"playing\"", "\"state\":\"paused\"")
            .replace("\"seconds\":7.25", "\"seconds\":null").replace("\"requestID\":null", "\"requestID\":\"capture-uuid\"")
        val decoded = checkNotNull(YouTubePlaybackMessage.decode(paused))
        assertNull(decoded.sample.seconds)
        assertEquals("capture-uuid", decoded.requestID)
        assertNull(checkNotNull(YouTubePlaybackMessage.decode(packet)).requestID)
    }
    @Test fun trackedDefaultsTrueButOnlyActualBooleanCanDisablePositionTracking() {
        assertTrue(checkNotNull(YouTubePlaybackMessage.decode(packet)).tracked)
        assertFalse(checkNotNull(YouTubePlaybackMessage.decode(packet.dropLast(1) + ",\"tracked\":false}")).tracked)
        listOf("null", "0", "\"false\"", "[]").forEach { value ->
            assertNull(value, YouTubePlaybackMessage.decode(packet.dropLast(1) + ",\"tracked\":$value}"))
        }
    }
}
