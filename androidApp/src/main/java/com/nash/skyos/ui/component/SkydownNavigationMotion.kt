package com.nash.skyos.ui.component

import androidx.compose.animation.AnimatedContentTransitionScope
import androidx.compose.animation.EnterTransition
import androidx.compose.animation.ExitTransition
import androidx.compose.animation.core.LinearOutSlowInEasing
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.navigation.NavBackStackEntry
import androidx.compose.animation.core.VisibilityThreshold
import com.nash.skyos.ui.model.SkydownNavigationMotionPlan
import com.nash.skyos.ui.model.skydownNavigationMotionPlan

internal fun AnimatedContentTransitionScope<NavBackStackEntry>.skydownEnterTransition(
    reduceMotion: Boolean, popping: Boolean = false,
): EnterTransition = when (val plan = skydownNavigationMotionPlan(initialState.destination.route, targetState.destination.route, popping, reduceMotion)) {
    SkydownNavigationMotionPlan.Immediate -> EnterTransition.None
    SkydownNavigationMotionPlan.PrimaryNext, SkydownNavigationMotionPlan.PrimaryPrevious ->
        fadeIn(tween(220, SkydownMotionTokens.navFadeLeadMillis, LinearOutSlowInEasing)) + slideIntoContainer(
            towards = if (plan == SkydownNavigationMotionPlan.PrimaryNext) AnimatedContentTransitionScope.SlideDirection.Left
                else AnimatedContentTransitionScope.SlideDirection.Right,
            animationSpec = skydownSpatialSpring(SkydownMotionTokens.primaryEnterDurationMillis),
            initialOffset = { (it * 0.038f).toInt() },
        )
    SkydownNavigationMotionPlan.PresentSurface -> fadeIn(tween(210, 16, LinearOutSlowInEasing)) + slideIntoContainer(
        towards = AnimatedContentTransitionScope.SlideDirection.Up,
        animationSpec = skydownSpatialSpring(SkydownMotionTokens.overlayEnterDurationMillis),
        initialOffset = { (it * 0.055f).toInt() },
    )
    SkydownNavigationMotionPlan.DismissSurface, SkydownNavigationMotionPlan.Fade -> fadeIn(tween(200, 12, LinearOutSlowInEasing))
}

internal fun AnimatedContentTransitionScope<NavBackStackEntry>.skydownExitTransition(
    reduceMotion: Boolean, popping: Boolean = false,
): ExitTransition = when (val plan = skydownNavigationMotionPlan(initialState.destination.route, targetState.destination.route, popping, reduceMotion)) {
    SkydownNavigationMotionPlan.Immediate -> ExitTransition.None
    SkydownNavigationMotionPlan.PrimaryNext, SkydownNavigationMotionPlan.PrimaryPrevious ->
        fadeOut(tween(170, easing = SkydownExitEasing)) + slideOutOfContainer(
            towards = if (plan == SkydownNavigationMotionPlan.PrimaryNext) AnimatedContentTransitionScope.SlideDirection.Left
                else AnimatedContentTransitionScope.SlideDirection.Right,
            animationSpec = skydownSpatialSpring(SkydownMotionTokens.primaryExitDurationMillis),
            targetOffset = { (it * 0.026f).toInt() },
        )
    SkydownNavigationMotionPlan.PresentSurface -> fadeOut(tween(150, easing = SkydownExitEasing))
    SkydownNavigationMotionPlan.DismissSurface -> fadeOut(tween(165, easing = SkydownExitEasing)) + slideOutOfContainer(
        towards = AnimatedContentTransitionScope.SlideDirection.Down,
        animationSpec = skydownSpatialSpring(SkydownMotionTokens.overlayExitDurationMillis),
        targetOffset = { (it * 0.05f).toInt() },
    )
    SkydownNavigationMotionPlan.Fade -> fadeOut(tween(140, easing = SkydownExitEasing))
}

/**
 * Räumliche Bewegung (Position) als kritisch gedämpfte Feder – Material 3 Expressive „spatial“, iOS `.smooth`.
 * Eine Zurück-Geste mitten im Übergang übernimmt den Schwung statt zu springen; Blenden bleiben kurze Kurven.
 */
private fun skydownSpatialSpring(responseMillis: Int) = androidx.compose.animation.core.spring(
    dampingRatio = androidx.compose.animation.core.Spring.DampingRatioNoBouncy,
    stiffness = skydownStiffness(responseMillis),
    visibilityThreshold = androidx.compose.ui.unit.IntOffset.VisibilityThreshold,
)
