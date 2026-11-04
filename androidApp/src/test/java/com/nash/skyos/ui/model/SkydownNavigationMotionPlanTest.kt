package com.nash.skyos.ui.model

import org.junit.Assert.assertEquals
import org.junit.Test

class SkydownNavigationMotionPlanTest {
    private val primary = listOf("shop", "music", "home", "video", "ai")
    private val surfaces = listOf("cart", "settings", "profile", "ownerHub", "chats", "support/{mode}", "chatAdmin/{mode}")

    @Test fun primaryOrderDeterminesDirectionForEveryPair() {
        for ((from, initial) in primary.withIndex()) for ((to, target) in primary.withIndex()) {
            if (from == to) continue
            val expected = if (to > from) SkydownNavigationMotionPlan.PrimaryNext else SkydownNavigationMotionPlan.PrimaryPrevious
            assertEquals(expected, skydownNavigationMotionPlan(initial, target, false, false))
            assertEquals(expected, skydownNavigationMotionPlan(initial, target, true, false))
        }
    }
    @Test fun openingWorkspacesPresentsTheirSurface() {
        for (surface in surfaces) assertEquals(SkydownNavigationMotionPlan.PresentSurface,
            skydownNavigationMotionPlan("home", surface, false, false))
    }
    @Test fun nestedWorkspaceBackDismissesInsteadOfReopeningParent() {
        for (initial in surfaces) for (target in surfaces) assertEquals(SkydownNavigationMotionPlan.DismissSurface,
            skydownNavigationMotionPlan(initial, target, true, false))
    }
    @Test fun forwardNestedWorkspaceStillPresents() {
        assertEquals(SkydownNavigationMotionPlan.PresentSurface,
            skydownNavigationMotionPlan("settings", "profile", false, false))
    }
    @Test fun returningToTopLevelDismissesCurrentSurface() {
        for (surface in surfaces) for (target in primary) assertEquals(SkydownNavigationMotionPlan.DismissSurface,
            skydownNavigationMotionPlan(surface, target, true, false))
    }
    @Test fun reducedMotionIsImmediateForEveryRouteAndDirection() {
        val routes = primary + surfaces + listOf(null, "unknown")
        for (initial in routes) for (target in routes) for (pop in listOf(false, true)) {
            assertEquals(SkydownNavigationMotionPlan.Immediate, skydownNavigationMotionPlan(initial, target, pop, true))
        }
    }
    @Test fun unclassifiedAndSameTopLevelRoutesUseConservativeFade() {
        for (route in primary) assertEquals(SkydownNavigationMotionPlan.Fade,
            skydownNavigationMotionPlan(route, route, false, false))
        assertEquals(SkydownNavigationMotionPlan.Fade, skydownNavigationMotionPlan(null, "unknown", false, false))
    }
}
