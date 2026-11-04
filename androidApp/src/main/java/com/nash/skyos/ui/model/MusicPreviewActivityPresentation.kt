package com.nash.skyos.ui.model

/** Pure presentation priority for verified session flags; never changes playback state. */
internal enum class MusicPreviewActivityPresentation {
    Failed, Paused, Signal, Pending, Idle;

    companion object {
        fun resolve(requested: Boolean, playing: Boolean, paused: Boolean, failed: Boolean): MusicPreviewActivityPresentation = when {
            failed -> Failed
            paused -> Paused
            requested && playing -> Signal
            requested -> Pending
            else -> Idle
        }
    }
}
