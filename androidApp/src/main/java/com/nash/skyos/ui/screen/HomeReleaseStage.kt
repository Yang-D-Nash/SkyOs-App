package com.nash.skyos.ui.screen

import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.snap
import androidx.compose.animation.core.spring
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.scaleIn
import androidx.compose.animation.scaleOut
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Pause
import androidx.compose.material.icons.filled.PlayArrow
import androidx.compose.material.icons.filled.Refresh
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.Font
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.nash.skyos.R
import com.nash.skyos.ui.component.rememberSkydownReduceMotion

/** Release-Bühne (Home), gleiche Werte wie iOS `HomeReleaseStageTokens`. */
internal object HomeReleaseStageTokens {
    val coverSize = 116.dp
    val titleSize = 28.sp
    val playSize = 52.dp
}

internal val HomeReleaseTitleStyle = TextStyle(
    fontFamily = FontFamily(Font(R.font.sky_bodoni_display_bold, FontWeight.Bold)),
    fontWeight = FontWeight.Bold, fontSize = HomeReleaseStageTokens.titleSize, lineHeight = 31.sp,
)

/** Runder Play-Knopf mit sichtbarem Zustand: Lichtring bei Wiedergabe, Symbolwechsel, Fortschritt beim Laden. */
@Composable
internal fun HomeReleasePlayCircle(playing: Boolean, loading: Boolean, failed: Boolean) {
    val scheme = MaterialTheme.colorScheme
    val reduceMotion = rememberSkydownReduceMotion()
    val ring by animateFloatAsState(if (playing) 1f else 0f,
        if (reduceMotion) snap() else spring(dampingRatio = 0.62f, stiffness = 305f), label = "releaseRing")
    Box(Modifier.size(HomeReleaseStageTokens.playSize), contentAlignment = Alignment.Center) {
        Box(Modifier.size(HomeReleaseStageTokens.playSize).graphicsLayer {
            val s = 1f + 0.18f * ring; scaleX = s; scaleY = s; alpha = ring
        }.border(6.dp, scheme.onSurface.copy(alpha = 0.35f), CircleShape))
        Box(Modifier.size(HomeReleaseStageTokens.playSize).background(scheme.onSurface, CircleShape),
            contentAlignment = Alignment.Center) {
            if (loading) {
                CircularProgressIndicator(Modifier.size(22.dp), color = scheme.background, strokeWidth = 2.dp)
            } else {
                AnimatedContent(targetState = when { failed -> 2; playing -> 1; else -> 0 },
                    transitionSpec = {
                        if (reduceMotion) fadeIn(snap()) togetherWith fadeOut(snap())
                        else (scaleIn(initialScale = 0.6f) + fadeIn()) togetherWith (scaleOut(targetScale = 0.6f) + fadeOut())
                    }, label = "releaseIcon") { state ->
                    Icon(when (state) { 2 -> Icons.Default.Refresh; 1 -> Icons.Default.Pause; else -> Icons.Default.PlayArrow },
                        contentDescription = null, tint = scheme.background, modifier = Modifier.size(24.dp))
                }
            }
        }
    }
}
