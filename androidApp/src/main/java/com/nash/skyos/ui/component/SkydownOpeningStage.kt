package com.nash.skyos.ui.component

import androidx.compose.foundation.Image
import androidx.compose.animation.core.*
import androidx.compose.runtime.*
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.offset
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.foundation.background
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import com.nash.skyos.ui.theme.skydownIsDarkPalette
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.ui.Modifier
import androidx.compose.ui.Alignment
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.nash.skyos.R
import com.nash.skyos.ui.theme.SkydownSectionTitleTextStyle
import com.nash.skyos.ui.theme.SkydownHeroEyebrowTextStyle

/** One local opening shot; no loading, autoplay, parallax loop or delayed controls. */
@Composable
fun SkydownOpeningStage(title: String, message: String) {
    val large = LocalDensity.current.fontScale >= 1.5f
    // Kino-Titel: light-edge reveal, camera settle, hairline, then tagline. One finite progress, Reduce Motion aware.
    val reduceMotion = rememberSkydownReduceMotion()
    var started by remember { mutableStateOf(false) }
    LaunchedEffect(Unit) { started = true }
    val progress by animateFloatAsState(if (started || reduceMotion) 1f else 0f,
        if (reduceMotion) snap() else tween(SkydownTitleRevealTokens.durationMillis, easing = LinearEasing),
        label = "openingTitle")
    val risePx = with(LocalDensity.current) { 6.dp.toPx() }
    Box(Modifier.fillMaxWidth().heightIn(min = (if (large) SkydownCinemaTokens.openingAccessibleMinHeight
        else SkydownCinemaTokens.openingMinHeight).dp)) {
        if (large) {
            SkydownWorldPhoto(imageRes = R.drawable.skydown_street_arrival,
                modifier = Modifier.fillMaxWidth().height(SkydownCinemaTokens.worldPhotoAccessibleHeight.dp)
                    .align(Alignment.TopCenter).skydownCinematicArrival())
        } else {
            // SKYDOWN Deep: no photo behind the mark, only one quiet deep light around it.
            SkydownOpeningAtmosphere(1f, Modifier.align(Alignment.TopCenter)
                .offset(y = (SkydownCinemaTokens.worldStagePadding - SkydownCinemaTokens.openingMarkHeight * 0.18f).dp)
                .skydownPhaseFade({ progress }, 0.10f, 0.70f))
        }
        Column(Modifier.fillMaxWidth().padding(SkydownCinemaTokens.worldStagePadding.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(SkydownCinemaTokens.worldStageSpacing.dp)) {
            // Kino-Titel: the skyline mark is revealed by a travelling light edge (finite, reduced-motion aware).
            Image(painterResource(R.drawable.skydown_brand_logo), contentDescription = null,
                contentScale = ContentScale.Fit, modifier = Modifier.align(Alignment.CenterHorizontally).size(
                    width = (if (large) SkydownCinemaTokens.worldLogoWidth else SkydownCinemaTokens.openingMarkWidth).dp,
                    height = (if (large) SkydownCinemaTokens.worldLogoHeight else SkydownCinemaTokens.openingMarkHeight).dp)
                    .skydownTitleReveal { if (large) 1f else progress }
                    .skydownCinematicArrival())
            Spacer(Modifier.height((if (large) SkydownCinemaTokens.openingAccessibleImageRoom else 4f).dp))
            Box(Modifier.width((SkydownCinemaTokens.openingMarkWidth * 0.5f).dp)
                .skydownPhaseFade({ progress }, 0.50f, 0.78f)) { SkydownCinemaHorizon(centered = true) }
            // The slate tagline arrives last, like the credit under a film title.
            Text(title.uppercase(), style = SkydownHeroEyebrowTextStyle, letterSpacing = 3.6.sp,
                color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.86f), textAlign = TextAlign.Center,
                modifier = Modifier.semantics { heading() }.skydownPhaseFade({ progress }, 0.62f, 0.92f, risePx))
            if (message.isNotEmpty()) {
                Text(message, style = SkydownSectionTitleTextStyle.copy(fontSize = SkydownCinemaTokens.editorialTitleSize.sp, lineHeight = 52.sp),
                    color = MaterialTheme.colorScheme.onSurface, textAlign = TextAlign.Center,
                    modifier = Modifier.skydownPhaseFade({ progress }, 0.70f, 1f, risePx))
            }
            Spacer(Modifier.height((if (large) 0f else SkydownCinemaTokens.openingImageRoom / 4f).dp))
        }
    }
}
