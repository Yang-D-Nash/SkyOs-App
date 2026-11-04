package com.nash.skyos.ui.component

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Image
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
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier
import androidx.compose.ui.Alignment
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.nash.skyos.R
import com.nash.skyos.ui.theme.SkydownSectionTitleTextStyle

/** One local opening shot; no loading, autoplay, parallax loop or delayed controls. */
@Composable
fun SkydownOpeningStage(title: String, message: String) {
    val large = LocalDensity.current.fontScale >= 1.5f
    val reduceMotion = rememberSkydownReduceMotion()
    val reveal = remember { Animatable(if (reduceMotion) 1f else 0f) }
    LaunchedEffect(reduceMotion) {
        if (reduceMotion) reveal.snapTo(1f) else reveal.animateTo(1f,
            tween(SkydownCinemaTokens.openingRevealMillis.toInt(), easing = CubicBezierEasing(0f, 0f, 0.58f, 1f)))
    }
    Box(Modifier.fillMaxWidth().heightIn(min = (if (large) SkydownCinemaTokens.openingAccessibleMinHeight
        else SkydownCinemaTokens.openingMinHeight).dp)
        .graphicsLayer { alpha = reveal.value }) {
        SkydownWorldPhoto(imageRes = R.drawable.skydown_street_arrival,
            modifier = Modifier.fillMaxWidth().height((if (large) SkydownCinemaTokens.worldPhotoAccessibleHeight
                else SkydownCinemaTokens.worldPhotoHeight).dp).align(Alignment.TopCenter))
        SkydownLottieAccent(SkydownLottieCue.Horizon, MaterialTheme.colorScheme.primary,
            Modifier.fillMaxWidth().padding(top = (SkydownCinemaTokens.worldStagePadding + (if (large)
                SkydownCinemaTokens.openingAccessibleImageRoom else SkydownCinemaTokens.openingImageRoom)).dp)
                .height(SkydownCinemaTokens.worldLogoHeight.dp).align(Alignment.TopCenter).alpha(0.65f))
        Column(Modifier.fillMaxWidth().padding(SkydownCinemaTokens.worldStagePadding.dp),
            verticalArrangement = Arrangement.spacedBy(SkydownCinemaTokens.worldStageSpacing.dp)) {
            Spacer(Modifier.height((if (large) SkydownCinemaTokens.openingAccessibleImageRoom
                else SkydownCinemaTokens.openingImageRoom).dp))
            Image(painterResource(R.drawable.skydown_brand_logo), contentDescription = null,
                contentScale = ContentScale.Fit, modifier = Modifier.size(
                    width = SkydownCinemaTokens.worldLogoWidth.dp, height = SkydownCinemaTokens.worldLogoHeight.dp))
            Text(title, style = SkydownSectionTitleTextStyle.copy(fontSize = SkydownCinemaTokens.editorialTitleSize.sp, lineHeight = 44.sp),
                color = MaterialTheme.colorScheme.onSurface, modifier = Modifier.semantics { heading() })
            Text(message, style = MaterialTheme.typography.bodyLarge, color = MaterialTheme.colorScheme.onSurfaceVariant)
        }
    }
}
