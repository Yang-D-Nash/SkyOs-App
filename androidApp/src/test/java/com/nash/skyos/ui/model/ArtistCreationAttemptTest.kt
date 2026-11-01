package com.nash.skyos.ui.model

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class ArtistCreationAttemptTest {
    @Test fun retainsDraftUntilConfirmedAndCurrent() {
        assertNull(ArtistCreationAttempt.begin("  ", false))
        assertNull(ArtistCreationAttempt.begin("Artist", true))
        val attempt = requireNotNull(ArtistCreationAttempt.begin(" Artist ", false))
        assertEquals("Artist", attempt.name)
        assertFalse(attempt.shouldClear(" Artist ", false, true))
        assertTrue(attempt.shouldClear(" Artist ", true, true))
        assertFalse(attempt.shouldClear("Next artist", true, true))
        assertFalse(attempt.shouldClear(" Artist ", true, false))
        assertEquals(64, requireNotNull(ArtistCreationAttempt.begin("a".repeat(100), false)).name.length)
    }
}
