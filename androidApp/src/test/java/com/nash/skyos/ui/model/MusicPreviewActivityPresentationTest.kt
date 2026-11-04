package com.nash.skyos.ui.model

import com.nash.skyos.ui.model.MusicPreviewActivityPresentation.Failed
import com.nash.skyos.ui.model.MusicPreviewActivityPresentation.Idle
import com.nash.skyos.ui.model.MusicPreviewActivityPresentation.Paused
import com.nash.skyos.ui.model.MusicPreviewActivityPresentation.Pending
import com.nash.skyos.ui.model.MusicPreviewActivityPresentation.Signal
import org.junit.Assert.assertEquals
import org.junit.Test

class MusicPreviewActivityPresentationTest {
    @Test fun allFlagCombinationsUseTheSameExplicitPriorityTableAsIOS() {
        val expected = listOf(Idle, Failed, Paused, Failed, Idle, Failed, Paused, Failed,
            Pending, Failed, Paused, Failed, Signal, Failed, Paused, Failed)
        expected.forEachIndexed { flags, presentation ->
            assertEquals("flags=$flags", presentation, MusicPreviewActivityPresentation.resolve(
                requested = flags and 8 != 0, playing = flags and 4 != 0,
                paused = flags and 2 != 0, failed = flags and 1 != 0))
        }
    }

    @Test fun failedAndPausedTakePriorityOverStalePlayingFlags() {
        assertEquals(Failed, MusicPreviewActivityPresentation.resolve(true, true, true, true))
        assertEquals(Paused, MusicPreviewActivityPresentation.resolve(true, true, true, false))
        assertEquals(Idle, MusicPreviewActivityPresentation.resolve(false, true, false, false))
    }

    @Test fun requestPlaybackBufferPauseRetrySequenceOnlySignalsRealPlaying() {
        val states = listOf(
            MusicPreviewActivityPresentation.resolve(false, false, false, false),
            MusicPreviewActivityPresentation.resolve(true, false, false, false),
            MusicPreviewActivityPresentation.resolve(true, true, false, false),
            MusicPreviewActivityPresentation.resolve(true, false, false, false),
            MusicPreviewActivityPresentation.resolve(false, false, true, false),
            MusicPreviewActivityPresentation.resolve(false, false, false, true),
            MusicPreviewActivityPresentation.resolve(true, false, false, false),
        )
        assertEquals(listOf(Idle, Pending, Signal, Pending, Paused, Failed, Pending), states)
    }
}
