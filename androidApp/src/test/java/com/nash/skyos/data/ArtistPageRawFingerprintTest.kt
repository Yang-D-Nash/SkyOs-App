package com.nash.skyos.data

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Test

class ArtistPageRawFingerprintTest {
    @Test fun mapOrderIsStableButTimestampNanosecondsAndUnknownFieldsMatter() {
        val first = mapOf("time" to ArtistPageRawTimestamp(100, 1), "unknown" to listOf("a", 1L))
        assertEquals(ArtistPageRawFingerprint.token(first), ArtistPageRawFingerprint.token(first.entries.reversed().associate { it.toPair() }))
        assertNotEquals(ArtistPageRawFingerprint.token(first), ArtistPageRawFingerprint.token(first + ("time" to ArtistPageRawTimestamp(100, 2))))
        assertNotEquals(ArtistPageRawFingerprint.token(first), ArtistPageRawFingerprint.token(first + ("unknown" to listOf("b", 1L))))
    }
    @Test fun allRawContainerAndScalarTypesAreUnambiguous() {
        val timestamp = ArtistPageRawFingerprint.token(mapOf("v" to ArtistPageRawTimestamp(1, 2)))
        assertNotEquals(timestamp, ArtistPageRawFingerprint.token(mapOf("v" to mapOf("\$timestamp" to listOf("1", "2")))))
        assertNotEquals(ArtistPageRawFingerprint.token(mapOf("v" to 1L)), ArtistPageRawFingerprint.token(mapOf("v" to 1.0)))
        assertNotEquals(ArtistPageRawFingerprint.token(mapOf("v" to true)), ArtistPageRawFingerprint.token(mapOf("v" to 1L)))
        assertNotEquals(ArtistPageRawFingerprint.token(mapOf("v" to null)), ArtistPageRawFingerprint.token(emptyMap()))
        assertNotEquals(ArtistPageRawFingerprint.token(mapOf("v" to listOf("a", "b"))), ArtistPageRawFingerprint.token(mapOf("v" to listOf("a|b"))))
    }
    @Test fun bytesPointsReferencesAndStringsHaveExactBoundariesAndUnknownTypesFailClosed() {
        val raw = mapOf("bytes" to byteArrayOf(1, 2), "point" to ArtistPageRawGeoPoint(1.0, 2.0),
            "ref" to ArtistPageRawReference("artistPages/a"), "string" to "\uD800")
        assertNotNull(ArtistPageRawFingerprint.token(raw))
        assertNotEquals(ArtistPageRawFingerprint.token(raw), ArtistPageRawFingerprint.token(raw + ("bytes" to byteArrayOf(1, 3))))
        assertNotEquals(ArtistPageRawFingerprint.token(raw), ArtistPageRawFingerprint.token(raw + ("string" to "\uD801")))
        assertNull(ArtistPageRawFingerprint.token(mapOf("unsupported" to Any())))
        assertNull(ArtistPageRawFingerprint.token(null))
    }
}
