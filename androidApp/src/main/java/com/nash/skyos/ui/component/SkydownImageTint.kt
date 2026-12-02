package com.nash.skyos.ui.component

import android.graphics.Bitmap
import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.snap
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import coil3.SingletonImageLoader
import coil3.request.ImageRequest
import coil3.request.SuccessResult
import coil3.request.allowHardware
import coil3.toBitmap
import com.nash.skyos.ui.theme.skydownIsDarkPalette
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

/**
 * Dominant tone of a remote photograph, used to colour a page like the image it shows.
 * Decorative only: a failed or slow download leaves the world colours in place.
 */
@Composable
fun rememberSkydownImageTint(imageUrl: String?): Color? {
    val context = LocalContext.current
    val url = imageUrl?.trim()?.takeIf { it.isNotEmpty() }
    var tint by remember(url) { mutableStateOf(url?.let(SkydownImageTintCache::get)) }
    LaunchedEffect(url) {
        if (url == null || tint != null) return@LaunchedEffect
        val request = ImageRequest.Builder(context).data(url).size(48).allowHardware(false).build()
        val bitmap = (SingletonImageLoader.get(context).execute(request) as? SuccessResult)
            ?.image?.toBitmap() ?: return@LaunchedEffect
        val average = withContext(Dispatchers.Default) { bitmap.averageColor() }
        SkydownImageTintCache.put(url, average)
        tint = average
    }
    return tint
}

/** Page wash in the photograph's tone. Dark palettes cap brightness so light text keeps contrast. */
@Composable
fun SkydownImageTintWash(tint: Color?, modifier: Modifier = Modifier) {
    val dark = MaterialTheme.colorScheme.skydownIsDarkPalette()
    val reduceMotion = rememberSkydownReduceMotion()
    val target = tint?.let { if (dark) it.cappedForDarkReading() else it } ?: Color.Transparent
    val color by animateColorAsState(target, if (reduceMotion) snap() else tween(600), label = "imageTint")
    val strength = if (tint == null) 0f else if (dark) 0.55f else 0.24f
    Box(
        modifier.background(
            Brush.verticalGradient(
                0f to color.copy(alpha = strength),
                0.5f to color.copy(alpha = strength * 0.45f),
                1f to Color.Transparent,
            ),
        ),
    )
}

private object SkydownImageTintCache {
    private val values = HashMap<String, Color>()
    @Synchronized fun get(url: String): Color? = values[url]
    @Synchronized fun put(url: String, color: Color) { values[url] = color }
}

private fun Bitmap.averageColor(): Color {
    val pixel = Bitmap.createScaledBitmap(this, 1, 1, true).getPixel(0, 0)
    return Color(pixel).copy(alpha = 1f)
}

private fun Color.cappedForDarkReading(): Color {
    val peak = maxOf(red, green, blue, 0.001f)
    val scale = minOf(1f, 0.45f / peak)
    return Color(red * scale, green * scale, blue * scale)
}
