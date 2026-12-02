package com.nash.skyos.ui.model

import androidx.media3.common.Player
import com.nash.skyos.data.MediaPlaybackArbitrator
import com.nash.skyos.ui.component.NativeVideoMediaOwnershipObserver
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.fail
import org.junit.Test

class NativeVideoMediaOwnershipObserverTest {
    @Test fun bufferingIntentClaimsButPausedSelectionDoesNotAndTakeoverCapturesBeforePause() {
        val arbiter = MediaPlaybackArbitrator()
        val first = MemoryPlayer(arbiter)
        val second = MemoryPlayer(arbiter)
        first.listener.attach(); second.listener.attach()
        assertEquals(0, first.pauses)
        first.desired = true; first.state = Player.STATE_BUFFERING; first.listener.synchronize()
        first.position = 7
        second.desired = true; second.state = Player.STATE_BUFFERING; second.listener.synchronize()
        assertEquals(listOf("capture:7", "pause"), first.actions)
        assertFalse(first.desired)
        second.listener.synchronize(); second.listener.synchronize()
        assertEquals(1, first.pauses)
        first.listener.close(); second.listener.close()
    }

    @Test fun latePlayingDoesNotReclaimAfterTakeoverButNewExplicitIntentMay() {
        val arbiter = MediaPlaybackArbitrator()
        val first = MemoryPlayer(arbiter)
        val second = MemoryPlayer(arbiter)
        first.desired = true; first.playing = true; first.listener.attach(); second.listener.attach()
        second.desired = true; second.listener.synchronize()
        first.listener.onIsPlayingChanged(true)
        first.listener.onPlayWhenReadyChanged(true, Player.PLAY_WHEN_READY_CHANGE_REASON_USER_REQUEST)
        first.listener.synchronize()
        assertEquals(0, second.pauses)
        first.desired = true; first.playing = true
        first.listener.onPlayWhenReadyChanged(true, Player.PLAY_WHEN_READY_CHANGE_REASON_USER_REQUEST)
        assertEquals(1, second.pauses)
        first.listener.close(); second.listener.close()
    }

    @Test fun asynchronousPauseStaysDisarmedUntilActualDesiredAndPlayingAreFalse() {
        val arbiter = MediaPlaybackArbitrator()
        val first = MemoryPlayer(arbiter, asynchronousPause = true)
        val second = MemoryPlayer(arbiter)
        first.desired = true; first.playing = true; first.listener.attach(); second.listener.attach()
        second.desired = true; second.listener.synchronize()
        first.listener.onIsPlayingChanged(true); first.listener.synchronize()
        assertEquals(0, second.pauses)
        first.desired = false; first.playing = false
        first.listener.onPlayWhenReadyChanged(false, Player.PLAY_WHEN_READY_CHANGE_REASON_USER_REQUEST)
        first.desired = true; first.playing = true; first.listener.synchronize()
        assertEquals(1, second.pauses)
        first.listener.close(); second.listener.close()
    }

    @Test fun visibilityCapturesOnceAndReturnNeverPlaysOrClaimsWithoutNewIntent() {
        val arbiter = MediaPlaybackArbitrator()
        val player = MemoryPlayer(arbiter)
        player.desired = true; player.playing = true; player.position = 19; player.listener.attach()
        player.visible = false; player.listener.synchronize(); player.listener.synchronize()
        assertEquals(listOf("capture:19", "pause"), player.actions)
        player.visible = true; player.listener.synchronize()
        val other = arbiter.register { fail("Visibility return may not activate a paused native owner") }
        other.activate()
        assertFalse(player.desired)
        assertEquals(1, player.pauses)
        player.listener.close(); other.close()
    }

    @Test fun hiddenAsynchronousPauseDoesNotRepeatCaptureOnEverySynchronization() {
        val player = MemoryPlayer(MediaPlaybackArbitrator(), asynchronousPause = true)
        player.desired = true; player.playing = true; player.listener.attach()
        player.visible = false
        repeat(5) { player.listener.synchronize() }
        assertEquals(listOf("capture:0", "pause"), player.actions)
        player.desired = false; player.playing = false; player.listener.synchronize()
        player.visible = true; player.listener.synchronize()
        assertEquals(1, player.pauses)
        player.listener.close()
    }

    @Test fun idleDesiredItemDoesNotTakeOwnershipBeforePreparation() {
        val arbiter = MediaPlaybackArbitrator()
        val active = MemoryPlayer(arbiter)
        val idle = MemoryPlayer(arbiter)
        active.desired = true; active.listener.attach()
        idle.desired = true; idle.state = Player.STATE_IDLE; idle.listener.attach()
        idle.listener.synchronize()
        assertEquals(0, active.pauses)
        idle.state = Player.STATE_BUFFERING; idle.listener.onPlaybackStateChanged(idle.state)
        assertEquals(1, active.pauses)
        active.listener.close(); idle.listener.close()
    }

    @Test fun invalidatedAndClosedOwnersCannotCapturePauseOrReclaimNewSource() {
        val arbiter = MediaPlaybackArbitrator()
        val old = MemoryPlayer(arbiter)
        val fresh = MemoryPlayer(arbiter)
        old.desired = true; old.playing = true; old.listener.attach(); fresh.listener.attach()
        old.current = false
        fresh.desired = true; fresh.listener.synchronize()
        old.listener.onIsPlayingChanged(true); old.listener.synchronize()
        assertEquals(0, old.pauses)
        assertEquals(0, fresh.pauses)
        old.listener.close(); old.current = true; old.listener.attach(); old.listener.synchronize()
        assertEquals(0, fresh.pauses)
        fresh.listener.close()
    }

    @Test fun staleFalseAndEndedCallbacksCannotReleaseLiveCurrentPlayback() {
        val arbiter = MediaPlaybackArbitrator()
        val current = MemoryPlayer(arbiter)
        val next = MemoryPlayer(arbiter)
        current.desired = true; current.playing = true; current.listener.attach(); next.listener.attach()
        current.listener.onIsPlayingChanged(false)
        current.listener.onPlayWhenReadyChanged(false, Player.PLAY_WHEN_READY_CHANGE_REASON_USER_REQUEST)
        current.listener.onPlaybackStateChanged(Player.STATE_ENDED)
        next.desired = true; next.listener.synchronize()
        assertEquals(1, current.pauses)
        current.listener.close(); next.listener.close()
    }

    @Test fun currentEndOrErrorReleasesOwnershipWithoutPausingOthers() {
        for (ending in listOf(true, false)) {
            val arbiter = MediaPlaybackArbitrator()
            val current = MemoryPlayer(arbiter)
            val next = MemoryPlayer(arbiter)
            current.desired = true; current.listener.attach(); next.listener.attach()
            if (ending) current.state = Player.STATE_ENDED else current.error = true
            current.listener.synchronize()
            next.desired = true; next.listener.synchronize()
            assertEquals(0, current.pauses)
            current.listener.close(); next.listener.close()
        }
    }

    @Test fun closedListenerDoesNotInspectReleasedTransportAndCaptureCannotPauseReplacedSource() {
        val arbiter = MediaPlaybackArbitrator()
        var released = false
        var current = true
        var effects = 0
        val observer = NativeVideoMediaOwnershipObserver({ check(!released); true }, { check(!released); true },
            { check(!released); Player.STATE_READY }, { false }, { current }, { true },
            { effects++; current = false }, { effects++ }, arbiter)
        observer.attach()
        val other = arbiter.register {}
        other.activate()
        assertEquals(1, effects) // Capture changed source; pausing that replacement is forbidden.
        observer.close(); released = true
        observer.onIsPlayingChanged(true)
        observer.onPlayWhenReadyChanged(true, Player.PLAY_WHEN_READY_CHANGE_REASON_USER_REQUEST)
        observer.onPlaybackStateChanged(Player.STATE_READY)
        observer.synchronize()
        assertEquals(1, effects)
        other.close()
    }

    @Test fun immediatePauseResumeBeforeCompositionStillDisarmsTheNativePlayerWithoutAutoplay() {
        val arbiter = MediaPlaybackArbitrator()
        val player = MemoryPlayer(arbiter)
        player.desired = true; player.playing = true; player.position = 23
        player.listener.attach()
        player.listener.setForeground(false)
        player.listener.setForeground(true)
        player.listener.synchronize()
        assertEquals(listOf("capture:23", "pause"), player.actions)
        assertFalse(player.desired)
        val other = arbiter.register { fail("Rapid foreground return must not reclaim the paused native owner") }
        other.activate()
        assertEquals(1, player.pauses)
        player.listener.close(); other.close()
    }

    @Test fun rapidForegroundReturnDoesNotClearAnUnsettledPauseIntent() {
        val arbiter = MediaPlaybackArbitrator()
        val player = MemoryPlayer(arbiter, asynchronousPause = true)
        player.desired = true; player.playing = true
        player.listener.attach()
        player.listener.setForeground(false)
        player.listener.setForeground(true)
        val other = arbiter.register {}
        other.activate()
        val pauses = player.pauses
        player.listener.onIsPlayingChanged(true); player.listener.synchronize()
        assertEquals(pauses, player.pauses)
        player.desired = false; player.playing = false; player.listener.synchronize()
        player.listener.setForeground(false); player.listener.setForeground(true)
        assertFalse(player.desired)
        player.listener.close(); other.close()
    }

    private class MemoryPlayer(arbiter: MediaPlaybackArbitrator, private val asynchronousPause: Boolean = false) {
        var desired = false
        var playing = false
        var state = Player.STATE_READY
        var error = false
        var current = true
        var visible = true
        var position = 0
        val actions = mutableListOf<String>()
        var pauses = 0
        val listener = NativeVideoMediaOwnershipObserver({ desired }, { playing }, { state }, { error },
            { current }, { visible }, { actions += "capture:$position" }, {
                actions += "pause"; pauses++
                if (!asynchronousPause) { desired = false; playing = false }
            }, arbiter)
    }
}
