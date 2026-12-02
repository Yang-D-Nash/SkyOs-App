package com.nash.skyos.ui.model

import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleObserver
import androidx.lifecycle.LifecycleOwner
import com.nash.skyos.ui.component.MediaForegroundObserver
import com.skydown.shared.model.Track
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/** Actual lifecycle observer + music session with memory ports; no Activity, native player or stream. */
class MediaForegroundObserverTest {
    private val owner = object : LifecycleOwner {
        override val lifecycle = object : Lifecycle() {
            override val currentState = State.INITIALIZED
            override fun addObserver(observer: LifecycleObserver) = Unit
            override fun removeObserver(observer: LifecycleObserver) = Unit
        }
    }

    @Test fun onlyResumedGrantsAdmissionAndClosedCallbacksReadNoState() {
        var state = Lifecycle.State.INITIALIZED
        var reads = 0
        val flags = mutableListOf<Boolean>()
        val observer = MediaForegroundObserver({ reads++; state }, flags::add)
        for (next in listOf(Lifecycle.State.DESTROYED, Lifecycle.State.INITIALIZED, Lifecycle.State.CREATED,
                Lifecycle.State.STARTED, Lifecycle.State.RESUMED)) {
            state = next; observer.synchronize()
        }
        assertEquals(listOf(false, false, false, false, true), flags)
        observer.close()
        val before = reads
        observer.synchronize(); observer.onStateChanged(owner, Lifecycle.Event.ON_RESUME); observer.close()
        assertEquals(before, reads)
        assertEquals(6, flags.size)
        assertFalse(flags.last())
    }

    @Test fun rapidPauseResumeIsNotLostEvenIfTheUiOnlySeesResumed() {
        val flags = mutableListOf<Boolean>()
        val observer = MediaForegroundObserver({ Lifecycle.State.RESUMED }, flags::add)
        observer.synchronize()
        observer.onStateChanged(owner, Lifecycle.Event.ON_PAUSE)
        observer.onStateChanged(owner, Lifecycle.Event.ON_RESUME)
        assertEquals(listOf(true, false, true), flags)
        observer.close()
    }

    @Test fun inactiveStartAndStaleResumeCannotGrantForegroundUntilActualStateIsResumed() {
        var state = Lifecycle.State.STARTED
        val flags = mutableListOf<Boolean>()
        val observer = MediaForegroundObserver({ state }, flags::add)
        observer.onStateChanged(owner, Lifecycle.Event.ON_START)
        observer.onStateChanged(owner, Lifecycle.Event.ON_RESUME)
        assertEquals(listOf(false, false), flags)
        state = Lifecycle.State.RESUMED
        observer.onStateChanged(owner, Lifecycle.Event.ON_RESUME)
        observer.onStateChanged(owner, Lifecycle.Event.ON_STOP)
        assertEquals(listOf(false, false, true, false), flags)
        observer.close()
    }

    @Test fun realSessionCapturesBeforePauseAndReturnNeedsExplicitPlayDespiteOldReplies() {
        val transport = MemoryTransport()
        val session = MusicPreviewSession(transport)
        val observer = MediaForegroundObserver({ Lifecycle.State.RESUMED }, session::setForeground)
        val work = Track(7, 1, artistName = "Memory artist", trackName = "Memory work", previewUrl = "https://example.invalid/work.mp3")
        observer.synchronize(); session.toggle(work)
        val oldCallback = transport.callbacks.last()
        oldCallback(MusicPreviewEvent.Playing)
        transport.position = 7_125
        observer.onStateChanged(owner, Lifecycle.Event.ON_PAUSE)
        assertEquals(MusicPreviewPhase.Paused, session.state.value.phase)
        assertEquals(7_125L, session.state.value.positionMillis)
        assertFalse(transport.desired)
        oldCallback(MusicPreviewEvent.Playing); oldCallback(MusicPreviewEvent.Ended)
        assertEquals(work, session.state.value.track)
        observer.onStateChanged(owner, Lifecycle.Event.ON_RESUME)
        assertEquals(1, transport.starts)
        assertEquals(0, transport.resumes)
        assertFalse(transport.desired)
        session.toggle(work)
        assertEquals(1, transport.resumes)
        assertTrue(transport.desired)
        assertEquals(7_125L, transport.position)
        observer.close(); session.close()
    }

    @Test fun oldDisposedObserverCannotPauseANewerLifecycleOwner() {
        val flags = mutableListOf<Boolean>()
        val old = MediaForegroundObserver({ Lifecycle.State.RESUMED }, flags::add)
        old.synchronize(); old.close()
        val current = MediaForegroundObserver({ Lifecycle.State.RESUMED }, flags::add)
        current.synchronize()
        val before = flags.toList()
        old.onStateChanged(owner, Lifecycle.Event.ON_PAUSE); old.close()
        assertEquals(before, flags)
        assertTrue(flags.last())
        current.close()
    }

    private class MemoryTransport : MusicPreviewTransport {
        var position = 0L
        var desired = false
        var starts = 0
        var resumes = 0
        var identity: MusicPreviewIdentity? = null
        val callbacks = mutableListOf<(MusicPreviewEvent) -> Unit>()
        override fun start(identity: MusicPreviewIdentity, positionMillis: Long, observer: (MusicPreviewEvent) -> Unit) {
            this.identity = identity; position = positionMillis; desired = true; starts++; callbacks += observer
        }
        override fun resume(observer: (MusicPreviewEvent) -> Unit) { resumes++; desired = true; callbacks += observer }
        override fun pause() { desired = false }
        override fun positionMillis() = position
        override fun retains(identity: MusicPreviewIdentity) = identity == this.identity
        override fun clear() { identity = null; desired = false; position = 0 }
        override fun close() { desired = false }
    }
}
