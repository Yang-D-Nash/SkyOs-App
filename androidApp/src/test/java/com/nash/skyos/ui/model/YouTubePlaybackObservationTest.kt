package com.nash.skyos.ui.model

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class YouTubePlaybackObservationTest {
    @Test fun relatedClipPlayingPauseAndEndNeverWriteConfiguredClipCheckpoint() {
        val session = YouTubePlaybackSession { 1L }
        val lease = checkNotNull(session.begin("AAAAAAAAAAA", "load"))
        val observation = YouTubePlaybackObservation(session, lease)
        assertEquals(YouTubePlaybackObservation.Outcome.Accepted, observation.receive(message(lease, 1, 7.0), true))
        for ((index, state) in listOf(YouTubePlaybackCheckpoint.State.Playing,
            YouTubePlaybackCheckpoint.State.Paused, YouTubePlaybackCheckpoint.State.Ended).withIndex()) {
            val related = message(lease, index + 2L, 99.0).copy(tracked = false,
                sample = YouTubePlaybackCheckpoint.Sample(index + 2L, state, null, null))
            assertEquals(YouTubePlaybackObservation.Outcome.Untracked, observation.receive(related, true))
        }
        assertEquals(7.0, checkNotNull(session.savedPosition(lease.videoID)), 0.0)
        assertEquals(YouTubePlaybackObservation.Outcome.Duplicate, observation.receive(message(lease, 3, 99.0), true))
        assertEquals(7.0, checkNotNull(session.savedPosition(lease.videoID)), 0.0)
        assertEquals(YouTubePlaybackObservation.Outcome.Accepted, observation.receive(message(lease, 5, 8.0), true))
    }
    @Test fun hiddenPlayingAndOldAccountCannotArmOrMutatePosition() {
        var epoch = 1L
        val session = YouTubePlaybackSession { epoch }
        val lease = checkNotNull(session.begin("AAAAAAAAAAA", "load"))
        val observation = YouTubePlaybackObservation(session, lease)
        assertEquals(YouTubePlaybackObservation.Outcome.HiddenPlaying, observation.receive(message(lease, 1, 7.0), false))
        val paused = message(lease, 2, 0.0).copy(sample = YouTubePlaybackCheckpoint.Sample(2, YouTubePlaybackCheckpoint.State.Paused, 0.0))
        assertEquals(YouTubePlaybackObservation.Outcome.Ignored, observation.receive(paused, true))
        assertNull(session.savedPosition(lease.videoID))
        epoch = 2
        assertEquals(YouTubePlaybackObservation.Outcome.Invalid, observation.receive(message(lease, 3, 99.0), true))
    }
    private fun message(lease: YouTubePlaybackCheckpoint.Lease, sequence: Long, seconds: Double) =
        YouTubePlaybackMessage(lease.token, lease.videoID,
            YouTubePlaybackCheckpoint.Sample(sequence, YouTubePlaybackCheckpoint.State.Playing, seconds), null)
}
