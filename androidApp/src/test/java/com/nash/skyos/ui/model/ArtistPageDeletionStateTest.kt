package com.nash.skyos.ui.model

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertTrue
import org.junit.Test

class ArtistPageDeletionStateTest {
    @Test fun authorizationAndSaveExcludeDeletion() {
        val state = ArtistPageDeletionState()
        assertEquals(state, state.starting("page", false, false))
        assertEquals(state, state.starting("page", true, true))
        assertEquals(state, state.starting(" \n", true, false))
    }
    @Test fun pendingExcludesEditsAndDuplicateRequests() {
        val state = ArtistPageDeletionState().starting("page", true, false)
        assertFalse(state.allowsEditing)
        assertNotNull(state.pending)
        assertEquals(state, state.starting("page", true, false))
    }
    @Test fun failureAndRetryDoNotAdoptOldSuccess() {
        val pending = ArtistPageDeletionState().starting("page", true, false)
        val first = requireNotNull(pending.pending)
        val failed = pending.finished(first, false)
        assertTrue(failed.allowsEditing && failed.failed)
        val retry = failed.starting("page", true, false)
        assertEquals(retry, retry.finished(first, true))
        val confirmed = retry.finished(requireNotNull(retry.pending), true)
        assertTrue(confirmed.confirmed)
        assertFalse(confirmed.allowsEditing || confirmed.failed)
        assertEquals(confirmed, confirmed.starting("page", true, false))
    }
    @Test fun retiredContextCannotFinishTheNewAttempt() {
        val pending = ArtistPageDeletionState().starting("page", true, false)
        val old = requireNotNull(pending.pending)
        val replacement = pending.invalidating().starting("other", true, false)
        assertEquals(replacement, replacement.finished(old, true))
        assertEquals("other", replacement.pending?.documentID)
    }
    @Test fun receiptCannotLockAFreshPersistedPageButCanConfirmTheExpectedFallback() {
        val pending = ArtistPageDeletionState().starting("page", true, false, "version-1")
        val attempt = requireNotNull(pending.pending)
        assertTrue(ArtistPageDeletionState.receiptMatches(attempt, "page", true, "version-1"))
        assertFalse(ArtistPageDeletionState.receiptMatches(attempt, "page", true, "version-2"))
        assertFalse(ArtistPageDeletionState.receiptMatches(attempt, "other", false, null))
        assertTrue(ArtistPageDeletionState.receiptMatches(attempt, "page", false, null))
        val obsolete = pending.finished(attempt, true, false)
        assertTrue(obsolete.failed && obsolete.allowsEditing)
        assertFalse(obsolete.confirmed)
        val confirmed = pending.finished(attempt, true).observing("page", false, null)
        assertTrue(confirmed.confirmed)
        val recreated = confirmed.observing("page", true, "recreated-version")
        assertFalse(recreated.confirmed)
        assertTrue(recreated.allowsEditing && recreated.failed)
    }
}
