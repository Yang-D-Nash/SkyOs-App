package com.nash.skyos.ui.model

import androidx.media3.common.Player
import com.nash.skyos.ui.component.OneShotMediaPlaybackObserver
import org.junit.Assert.assertEquals
import org.junit.Test

/** Actual listener with readonly ports only; no native player, UI lifecycle, asset or provider. */
class OneShotMediaPlaybackObserverTest {
    @Test fun initializationPauseDoesNotCancelTheFirstExplicitRequest() {
        val memory = Memory()
        memory.observer.synchronize()
        memory.observer.onPlayWhenReadyChanged(false, Player.PLAY_WHEN_READY_CHANGE_REASON_USER_REQUEST)
        assertEquals(0, memory.stops)
        memory.desired = true; memory.state = Player.STATE_BUFFERING
        memory.observer.onPlayWhenReadyChanged(true, Player.PLAY_WHEN_READY_CHANGE_REASON_USER_REQUEST)
        memory.desired = false
        memory.observer.onPlayWhenReadyChanged(false, Player.PLAY_WHEN_READY_CHANGE_REASON_USER_REQUEST)
        assertEquals(1, memory.stops)
    }

    @Test fun confirmedEndDisarmsOnceAndANewExplicitPlayCanRearm() {
        val memory = Memory()
        memory.desired = true; memory.observer.synchronize()
        memory.state = Player.STATE_ENDED
        memory.observer.onPlaybackStateChanged(Player.STATE_ENDED)
        memory.observer.onPlaybackStateChanged(Player.STATE_ENDED)
        assertEquals(1, memory.stops)
        memory.state = Player.STATE_READY
        memory.observer.onPlayWhenReadyChanged(true, Player.PLAY_WHEN_READY_CHANGE_REASON_USER_REQUEST)
        memory.desired = false
        memory.observer.onPlayWhenReadyChanged(false, Player.PLAY_WHEN_READY_CHANGE_REASON_USER_REQUEST)
        assertEquals(2, memory.stops)
    }

    @Test fun stalePayloadsCannotDisarmCurrentPlayback() {
        val memory = Memory()
        memory.desired = true; memory.observer.synchronize()
        memory.observer.onPlaybackStateChanged(Player.STATE_ENDED)
        memory.observer.onPlayWhenReadyChanged(false, Player.PLAY_WHEN_READY_CHANGE_REASON_AUDIO_FOCUS_LOSS)
        assertEquals(0, memory.stops)
        memory.desired = false
        memory.observer.onPlayWhenReadyChanged(false, Player.PLAY_WHEN_READY_CHANGE_REASON_USER_REQUEST)
        assertEquals(1, memory.stops)
    }

    @Test fun unpreparedIdleIntentIsNotActualPlaybackEvidence() {
        val memory = Memory()
        memory.state = Player.STATE_IDLE; memory.desired = true
        memory.observer.synchronize()
        memory.desired = false
        memory.observer.onPlayWhenReadyChanged(false, Player.PLAY_WHEN_READY_CHANGE_REASON_USER_REQUEST)
        assertEquals(0, memory.stops)
        memory.state = Player.STATE_READY; memory.desired = true
        memory.observer.synchronize(); memory.state = Player.STATE_ENDED
        memory.observer.onPlaybackStateChanged(Player.STATE_ENDED)
        assertEquals(1, memory.stops)
    }

    @Test fun retiredSourceCannotDisarmTheNewSourceRequest() {
        val memory = Memory()
        memory.desired = true; memory.observer.synchronize()
        memory.current = false; memory.desired = false; memory.state = Player.STATE_ENDED
        memory.observer.onPlayWhenReadyChanged(false, Player.PLAY_WHEN_READY_CHANGE_REASON_USER_REQUEST)
        memory.observer.onPlaybackStateChanged(Player.STATE_ENDED)
        memory.observer.synchronize()
        assertEquals(0, memory.stops)
    }

    @Test fun closedListenerDoesNotReadOrMutateReleasedTransport() {
        var reads = 0
        var stops = 0
        val observer = OneShotMediaPlaybackObserver({ reads++; true }, { reads++; Player.STATE_READY },
            { reads++; true }, { stops++ })
        observer.synchronize()
        observer.close()
        val oldReads = reads
        observer.synchronize()
        observer.onPlayWhenReadyChanged(false, Player.PLAY_WHEN_READY_CHANGE_REASON_USER_REQUEST)
        observer.onPlaybackStateChanged(Player.STATE_ENDED)
        assertEquals(oldReads, reads)
        assertEquals(0, stops)
    }

    private class Memory {
        var desired = false
        var state = Player.STATE_READY
        var current = true
        var stops = 0
        val observer = OneShotMediaPlaybackObserver({ desired }, { state }, { current }, { stops++ })
    }
}
