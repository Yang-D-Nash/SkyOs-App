package com.nash.skyos.ui.model

internal data class HomeRiveMotionDecision(
    val canInitialize: Boolean,
    val playing: Boolean,
    val showLayer: Boolean,
)

/** The local decoration cannot delay, enable or intercept a native Home action. */
internal object HomeRiveMotionPolicy {
    fun resolve(
        enabled: Boolean,
        visible: Boolean,
        foreground: Boolean,
        reduceMotion: Boolean,
        lowPower: Boolean,
    ): HomeRiveMotionDecision {
        val allowed = enabled && visible && foreground && !reduceMotion && !lowPower
        return HomeRiveMotionDecision(allowed, allowed, allowed)
    }
}

internal data class HomeRiveInputs(val pressed: Boolean, val lightTheme: Boolean, val active: Boolean) {
    fun changesSince(previous: HomeRiveInputs?): List<Pair<String, Boolean>> = buildList {
        if (previous?.pressed != pressed) add("pressed" to pressed)
        if (previous?.lightTheme != lightTheme) add("lightTheme" to lightTheme)
        if (previous?.active != active) add("active" to active)
    }

    companion object {
        fun presentation(pressed: Boolean, lightTheme: Boolean, active: Boolean) =
            HomeRiveInputs(pressed && active, lightTheme, active)
    }
}
