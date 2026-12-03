package com.nash.skyos.ui.theme

import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.material3.ExperimentalMaterial3ExpressiveApi
import androidx.compose.material3.MaterialExpressiveTheme
import androidx.compose.material3.MotionScheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import com.nash.skyos.ui.component.ProvideSkydownMotionPolicy
import com.nash.skyos.ui.component.rememberSkydownReduceMotion

private val LightColors = lightColorScheme(
    primary = SkyLight,
    primaryContainer = SkyLightContainer,
    onPrimary = TextDark,
    onPrimaryContainer = TextLight,
    secondary = MysticLight,
    secondaryContainer = MysticLightContainer,
    onSecondary = TextDark,
    onSecondaryContainer = TextLight,
    tertiary = AuroraLight,
    tertiaryContainer = AuroraLightContainer,
    onTertiary = TextDark,
    onTertiaryContainer = TextLight,
    background = BackgroundLight,
    surface = SurfaceLight,
    surfaceVariant = SurfaceVariantLight,
    outline = OutlineLight,
    outlineVariant = OutlineLight.copy(alpha = 0.72f),
    error = ErrorLight,
    errorContainer = ErrorLightContainer,
    onError = Color.White,
    onErrorContainer = TextLight,
    onBackground = TextLight,
    onSurface = TextLight,
    onSurfaceVariant = TextMutedLight,
    inverseSurface = BackgroundDark,
    inverseOnSurface = TextDark,
    scrim = BackgroundDark.copy(alpha = 0.58f),
)

private val DarkColors = darkColorScheme(
    primary = SkyDark,
    primaryContainer = SkyDarkContainer,
    onPrimary = BackgroundDark,
    onPrimaryContainer = TextDark,
    secondary = MysticDark,
    secondaryContainer = MysticDarkContainer,
    onSecondary = BackgroundDark,
    onSecondaryContainer = TextDark,
    tertiary = AuroraDark,
    tertiaryContainer = AuroraDarkContainer,
    onTertiary = BackgroundDark,
    onTertiaryContainer = TextDark,
    background = BackgroundDark,
    surface = SurfaceDark,
    surfaceVariant = SurfaceVariantDark,
    outline = OutlineDark,
    outlineVariant = OutlineDark.copy(alpha = 0.76f),
    error = ErrorDark,
    errorContainer = ErrorDarkContainer,
    onError = BackgroundDark,
    onErrorContainer = TextDark,
    onBackground = TextDark,
    onSurface = TextDark,
    onSurfaceVariant = TextMutedDark,
    inverseSurface = SurfaceLight,
    inverseOnSurface = TextLight,
    scrim = Color.Black.copy(alpha = 0.74f),
)

@OptIn(ExperimentalMaterial3ExpressiveApi::class)
@Composable
fun SkydownTheme(
    darkTheme: Boolean = isSystemInDarkTheme(),
    dynamicColor: Boolean = false,
    content: @Composable () -> Unit,
) {
    val colors = when {
        dynamicColor && darkTheme -> DarkColors
        dynamicColor && !darkTheme -> LightColors
        darkTheme -> DarkColors
        else -> LightColors
    }

    ProvideSkydownMotionPolicy {
        // SKYDOWN Deep × Material 3 Expressive (Owner 03.12.2026): alle M3-Bausteine federn (Expressive-Motion).
        // Reduce Motion → Standard-Motion ohne Überschwingen (iOS: Liquid Glass + Reduce-Motion-Gates).
        val reduceMotion = rememberSkydownReduceMotion()
        MaterialExpressiveTheme(
            colorScheme = colors,
            motionScheme = if (reduceMotion) MotionScheme.standard() else MotionScheme.expressive(),
            typography = Typography,
            shapes = SkydownShapes,
            content = content,
        )
    }
}
