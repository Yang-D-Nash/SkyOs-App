package com.nash.skyos.ui.model

import kotlin.math.pow

/** Presentation only. Feature/server state still owns authorization and idempotency. */
enum class SkydownActionPhase {
    Ready, Busy, Unavailable;

    val canActivate: Boolean get() = this == Ready
    val preservesIntentAppearance: Boolean get() = this != Unavailable

    companion object {
        fun resolve(enabled: Boolean, isLoading: Boolean): SkydownActionPhase =
            if (isLoading) Busy else if (enabled) Ready else Unavailable

        /** Maximum sRGB contrast for an opaque fill, with actual white/black label colors. */
        fun labelUsesWhite(red: Float, green: Float, blue: Float): Boolean {
            fun linear(component: Float): Double {
                val value = if (component.isFinite()) component.toDouble().coerceIn(0.0, 1.0) else 0.0
                return if (value <= 0.04045) value / 12.92 else ((value + 0.055) / 1.055).pow(2.4)
            }
            val luminance = 0.2126 * linear(red) + 0.7152 * linear(green) + 0.0722 * linear(blue)
            return 1.05 / (luminance + 0.05) > (luminance + 0.05) / 0.05
        }
    }
}
