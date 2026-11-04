package com.nash.skyos.ui.component

import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleEventObserver
import androidx.lifecycle.LifecycleOwner

/** Immediate media admission only: returning grants permission, never a Play command. */
internal class MediaForegroundObserver(private val currentState: () -> Lifecycle.State,
    private val setForeground: (Boolean) -> Unit) : LifecycleEventObserver {
    private var closed = false
    fun synchronize() { if (!closed) setForeground(currentState().isAtLeast(Lifecycle.State.RESUMED)) }
    override fun onStateChanged(source: LifecycleOwner, event: Lifecycle.Event) {
        if (closed) return
        when (event) {
            Lifecycle.Event.ON_PAUSE, Lifecycle.Event.ON_STOP, Lifecycle.Event.ON_DESTROY -> setForeground(false)
            else -> synchronize()
        }
    }
    fun close() { if (!closed) { closed = true; setForeground(false) } }
}
