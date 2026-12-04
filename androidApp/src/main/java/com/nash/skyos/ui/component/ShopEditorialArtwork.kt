package com.nash.skyos.ui.component

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Checkroom
import androidx.compose.material.icons.filled.HourglassEmpty
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.layout.ContentScale
import coil3.compose.SubcomposeAsyncImage
import com.nash.skyos.ui.theme.skydownSecondaryBackground
import com.nash.skyos.ui.theme.skydownSecondaryText
import java.net.URI

/** Real catalog imagery, fitted rather than cropped. Fallback never invents a product. */
@Composable
fun ShopEditorialArtwork(urlString: String, modifier: Modifier = Modifier, blendsWithWorld: Boolean = false) {
    val scheme = MaterialTheme.colorScheme
    val reduceMotion = rememberSkydownReduceMotion()
    // Change the surrounding stage only; product pixels, prints and fit remain untouched.
    val artworkModifier = if (blendsWithWorld) modifier else modifier
        .clip(RoundedCornerShape(SkydownUiTokens.denseRadius))
        .background(scheme.skydownSecondaryBackground())
    Box(artworkModifier, contentAlignment = Alignment.Center) {
        val image = remember(urlString) { urlString.trim().takeIf { raw ->
            runCatching { val uri = URI(raw)
                uri.scheme?.lowercase() in listOf("https", "http") && !uri.host.isNullOrBlank()
            }.getOrDefault(false)
        } }
        if (image == null) Icon(Icons.Default.Checkroom, null, tint = scheme.skydownSecondaryText())
        else SubcomposeAsyncImage(model = image, contentDescription = null, contentScale = ContentScale.Fit,
            // Foto füllt die Fläche als ein abgerundeter Print – keine Bühne als zweiter Rahmen (wie iOS).
            modifier = Modifier.fillMaxSize().clip(RoundedCornerShape(SkydownUiTokens.denseRadius)),
            loading = { Box(Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
                if (reduceMotion) Icon(Icons.Default.HourglassEmpty, null, tint = scheme.skydownSecondaryText())
                else CircularProgressIndicator(Modifier.size(SkydownUiTokens.stateIconProgressSize),
                    color = scheme.skydownSecondaryText(), strokeWidth = SkydownUiTokens.progressStrokeWidth)
            } },
            error = { Box(Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
                Icon(Icons.Default.Checkroom, null, tint = scheme.skydownSecondaryText())
            } })
    }
}
