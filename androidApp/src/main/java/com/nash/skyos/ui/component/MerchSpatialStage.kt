package com.nash.skyos.ui.component

import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.unit.dp

/** Presentation only: keep product pixels/colorways untouched, no ambient loop or new IO. */
@Composable
fun MerchSpatialStage(selection: Int, modifier: Modifier = Modifier) {
    val accent = MaterialTheme.colorScheme.primary
    val base = MaterialTheme.colorScheme.surfaceVariant
    val reduceMotion = rememberSkydownReduceMotion()
    val lightX by animateFloatAsState(if (selection % 2 == 0) 0.25f else 0.75f,
        animationSpec = tween(if (reduceMotion) 0 else 280), label = "product-stage-light")
    Canvas(modifier.fillMaxSize()) {
        drawRect(base)
        drawRect(Brush.radialGradient(listOf(accent.copy(alpha = 0.18f), Color.Transparent),
            center = Offset(size.width * lightX, size.height * 0.15f), radius = (size.width * 0.9f).coerceAtLeast(1f)))
        drawOval(Brush.radialGradient(listOf(Color.Black.copy(alpha = 0.28f), Color.Transparent),
            center = Offset(size.width / 2, size.height - 26.dp.toPx()), radius = (size.width * 0.31f).coerceAtLeast(1f)),
            topLeft = Offset(size.width * 0.19f, size.height - 44.dp.toPx()), size = Size(size.width * 0.62f, 36.dp.toPx()))
        drawOval(accent.copy(alpha = 0.14f), topLeft = Offset(size.width * 0.11f, size.height - 48.dp.toPx()),
            size = Size(size.width * 0.78f, 38.dp.toPx()), style = Stroke(1.dp.toPx()))
    }
}
