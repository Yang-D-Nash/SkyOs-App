package com.nash.skyos.ui.component

import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.EnterTransition
import androidx.compose.animation.ExitTransition
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.spring
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.scaleIn
import androidx.compose.animation.scaleOut
import androidx.compose.animation.togetherWith
import androidx.compose.material3.Icon
import androidx.compose.material3.LocalContentColor
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector

/**
 * Icon-Wechsel als Mikro-Moment (iOS `.contentTransition(.symbolEffect(.replace))`): das alte Symbol schrumpft
 * und blendet aus, das neue federt herein – z. B. Senden ↔ Stopp, Auf-/Zuklappen, Auswahl, Kopiert.
 * Gleiche Parameter wie `Icon`; Reduce Motion = sofortiger Tausch.
 */
@Composable
fun SkydownAnimatedIcon(
    imageVector: ImageVector,
    contentDescription: String?,
    modifier: Modifier = Modifier,
    tint: Color = LocalContentColor.current,
) {
    val reduceMotion = rememberSkydownReduceMotion()
    AnimatedContent(
        targetState = imageVector,
        modifier = modifier,
        contentAlignment = Alignment.Center,
        transitionSpec = {
            if (reduceMotion) {
                EnterTransition.None togetherWith ExitTransition.None
            } else {
                (fadeIn(spring(stiffness = Spring.StiffnessMediumLow)) +
                    scaleIn(spring(dampingRatio = 0.6f, stiffness = Spring.StiffnessMedium), initialScale = 0.5f)) togetherWith
                    (fadeOut(spring(stiffness = Spring.StiffnessHigh)) + scaleOut(spring(stiffness = Spring.StiffnessHigh), targetScale = 0.5f))
            }
        },
        label = "skydownAnimatedIcon",
    ) { icon ->
        Icon(icon, contentDescription, tint = tint)
    }
}
