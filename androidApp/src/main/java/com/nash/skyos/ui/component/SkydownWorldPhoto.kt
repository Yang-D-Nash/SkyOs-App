package com.nash.skyos.ui.component

import androidx.annotation.DrawableRes
import androidx.compose.foundation.Image
import androidx.compose.foundation.layout.Box
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.ui.BiasAlignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.drawWithCache
import androidx.compose.ui.graphics.BlendMode
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.CompositingStrategy
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.res.painterResource
import androidx.compose.material3.MaterialTheme
import coil3.compose.AsyncImage
import com.nash.skyos.ui.theme.skydownIsDarkPalette

/** Decorative photograph only: the screen's actual world remains visible around every edge. */
@Composable
fun SkydownWorldPhoto(
    modifier: Modifier = Modifier,
    backgroundImageUrl: String? = null,
    @DrawableRes imageRes: Int? = null,
    world: SkydownAtmosphereWorld = SkydownAtmosphereWorld.Home,
    artDirection: SkydownPhotoArtDirection = SkydownPhotoArtDirection.World,
) {
    val remoteImage = backgroundImageUrl?.trim()?.takeIf { it.isNotEmpty() }
    if (remoteImage == null && imageRes == null) return
    val fallback = imageRes?.let { painterResource(it) }
    var remoteReady by remember(remoteImage) { mutableStateOf(false) }
    val hasArtwork = fallback != null || remoteReady
    val worldKey = world.palette(MaterialTheme.colorScheme.skydownIsDarkPalette()).key
    val photoAlignment = BiasAlignment(
        horizontalBias = 0f,
        verticalBias = 2f * artDirection.verticalAnchor - 1f,
    )

    Box(
        modifier = modifier
            .graphicsLayer { compositingStrategy = CompositingStrategy.Offscreen }
            .drawWithCache {
                val verticalMask = Brush.verticalGradient(
                    0f to Color.Transparent,
                    SkydownCinemaTokens.photoTopFull to Color.White,
                    artDirection.fadeStart to Color.White,
                    artDirection.bottomClear to Color.Transparent,
                    1f to Color.Transparent,
                    endY = size.height,
                )
                val sideMask = Brush.horizontalGradient(
                    0f to Color.Transparent,
                    artDirection.sideFull to Color.White,
                    (1f - artDirection.sideFull) to Color.White,
                    1f to Color.Transparent,
                    endX = size.width,
                )
                val worldLight = Brush.verticalGradient(
                    colors = listOf(worldKey.copy(alpha = SkydownCinemaTokens.photoWorldLight), Color.Transparent),
                    endY = size.height,
                )
                onDrawWithContent {
                    drawContent()
                    if (hasArtwork) {
                        drawRect(Color.Black.copy(alpha = SkydownCinemaTokens.photoInk))
                        drawRect(worldLight)
                    }
                    // Photo and both washes dissolve together; foreground content is a sibling.
                    drawRect(verticalMask, blendMode = BlendMode.DstIn)
                    drawRect(sideMask, blendMode = BlendMode.DstIn)
                }
            },
    ) {
        if (remoteImage == null && fallback != null) {
            Image(
                painter = fallback,
                contentDescription = null,
                contentScale = ContentScale.Crop,
                alignment = photoAlignment,
                modifier = Modifier.matchParentSize(),
            )
        } else {
            AsyncImage(
                model = remoteImage,
                placeholder = fallback,
                error = fallback,
                onLoading = { remoteReady = false },
                onSuccess = { remoteReady = true },
                onError = { remoteReady = false },
                contentDescription = null,
                contentScale = ContentScale.Crop,
                alignment = photoAlignment,
                modifier = Modifier.matchParentSize(),
            )
        }
    }
}
