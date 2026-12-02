package com.nash.skyos.ui.component

import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.snap
import androidx.compose.foundation.background
import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.drawWithCache
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Rect
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.BlendMode
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.ImageShader
import androidx.compose.ui.graphics.ShaderBrush
import androidx.compose.ui.graphics.TileMode
import androidx.compose.ui.res.imageResource
import com.nash.skyos.R
import com.nash.skyos.ui.theme.skydownIsDarkPalette
import com.nash.skyos.ui.theme.skydownPrimaryBackground

@Composable
fun Modifier.skydownAtmosphereBackground(
    primaryColor: Color = MaterialTheme.colorScheme.primary,
    secondaryColor: Color = MaterialTheme.colorScheme.secondary,
    primaryAlpha: Float = 0.032f,
    secondaryAlpha: Float = 0.024f,
    /** Retained for source compatibility; each local room draws its own opaque base. */
    includeScreenGradient: Boolean = true,
    world: SkydownAtmosphereWorld = SkydownAtmosphereWorld.Home,
): Modifier {
    val colorScheme = MaterialTheme.colorScheme
    val isDark = colorScheme.skydownIsDarkPalette()
    val withBase = if (includeScreenGradient) {
        this.background(skydownScreenBrush(primaryColor, secondaryColor, primaryAlpha, secondaryAlpha))
    } else {
        this.background(colorScheme.skydownPrimaryBackground())
    }
    val reduceMotion = rememberSkydownReduceMotion()
    val floatSpec = if (reduceMotion) snap<Float>() else skydownTween<Float>(350)
    val colorSpec = if (reduceMotion) snap<Color>() else skydownTween<Color>(350)
    val palette = world.palette(isDark)
    val geometry = world.roomGeometry
    // These only animate finite world changes. Reads stay in drawing, not layout/composition.
    val top = animateColorAsState(palette.top, colorSpec, label = "room-top")
    val middle = animateColorAsState(palette.middle, colorSpec, label = "room-middle")
    val floor = animateColorAsState(palette.floor, colorSpec, label = "room-floor")
    val keyColor = animateColorAsState(palette.key, colorSpec, label = "room-key")
    val rimColor = animateColorAsState(palette.rim, colorSpec, label = "room-rim")
    val keyX = animateFloatAsState(geometry.keySource.x, floatSpec, label = "room-key-x")
    val keyY = animateFloatAsState(geometry.keySource.y, floatSpec, label = "room-key-y")
    val rimX = animateFloatAsState(geometry.rimSource.x, floatSpec, label = "room-rim-x")
    val rimY = animateFloatAsState(geometry.rimSource.y, floatSpec, label = "room-rim-y")
    val keySpread = animateFloatAsState(geometry.keySpread, floatSpec, label = "room-key-spread")
    val rimSpread = animateFloatAsState(geometry.rimSpread, floatSpec, label = "room-rim-spread")
    val horizon = animateFloatAsState(world.horizon, floatSpec, label = "room-horizon")
    val intensity = animateFloatAsState(world.lightIntensity, floatSpec, label = "room-intensity")
    val grain = ImageBitmap.imageResource(R.drawable.skydown_film_grain)
    return withBase.drawWithCache {
        val w = size.width
        val h = size.height
        // Paths are cached per room/size. No network, shader, blur or ambient frame loop.
        val architecture = world.lightArchitecture(size)
        val grainBrush = ShaderBrush(ImageShader(grain, TileMode.Repeated, TileMode.Repeated))
        val perspective = Path().apply {
            for (side in listOf(.04f, .96f)) {
                moveTo(w * side, h * .12f)
                lineTo(w * side, h * world.horizon)
                lineTo(w * if (side < .5f) -.32f else 1.32f, h)
            }
        }
        onDrawBehind {
            val key = Offset(w * keyX.value, h * keyY.value)
            val rim = Offset(w * rimX.value, h * rimY.value)
            val lightStrength = intensity.value
            drawRect(Brush.verticalGradient(
                0f to top.value, .40f to middle.value, 1f to floor.value,
                startY = 0f, endY = maxOf(h, 1f)))
            drawRect(Brush.radialGradient(
                listOf(keyColor.value.copy(alpha = (if (isDark)
                    SkydownAtmosphereLighting.darkKeyAlpha else SkydownAtmosphereLighting.lightKeyAlpha) * lightStrength), Color.Transparent),
                center = key, radius = maxOf(w * keySpread.value, 1f)))
            drawRect(Brush.radialGradient(
                listOf(rimColor.value.copy(alpha = (if (isDark)
                    SkydownAtmosphereLighting.darkRimAlpha else SkydownAtmosphereLighting.lightRimAlpha) * lightStrength), Color.Transparent),
                center = rim, radius = maxOf(w * rimSpread.value, 1f)))
            val architectureColor = if (world == SkydownAtmosphereWorld.Home || world == SkydownAtmosphereWorld.Shop)
                rimColor.value else keyColor.value
            drawPath(architecture, Brush.linearGradient(
                listOf(architectureColor.copy(alpha = (if (isDark)
                    SkydownAtmosphereLighting.darkArchitectureAlpha else SkydownAtmosphereLighting.lightArchitectureAlpha) * lightStrength), Color.Transparent),
                start = Offset(key.x, h * .12f), end = Offset(rim.x, h * .76f)))
            val horizonY = h * horizon.value
            drawPath(perspective, Brush.verticalGradient(listOf(Color.Transparent,
                rimColor.value.copy(alpha = (if (isDark) SkydownAtmosphereLighting.darkPerspectiveAlpha
                    else SkydownAtmosphereLighting.lightPerspectiveAlpha) * lightStrength), Color.Transparent),
                startY = h * .12f, endY = maxOf(h, 1f)), style = Stroke(width = density))
            val band = maxOf(h * SkydownAtmosphereLighting.horizonBandFraction, 1f)
            drawRect(Brush.verticalGradient(
                listOf(Color.Transparent, rimColor.value.copy(alpha = (if (isDark)
                    SkydownAtmosphereLighting.darkHorizonAlpha else SkydownAtmosphereLighting.lightHorizonAlpha) * lightStrength), Color.Transparent),
                startY = horizonY - band, endY = horizonY + band),
                topLeft = Offset(0f, horizonY - band), size = Size(w, band * 2))
            // Quiet negative foreground keeps long reading/form content away from the light pool.
            drawRect(Brush.verticalGradient(
                listOf(Color.Transparent, floor.value.copy(alpha = if (isDark)
                    SkydownAtmosphereLighting.darkForegroundAlpha else SkydownAtmosphereLighting.lightForegroundAlpha)),
                startY = horizonY, endY = maxOf(h, horizonY + 1f)))
            if (includeScreenGradient) {
                // Same optional readability veil as the native Swift backdrop.
                drawRect(Brush.verticalGradient(
                    listOf(Color.Black.copy(alpha = if (isDark) .10f else .02f),
                        Color.Black.copy(alpha = if (isDark) .02f else 0f),
                        Color.Black.copy(alpha = if (isDark) .10f else .035f)),
                    startY = 0f, endY = maxOf(h, 1f)))
            }
            // SKYDOWN Deep: static film grain, same texture and strength as the Swift backdrop.
            drawRect(grainBrush, alpha = if (isDark) .10f else .06f, blendMode = BlendMode.Overlay)
        }
    }
}

private fun SkydownAtmosphereWorld.lightArchitecture(size: Size): Path = Path().apply {
    val w = size.width
    val h = size.height
    when (this@lightArchitecture) {
        SkydownAtmosphereWorld.Home -> {
            moveTo(0f, h * .43f)
            cubicTo(w * .26f, h * .29f, w * .60f, h * .51f, w, h * .36f)
            lineTo(w, h * .64f)
            lineTo(0f, h * .64f)
        }
        SkydownAtmosphereWorld.Music -> {
            moveTo(w * .96f, 0f)
            lineTo(w * .67f, h * .18f)
            lineTo(w * .30f, h * .78f)
            lineTo(w * .88f, h * .62f)
        }
        SkydownAtmosphereWorld.Video -> {
            moveTo(w * .10f, h * .08f)
            lineTo(w, h * .26f)
            lineTo(w, h * .70f)
        }
        SkydownAtmosphereWorld.Shop -> {
            moveTo(w * .28f, h * .04f)
            lineTo(w * .68f, h * .04f)
            lineTo(w * .86f, h * .72f)
            lineTo(w * .12f, h * .72f)
        }
        SkydownAtmosphereWorld.Intelligence ->
            addOval(Rect(w * .34f, h * .03f, w * 1.24f, h * .79f))
        SkydownAtmosphereWorld.Administration -> {
            moveTo(w * .08f, 0f)
            lineTo(w * .74f, 0f)
            lineTo(w * .94f, h * .68f)
            lineTo(w * .24f, h * .68f)
        }
        SkydownAtmosphereWorld.Connection -> addOval(Rect(-w * .24f, h * .12f, w * .68f, h * .68f))
        SkydownAtmosphereWorld.Identity -> {
            moveTo(w * .66f, h * .06f)
            lineTo(w * .96f, h * .44f)
            lineTo(w * .66f, h * .82f)
            lineTo(w * .36f, h * .44f)
        }
    }
    close()
}
