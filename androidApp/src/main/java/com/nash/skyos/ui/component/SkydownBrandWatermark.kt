package com.nash.skyos.ui.component

import androidx.compose.foundation.Image
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.wrapContentSize
import androidx.compose.foundation.layout.requiredWidth
import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.semantics.clearAndSetSemantics
import com.nash.skyos.R
import com.nash.skyos.ui.theme.skydownIsDarkPalette

/** Das SKYDOWN-Skyline-Logo als ruhiges Wasserzeichen (gleiche Werte wie iOS `SkydownBrandWatermark`). */
object SkydownBrandWatermarkTokens {
    const val darkOpacity = 0.07f
    const val lightOpacity = 0.05f
    const val widthFraction = 0.72f
    const val centerY = 0.5f
}

@Composable
fun SkydownBrandWatermark(modifier: Modifier = Modifier) {
    val dark = MaterialTheme.colorScheme.skydownIsDarkPalette()
    BoxWithConstraints(modifier.fillMaxSize().clearAndSetSemantics {}) {
        val width = maxWidth * SkydownBrandWatermarkTokens.widthFraction
        Image(
            painter = painterResource(R.drawable.skydown_brand_logo),
            contentDescription = null,
            contentScale = ContentScale.Fit,
            modifier = Modifier
                .align(Alignment.Center)
                .offset(y = maxHeight * (SkydownBrandWatermarkTokens.centerY - 0.5f))
                .wrapContentSize(unbounded = true)
                .requiredWidth(width)
                .alpha(if (dark) SkydownBrandWatermarkTokens.darkOpacity else SkydownBrandWatermarkTokens.lightOpacity),
        )
    }
}
