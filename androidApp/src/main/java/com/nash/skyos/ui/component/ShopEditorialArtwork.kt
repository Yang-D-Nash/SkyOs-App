package com.nash.skyos.ui.component

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Checkroom
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.unit.dp
import coil3.compose.SubcomposeAsyncImage
import com.nash.skyos.ui.theme.skydownSecondaryBackground
import com.nash.skyos.ui.theme.skydownSecondaryText

/** Real catalog imagery, fitted rather than cropped. Fallback never invents a product. */
@Composable
fun ShopEditorialArtwork(urlString: String, modifier: Modifier = Modifier, blendsWithWorld: Boolean = false) {
    val scheme = MaterialTheme.colorScheme
    // Change the surrounding stage only; product pixels, prints and fit remain untouched.
    val artworkModifier = if (blendsWithWorld) modifier else modifier
        .clip(RoundedCornerShape(SkydownUiTokens.denseRadius))
        .background(scheme.skydownSecondaryBackground())
    Box(artworkModifier, contentAlignment = Alignment.Center) {
        val image = urlString.trim().takeIf { it.startsWith("https://", ignoreCase = true) || it.startsWith("http://", ignoreCase = true) }
        if (image == null) Icon(Icons.Default.Checkroom, null, tint = scheme.skydownSecondaryText())
        else SubcomposeAsyncImage(model = image, contentDescription = null, contentScale = ContentScale.Fit,
            modifier = Modifier.fillMaxSize().padding(8.dp),
            loading = { Icon(Icons.Default.Checkroom, null, tint = scheme.skydownSecondaryText()) },
            error = { Icon(Icons.Default.Checkroom, null, tint = scheme.skydownSecondaryText()) })
    }
}
