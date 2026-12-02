package com.nash.skyos.ui.model

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class YouTubePlaybackSessionTest {
    @Test fun accountGenerationRetiresCallbacksBeforeAnyRecompositionIncludingABA() {
        var epoch = 1L
        val session = YouTubePlaybackSession { epoch }
        val old = checkNotNull(session.begin("AAAAAAAAAAA", "old"))
        assertTrue(session.receive(sample(1, 7.0), old))
        epoch = 2
        assertFalse(session.receive(sample(2, 99.0), old))
        assertNull(session.savedPosition("AAAAAAAAAAA"))
        val other = checkNotNull(session.begin("AAAAAAAAAAA", "other"))
        epoch = 3
        session.close(other)
        val returned = checkNotNull(session.begin("AAAAAAAAAAA", "returned"))
        assertEquals(0.0, returned.startSeconds, 0.0)
        assertFalse(session.isCurrent(old))
        assertFalse(session.isCurrent(other))
        assertTrue(session.isCurrent(returned))
    }
    @Test fun newerLoadWinsEvenWhenOldFinalCaptureAndCloseArriveLate() {
        val session = YouTubePlaybackSession { 1L }
        val old = checkNotNull(session.begin("AAAAAAAAAAA", "old"))
        assertTrue(session.receive(sample(1, 7.0), old))
        val newer = checkNotNull(session.begin("AAAAAAAAAAA", "newer"))
        assertFalse(session.receive(sample(2, 99.0), old))
        session.close(old)
        assertTrue(session.isCurrent(newer))
        assertEquals(7.0, newer.startSeconds, 0.0)
        assertTrue(session.receive(sample(1, 8.0), newer))
        session.close(newer)
        assertEquals(8.0, checkNotNull(session.begin("AAAAAAAAAAA", "again")).startSeconds, 0.0)
    }
    @Test fun readyStartupAndFailedCaptureDoNotInventZeroOrConfirmedPlayback() {
        val session = YouTubePlaybackSession { 1L }
        val first = checkNotNull(session.begin("AAAAAAAAAAA", "first"))
        assertTrue(session.receive(sample(1, 7.0), first))
        session.close(first)
        val reopened = checkNotNull(session.begin("AAAAAAAAAAA", "second"))
        assertTrue(session.receive(YouTubePlaybackCheckpoint.Sample(1, YouTubePlaybackCheckpoint.State.Ready, 0.0), reopened))
        assertFalse(session.receive(YouTubePlaybackCheckpoint.Sample(2, YouTubePlaybackCheckpoint.State.Paused, 0.0), reopened))
        assertTrue(session.receive(YouTubePlaybackCheckpoint.Sample(3, YouTubePlaybackCheckpoint.State.Error), reopened))
        assertFalse(session.receive(sample(4, 0.0), reopened))
        assertEquals(7.0, checkNotNull(session.savedPosition("AAAAAAAAAAA")), 0.0)
    }
    private fun sample(sequence: Long, time: Double) =
        YouTubePlaybackCheckpoint.Sample(sequence, YouTubePlaybackCheckpoint.State.Playing, time)
}
