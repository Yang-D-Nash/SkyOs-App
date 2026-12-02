package com.nash.skyos.ui.model

import androidx.media3.common.Player
import com.nash.skyos.ui.component.NativeVideoInterruptionObserver
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Test

/** Production listener with callback ports only, not an ExoPlayer, stream, audio focus request or device test. */
class NativeVideoInterruptionObserverTest {
    @Test fun suppressionCapturesBeforeDisarmingAndFocusReturnDoesNotAutomaticallyPlay() {
        val events = mutableListOf<String>()
        var suppression = Player.PLAYBACK_SUPPRESSION_REASON_TRANSIENT_AUDIO_FOCUS_LOSS
        var playing = true
        val observer = NativeVideoInterruptionObserver({ suppression }, { playing }, { events += "capture" },
            { events += "pause"; playing = false })
        observer.onPlaybackSuppressionReasonChanged(suppression)
        assertEquals(listOf("capture", "pause"), events)
        suppression = Player.PLAYBACK_SUPPRESSION_REASON_NONE
        observer.onPlaybackSuppressionReasonChanged(suppression)
        assertFalse(playing)
        assertEquals(2, events.size)
    }

    @Test fun queuedOldSuppressionOrPauseDoesNotInterruptANewUnsuppressedPlayRequest() {
        var effects = 0
        val observer = NativeVideoInterruptionObserver({ Player.PLAYBACK_SUPPRESSION_REASON_NONE }, { true },
            { effects++ }, { effects++ })
        observer.onPlaybackSuppressionReasonChanged(Player.PLAYBACK_SUPPRESSION_REASON_TRANSIENT_AUDIO_FOCUS_LOSS)
        observer.onPlayWhenReadyChanged(false, Player.PLAY_WHEN_READY_CHANGE_REASON_AUDIO_FOCUS_LOSS)
        assertEquals(0, effects)
    }

    @Test fun noisyAndPermanentFocusPauseCaptureButUserPauseDoesNotRecursivelyRetriggerTheListener() {
        val events = mutableListOf<String>()
        val observer = NativeVideoInterruptionObserver({ Player.PLAYBACK_SUPPRESSION_REASON_NONE }, { false },
            { events += "capture" }, { events += "pause" })
        observer.onPlayWhenReadyChanged(false, Player.PLAY_WHEN_READY_CHANGE_REASON_AUDIO_BECOMING_NOISY)
        observer.onPlayWhenReadyChanged(false, Player.PLAY_WHEN_READY_CHANGE_REASON_AUDIO_FOCUS_LOSS)
        observer.onPlayWhenReadyChanged(false, Player.PLAY_WHEN_READY_CHANGE_REASON_USER_REQUEST)
        assertEquals(listOf("capture", "pause", "capture", "pause"), events)
    }

    @Test fun closedOrReplacedContextNeverInspectsOrPausesTheReleasedPlayer() {
        var current = false
        var released = false
        var effects = 0
        val observer = NativeVideoInterruptionObserver({ check(!released); 1 }, { check(!released); false },
            { effects++ }, { effects++ }, { check(!released); current })
        observer.onPlaybackSuppressionReasonChanged(1)
        observer.onPlayWhenReadyChanged(false, Player.PLAY_WHEN_READY_CHANGE_REASON_AUDIO_FOCUS_LOSS)
        assertEquals(0, effects)
        observer.close(); released = true; current = true
        observer.onPlaybackSuppressionReasonChanged(1)
        observer.onPlayWhenReadyChanged(false, Player.PLAY_WHEN_READY_CHANGE_REASON_AUDIO_BECOMING_NOISY)
        assertEquals(0, effects)
    }

    @Test fun captureMayRetireTheOldSourceWithoutPausingItsReplacement() {
        var current = true
        val effects = mutableListOf<String>()
        val observer = NativeVideoInterruptionObserver({ 1 }, { true },
            { effects += "capture"; current = false }, { effects += "pause" }, { current })
        observer.onPlaybackSuppressionReasonChanged(1)
        assertEquals(listOf("capture"), effects)
    }

    @Test fun synchronousFocusCallbacksCannotReenterAnExistingCapture() {
        val effects = mutableListOf<String>()
        lateinit var observer: NativeVideoInterruptionObserver
        observer = NativeVideoInterruptionObserver({ 1 }, { true },
            { effects += "capture"; observer.onPlaybackSuppressionReasonChanged(1) }, { effects += "pause" })
        observer.onPlaybackSuppressionReasonChanged(1)
        assertEquals(listOf("capture", "pause"), effects)
    }
}
