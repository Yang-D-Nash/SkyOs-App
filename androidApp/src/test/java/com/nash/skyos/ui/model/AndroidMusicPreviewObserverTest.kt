package com.nash.skyos.ui.model

import androidx.media3.common.Player
import com.nash.skyos.data.music.AndroidMusicPreviewObserver
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/** Actual listener and opaque error identity port; no ExoPlayer, Android clock, native focus or stream. */
class AndroidMusicPreviewObserverTest {
    @Test fun suppressionReportsBeforeFallbackPauseEvenWhenConsumerIgnoresTheEvent() {
        val memory = Memory()
        memory.suppression = Player.PLAYBACK_SUPPRESSION_REASON_TRANSIENT_AUDIO_FOCUS_LOSS
        memory.listener.onPlaybackSuppressionReasonChanged(memory.suppression)
        assertEquals(listOf("event:Paused", "pause"), memory.effects)
        assertFalse(memory.desired)
        memory.suppression = Player.PLAYBACK_SUPPRESSION_REASON_NONE
        memory.listener.onPlaybackSuppressionReasonChanged(memory.suppression)
        assertEquals(2, memory.effects.size)
        assertFalse(memory.desired)
    }

    @Test fun queuedOldEventsCannotChangeTheCurrentUnsuppressedPlayingSource() {
        val memory = Memory()
        memory.playing = false
        memory.listener.onIsPlayingChanged(true)
        memory.listener.onPlaybackStateChanged(Player.STATE_ENDED)
        memory.listener.onPlaybackStateChanged(Player.STATE_BUFFERING)
        memory.listener.onPlayWhenReadyChanged(false, Player.PLAY_WHEN_READY_CHANGE_REASON_AUDIO_FOCUS_LOSS)
        memory.listener.onPlaybackSuppressionReasonChanged(Player.PLAYBACK_SUPPRESSION_REASON_TRANSIENT_AUDIO_FOCUS_LOSS)
        assertTrue(memory.effects.isEmpty())
        assertTrue(memory.desired)
    }

    @Test fun sourceAttemptOrAccountReplacementRejectsEveryOldCallbackAndTimeout() {
        val memory = Memory()
        memory.current = false
        memory.playing = true; memory.state = Player.STATE_ENDED
        memory.suppression = Player.PLAYBACK_SUPPRESSION_REASON_TRANSIENT_AUDIO_FOCUS_LOSS
        memory.error = Any()
        memory.listener.onIsPlayingChanged(true)
        memory.listener.onPlaybackStateChanged(Player.STATE_ENDED)
        memory.listener.onPlayWhenReadyChanged(false, Player.PLAY_WHEN_READY_CHANGE_REASON_AUDIO_FOCUS_LOSS)
        memory.listener.onPlaybackSuppressionReasonChanged(memory.suppression)
        memory.listener.onTransportError(memory.error!!)
        memory.listener.timeout()
        assertTrue(memory.effects.isEmpty())
        assertEquals(0, memory.getterReads)
    }

    @Test fun realLoadingAndPlayingUseLiveFactsAndDoNotReplayTheirOldStates() {
        val memory = Memory()
        memory.state = Player.STATE_BUFFERING
        memory.listener.onPlaybackStateChanged(Player.STATE_BUFFERING)
        assertEquals(listOf("event:Loading", "waiting"), memory.effects)
        memory.state = Player.STATE_READY; memory.playing = true
        memory.listener.onIsPlayingChanged(true)
        assertEquals(listOf("event:Loading", "waiting", "settled", "event:Playing"), memory.effects)
        memory.listener.onPlaybackStateChanged(Player.STATE_BUFFERING)
        assertEquals(4, memory.effects.size)
    }

    @Test fun aConsumerStartingANewerAttemptIsNotPausedByTheOldFallback() {
        val memory = Memory()
        memory.onEvent = { if (it == MusicPreviewEvent.Paused) memory.current = false }
        memory.suppression = Player.PLAYBACK_SUPPRESSION_REASON_TRANSIENT_AUDIO_FOCUS_LOSS
        memory.listener.onPlaybackSuppressionReasonChanged(memory.suppression)
        assertEquals(listOf("event:Paused"), memory.effects)
        assertTrue(memory.desired)
    }

    @Test fun closedObserverNeverReadsReleasedPlayerPorts() {
        val memory = Memory()
        memory.listener.close()
        memory.released = true
        memory.listener.onIsPlayingChanged(true)
        memory.listener.onPlaybackStateChanged(Player.STATE_ENDED)
        memory.listener.onPlayWhenReadyChanged(false, Player.PLAY_WHEN_READY_CHANGE_REASON_AUDIO_BECOMING_NOISY)
        memory.listener.onPlaybackSuppressionReasonChanged(Player.PLAYBACK_SUPPRESSION_REASON_TRANSIENT_AUDIO_FOCUS_LOSS)
        memory.listener.onTransportError(Any())
        memory.listener.timeout()
        assertTrue(memory.effects.isEmpty())
        assertEquals(0, memory.getterReads)
    }

    @Test fun onlyTheActualCurrentOpaqueTransportErrorCanFailAndPauseThisAttempt() {
        val memory = Memory()
        memory.error = Any()
        memory.listener.onTransportError(Any())
        assertTrue(memory.effects.isEmpty())
        memory.listener.onTransportError(memory.error!!)
        assertEquals(listOf("event:Failed", "pause"), memory.effects)
        assertFalse(memory.desired)
    }

    @Test fun watchdogOnlyFailsAnActuallyBufferingDesiredCurrentSource() {
        val memory = Memory()
        memory.listener.timeout()
        assertTrue(memory.effects.isEmpty())
        memory.state = Player.STATE_BUFFERING; memory.desired = false
        memory.listener.timeout()
        assertTrue(memory.effects.isEmpty())
        memory.desired = true; memory.listener.timeout()
        assertEquals(listOf("event:Failed", "pause"), memory.effects)
    }

    @Test fun synchronousPauseCallbacksCannotReenterTheCaptureReportLoop() {
        val memory = Memory()
        memory.onPause = {
            memory.listener.onPlayWhenReadyChanged(false, Player.PLAY_WHEN_READY_CHANGE_REASON_USER_REQUEST)
        }
        memory.desired = false
        memory.listener.onPlayWhenReadyChanged(false, Player.PLAY_WHEN_READY_CHANGE_REASON_AUDIO_BECOMING_NOISY)
        assertEquals(listOf("event:Paused", "pause"), memory.effects)
    }

    @Test fun actualEndIsTerminalButDoesNotSynthesizePlayOnSubsequentReady() {
        val memory = Memory()
        memory.state = Player.STATE_ENDED
        memory.listener.onPlaybackStateChanged(Player.STATE_ENDED)
        assertEquals(listOf("settled", "event:Ended", "pause"), memory.effects)
        memory.state = Player.STATE_READY
        memory.listener.onPlaybackStateChanged(Player.STATE_READY)
        assertFalse(memory.desired)
        assertEquals(3, memory.effects.size)
    }

    private class Memory {
        var current = true
        var released = false
        var getterReads = 0
        var desired = true
        var playing = false
        var state = Player.STATE_READY
        var suppression = Player.PLAYBACK_SUPPRESSION_REASON_NONE
        var error: Any? = null
        var onEvent: (MusicPreviewEvent) -> Unit = {}
        var onPause: () -> Unit = {}
        val effects = mutableListOf<String>()
        private fun <T> read(value: T): T { check(!released); getterReads++; return value }
        val listener = AndroidMusicPreviewObserver({ check(!released); current },
            { read(playing) }, { read(desired) }, { read(state) }, { read(suppression) }, { read(error) },
            { effects += "event:${it.javaClass.simpleName}"; onEvent(it) }, { effects += "waiting" }, { effects += "settled" },
            { effects += "pause"; desired = false; playing = false; onPause() })
    }
}
