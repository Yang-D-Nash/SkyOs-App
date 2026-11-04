package com.nash.skyos.ui.model

/** Presentation direction only. This never changes routes, back stacks or feature selections. */
internal enum class SkydownNavigationMotionPlan { Immediate, PrimaryNext, PrimaryPrevious, PresentSurface, DismissSurface, Fade }

internal fun skydownNavigationMotionPlan(initial: String?, target: String?,
    popping: Boolean, reduceMotion: Boolean): SkydownNavigationMotionPlan {
    if (reduceMotion) return SkydownNavigationMotionPlan.Immediate
    val primary = listOf("shop", "music", "home", "video", "ai")
    val overlays = setOf("cart", "settings", "profile", "ownerHub", "chats", "support/{mode}", "chatAdmin/{mode}")
    val from = primary.indexOf(initial)
    val to = primary.indexOf(target)
    return when {
        from >= 0 && to >= 0 && from != to -> if (to > from) SkydownNavigationMotionPlan.PrimaryNext else SkydownNavigationMotionPlan.PrimaryPrevious
        // Back from a nested workspace reveals its parent; it must not present that parent anew.
        popping && initial in overlays -> SkydownNavigationMotionPlan.DismissSurface
        target in overlays -> SkydownNavigationMotionPlan.PresentSurface
        initial in overlays -> SkydownNavigationMotionPlan.DismissSurface
        else -> SkydownNavigationMotionPlan.Fade
    }
}
