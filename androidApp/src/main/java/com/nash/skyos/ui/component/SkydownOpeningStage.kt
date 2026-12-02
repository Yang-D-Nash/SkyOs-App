package com.nash.skyos.ui.component

import androidx.compose.foundation.Image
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
import androidx.compose.runtime.Composable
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
    Box(Modifier.fillMaxWidth().heightIn(min = (if (large) SkydownCinemaTokens.openingAccessibleMinHeight
        else SkydownCinemaTokens.openingMinHeight).dp)) {
        if (large) {
            SkydownWorldPhoto(imageRes = R.drawable.skydown_street_arrival,
                modifier = Modifier.fillMaxWidth().height(SkydownCinemaTokens.worldPhotoAccessibleHeight.dp)
                    .align(Alignment.TopCenter).skydownCinematicArrival())
        } else {
            // SKYDOWN Deep: no photo behind the mark, only a soft cloud light around it.
            val glow = MaterialTheme.colorScheme.primary.copy(alpha = if (MaterialTheme.colorScheme.skydownIsDarkPalette()) 0.28f else 0.16f)
            // The light fades out well inside its box, so no edge of the box is ever visible.
            Box(Modifier.size((SkydownCinemaTokens.openingMarkWidth * 1.6f).dp, (SkydownCinemaTokens.openingMarkHeight * 1.6f).dp)
                .align(Alignment.TopCenter)
                .offset(y = (SkydownCinemaTokens.worldStagePadding - SkydownCinemaTokens.openingMarkHeight * 0.3f).dp)
                .drawBehind { drawRect(Brush.radialGradient(listOf(glow, Color.Transparent), radius = size.minDimension / 2f * 0.94f)) })
        }
        Column(Modifier.fillMaxWidth().padding(SkydownCinemaTokens.worldStagePadding.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(SkydownCinemaTokens.worldStageSpacing.dp)) {
            // SKYDOWN Deep: the skyline mark rises as the hero of the arrival (finite, reduced-motion aware).
            Image(painterResource(R.drawable.skydown_brand_logo), contentDescription = null,
                contentScale = ContentScale.Fit, modifier = Modifier.align(Alignment.CenterHorizontally).size(
                    width = (if (large) SkydownCinemaTokens.worldLogoWidth else SkydownCinemaTokens.openingMarkWidth).dp,
                    height = (if (large) SkydownCinemaTokens.worldLogoHeight else SkydownCinemaTokens.openingMarkHeight).dp)
                    .skydownCinematicArrival())
            Spacer(Modifier.height((if (large) SkydownCinemaTokens.openingAccessibleImageRoom else 8f).dp))
            Box(Modifier.width((SkydownCinemaTokens.openingMarkWidth * 0.6f).dp)) { SkydownCinemaHorizon() }
            // SKYDOWN Deep: a camera-slate tagline under the mark; an optional statement below it.
            Text(title.uppercase(), style = SkydownHeroEyebrowTextStyle, letterSpacing = 3.2.sp,
                color = MaterialTheme.colorScheme.onSurfaceVariant, textAlign = TextAlign.Center,
                modifier = Modifier.semantics { heading() })
            if (message.isNotEmpty()) {
                Text(message, style = SkydownSectionTitleTextStyle.copy(fontSize = SkydownCinemaTokens.editorialTitleSize.sp, lineHeight = 52.sp),
                    color = MaterialTheme.colorScheme.onSurface, textAlign = TextAlign.Center)
            }
            Spacer(Modifier.height((if (large) 0f else SkydownCinemaTokens.openingImageRoom / 4f).dp))
        }
    }
}
