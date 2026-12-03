package com.nash.skyos.ui.component

import androidx.compose.ui.graphics.CompositingStrategy
import androidx.compose.animation.core.FiniteAnimationSpec
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.snap
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.Stable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawWithContent
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.BlendMode
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Shape
import androidx.compose.ui.composed
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.platform.LocalView
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.unit.dp
import com.nash.skyos.ui.theme.skydownAccentHighlight
import com.nash.skyos.ui.theme.skydownCardBackground
import com.nash.skyos.ui.theme.skydownCinematicShadow
import com.nash.skyos.ui.theme.skydownIsDarkPalette
import com.nash.skyos.ui.theme.skydownLuminanceLift

enum class SkydownPanelAppearance { Cinematic, Quiet }

@Composable
fun SkydownCard(
    modifier: Modifier = Modifier,
    contentPadding: PaddingValues = PaddingValues(SkydownUiTokens.cardPadding),
    appearance: SkydownPanelAppearance = SkydownPanelAppearance.Cinematic,
    content: @Composable ColumnScope.() -> Unit,
) {
    Column(
        modifier = modifier
            .fillMaxWidth()
            .skydownPanelSurface(
                appearance = appearance,
                cornerRadius = SkydownUiTokens.cardCornerRadius,
                shadowRadius = SkydownUiTokens.elevationPanel,
                shadowYOffset = SkydownUiTokens.panelShadowYOffset,
            )
            .padding(contentPadding),
        content = content,
    )
}

@Composable
fun Modifier.skydownPanelSurface(
    accent: Color? = null,
    cornerRadius: androidx.compose.ui.unit.Dp = SkydownUiTokens.cardCornerRadius,
    shadowRadius: androidx.compose.ui.unit.Dp = SkydownUiTokens.elevationPanel,
    shadowYOffset: androidx.compose.ui.unit.Dp = SkydownUiTokens.panelShadowYOffsetRelaxed,
    appearance: SkydownPanelAppearance = SkydownPanelAppearance.Cinematic,
): Modifier = composed {
    val colorScheme = MaterialTheme.colorScheme
    val isDarkPalette = colorScheme.skydownIsDarkPalette()
    val resolvedAccent = accent ?: colorScheme.primary
    val shape = RoundedCornerShape(cornerRadius)

    skydownScrollSettle().then(if (appearance == SkydownPanelAppearance.Quiet) {
        Modifier.background(colorScheme.skydownCardBackground().copy(alpha = 1f), shape)
            .background(
                Brush.verticalGradient(
                    0f to colorScheme.skydownLuminanceLift().copy(alpha = if (isDarkPalette) 0.05f else 0.18f),
                    0.5f to Color.Transparent,
                ),
                shape,
            )
            // Clean edge: a neutral hairline, not a brand-coloured outline (design 03.12.).
            .border(1.dp, colorScheme.onSurface.copy(alpha = if (isDarkPalette) 0.10f else 0.08f), shape)
            .clip(shape)
    } else Modifier.shadow(
        // One soft contact shadow (was two stacked shadows per card): calmer and cheaper while scrolling.
        elevation = minOf(shadowRadius, 10.dp),
        shape = shape,
        ambientColor = colorScheme.skydownCinematicShadow().copy(alpha = if (isDarkPalette) 0.22f else 0.06f),
        spotColor = colorScheme.skydownCinematicShadow().copy(alpha = if (isDarkPalette) 0.22f else 0.06f),
    )
        .clip(shape)
        .drawWithContent {
            val edgeLight = Brush.verticalGradient(
                colors = listOf(
                    colorScheme.skydownLuminanceLift().copy(alpha = if (isDarkPalette) 0.09f else 0.30f),
                    Color.Transparent,
                    colorScheme.skydownCinematicShadow().copy(alpha = if (isDarkPalette) 0.12f else 0.035f),
                ),
                endY = size.height,
            )
            // Dense content gets a solid reading plane, not a translucent colour band.
            drawRect(colorScheme.skydownCardBackground().copy(alpha = 1f))
            drawRect(edgeLight)
            drawContent()
        }
        .border(
            width = SkydownUiTokens.elevationHairline,
            // Neutral edge that catches a little top light; no brand colour in the outline (design 03.12.).
            brush = Brush.verticalGradient(
                colors = listOf(
                    colorScheme.onSurface.copy(alpha = if (isDarkPalette) 0.14f else 0.10f),
                    colorScheme.onSurface.copy(alpha = if (isDarkPalette) 0.06f else 0.05f),
                ),
            ),
            shape = shape,
        ))
}

@Composable
fun Modifier.skydownCapsuleSurface(
    accent: Color? = null,
    shape: Shape = RoundedCornerShape(SkydownUiTokens.fullCapsuleRadius),
): Modifier = composed {
    val colorScheme = MaterialTheme.colorScheme
    val isDarkPalette = colorScheme.skydownIsDarkPalette()
    val resolvedAccent = accent ?: colorScheme.primary

    shadow(
        elevation = SkydownUiTokens.elevationRaised,
        shape = shape,
        ambientColor = colorScheme.skydownCinematicShadow().copy(alpha = if (isDarkPalette) 0.13f else 0.075f),
        spotColor = colorScheme.skydownCinematicShadow().copy(alpha = if (isDarkPalette) 0.13f else 0.075f),
    )
        .clip(shape)
        .drawWithContent {
            val fillGradient = Brush.linearGradient(
                colors = listOf(
                    colorScheme.skydownLuminanceLift().copy(alpha = if (isDarkPalette) 0.14f else 0.32f),
                    colorScheme.skydownCardBackground().copy(alpha = if (isDarkPalette) 0.72f else 0.88f),
                    resolvedAccent.copy(alpha = if (isDarkPalette) 0.038f else 0.034f),
                    colorScheme.skydownAccentHighlight().copy(alpha = if (isDarkPalette) 0.028f else 0.024f),
                ),
                start = Offset.Zero,
                end = Offset(size.width, size.height),
            )
            val upperGlow = Brush.radialGradient(
                colors = listOf(
                    colorScheme.skydownLuminanceLift().copy(alpha = if (isDarkPalette) 0.06f else 0.14f),
                    Color.Transparent,
                ),
                center = Offset(size.width * 0.10f, size.height * 0.12f),
                radius = size.width * 0.84f,
            )
            val lowerGlow = Brush.radialGradient(
                colors = listOf(
                    resolvedAccent.copy(alpha = if (isDarkPalette) 0.04f else 0.05f),
                    Color.Transparent,
                ),
                center = Offset(size.width * 0.92f, size.height * 0.86f),
                radius = size.width * 0.90f,
            )

            drawRect(fillGradient)
            drawRect(upperGlow, blendMode = BlendMode.Screen)
            drawRect(lowerGlow)
            drawContent()
        }
        .border(
            width = SkydownUiTokens.elevationBrandBorder,
            brush = Brush.linearGradient(
                colors = listOf(
                    colorScheme.skydownLuminanceLift().copy(alpha = if (isDarkPalette) 0.12f else 0.22f),
                    resolvedAccent.copy(alpha = 0.10f),
                    resolvedAccent.copy(alpha = 0.055f),
                ),
            ),
            shape = shape,
        )
}

@Stable
fun Modifier.skydownPressable(
    interactionSource: MutableInteractionSource,
    pressedScale: Float = SkydownActionTokens.pressedScale,
    enabled: Boolean = true,
    // Visible press: the surface dims under the finger (was 0.985, read as "nothing happens").
    pressedAlpha: Float = 0.82f,
): Modifier = composed {
    val reduceMotion = rememberSkydownReduceMotion()
    val sourceIsPressed by interactionSource.collectIsPressedAsState()
    val isPressed = enabled && sourceIsPressed
    val view = LocalView.current
    var emittedPressHaptic by remember(interactionSource) { mutableStateOf(false) }
    // Lebendiges Loslassen: Drücken straff, Loslassen federt minimal über die Ruhelage zurück (wie iOS).
    val pressSpec: FiniteAnimationSpec<Float> = when {
        reduceMotion -> snap()
        isPressed -> skydownPressTween()
        else -> androidx.compose.animation.core.spring(
            dampingRatio = SkydownMotionTokens.releaseDampingRatio,
            stiffness = SkydownMotionTokens.releaseStiffness,
        )
    }
    val pressProgress by animateFloatAsState(
        targetValue = if (isPressed) 1f else 0f,
        animationSpec = pressSpec,
        label = "skydownPressProgress",
    )
    val travelPx = with(LocalDensity.current) { SkydownActionTokens.pressedTravel.toPx() }

    LaunchedEffect(isPressed) {
        if (isPressed && !emittedPressHaptic) {
            emittedPressHaptic = true
            view.performSkydownHaptic(SkydownHapticKind.Press)
        } else if (!isPressed) {
            emittedPressHaptic = false
        }
    }

    // Sichtbarer Druck-Zustand: nur wo die Fläche abdunkeln darf (Marken-CTAs mit pressedAlpha = 1 bleiben farbtreu).
    val dark = MaterialTheme.colorScheme.skydownIsDarkPalette()
    val light = if (pressedAlpha < 1f) {
        if (dark) Color.White.copy(alpha = SkydownActionTokens.pressedLightDark)
        else Color.Black.copy(alpha = SkydownActionTokens.pressedLightLight)
    } else Color.Transparent
    graphicsLayer {
        val scale = if (reduceMotion) 1f else 1f + (pressedScale.coerceIn(0.95f, 1f) - 1f) * pressProgress
        scaleX = scale
        scaleY = scale
        alpha = (1f + (pressedAlpha.coerceIn(0f, 1f) - 1f) * pressProgress).coerceIn(0f, 1f)
        translationY = if (reduceMotion) 0f else travelPx * pressProgress
        compositingStrategy = if (light.alpha > 0f && pressProgress > 0.01f) CompositingStrategy.Offscreen
            else CompositingStrategy.Auto
    }.drawWithContent {
        drawContent()
        val amount = pressProgress.coerceIn(0f, 1f)
        // SrcAtop: nur auf dem gezeichneten Inhalt, folgt jeder Form, keine eckige Fläche.
        if (amount > 0.01f && light.alpha > 0f) drawRect(light.copy(alpha = light.alpha * amount), blendMode = BlendMode.SrcAtop)
    }
}

@Stable
fun Modifier.skydownSheen(
    accent: Color = Color.White,
    alpha: Float = 0.16f,
): Modifier =
    drawWithContent {
        drawContent()

        val sheenWidth = size.width * 0.32f
        drawRect(
            brush = Brush.linearGradient(
                colors = listOf(
                    Color.Transparent,
                    Color.White.copy(alpha = alpha),
                    accent.copy(alpha = alpha * 0.72f),
                    Color.Transparent,
                ),
                start = Offset.Zero,
                end = Offset(sheenWidth, size.height),
            ),
            topLeft = Offset(
                x = size.width * 0.18f,
                y = -size.height * 0.2f,
            ),
            size = Size(sheenWidth, size.height * 1.4f),
            blendMode = BlendMode.Screen,
        )
    }
