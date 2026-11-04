package com.nash.skyos.ui.model

/** Decoration policy only; no Android, rendering, lifecycle or provider dependencies. */
internal data class SkydownLottiePlaybackPolicy(
    val repeats: Boolean,
    val finiteConsumed: Boolean = false,
) {
    fun decide(
        active: Boolean,
        visible: Boolean,
        foreground: Boolean,
        suppressed: Boolean,
    ): SkydownLottiePlaybackDecision {
        // A hidden/background cue was not presented statically and must retain its phase.
        if (!visible || !foreground) return decision(SkydownLottiePlaybackAction.Pause)
        if (!active || suppressed) return SkydownLottiePlaybackDecision(
            SkydownLottiePlaybackAction.Rest,
            completed(),
        )
        if (!repeats && finiteConsumed) return decision(SkydownLottiePlaybackAction.Rest)
        return decision(SkydownLottiePlaybackAction.Play)
    }

    /** A finite cue cannot replay until its mounted cue identity is replaced. */
    fun completed(): SkydownLottiePlaybackPolicy =
        if (repeats || finiteConsumed) this else copy(finiteConsumed = true)

    private fun decision(action: SkydownLottiePlaybackAction) =
        SkydownLottiePlaybackDecision(action, this)
}

internal enum class SkydownLottiePlaybackAction { Play, Pause, Rest }

internal data class SkydownLottiePlaybackDecision(
    val action: SkydownLottiePlaybackAction,
    val nextPolicy: SkydownLottiePlaybackPolicy,
)
