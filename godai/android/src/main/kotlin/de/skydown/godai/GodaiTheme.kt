package de.skydown.godai

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.foundation.layout.size
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.drawscope.clipRect
import androidx.compose.ui.unit.dp

private val Ink = Color(0xFF0B0E13)
private val Paper = Color(0xFFF4F3EE)
private val Night = darkColorScheme(
    background = Ink, onBackground = Paper, surface = Ink, onSurface = Paper,
    primary = Color(0xFFE8BA72), onPrimary = Ink, onSurfaceVariant = Color(0xFFC0BDB6),
    surfaceVariant = Color(0xFF191D24), outlineVariant = Color(0xFF383B42),
)
private val Day = lightColorScheme(
    background = Paper, onBackground = Ink, surface = Paper, onSurface = Ink,
    primary = Color(0xFF865321), onPrimary = Color.White, onSurfaceVariant = Color(0xFF54565A),
    surfaceVariant = Color(0xFFEAE8E0), outlineVariant = Color(0xFFCBC8BF),
)

@Composable
internal fun GodaiTheme(content: @Composable () -> Unit) {
    MaterialTheme(colorScheme = if (isSystemInDarkTheme()) Night else Day, content = content)
}

/** Fixed orbital mark, no animation, gradients or off-device assets. */
@Composable
internal fun Eclipse(modifier: Modifier) {
    val brass = MaterialTheme.colorScheme.primary
    val sky = MaterialTheme.colorScheme.background
    Canvas(modifier) {
        val unit = size.minDimension / 100f
        val stroke = Stroke(width = 1.55f * unit, cap = StrokeCap.Round)
        fun horizon(y: Int, radius: Int) = drawLine(
            brass, Offset((50 - radius) * unit, y * unit), Offset((50 + radius) * unit, y * unit),
            stroke.width, cap = StrokeCap.Round,
        )
        drawCircle(brass, 37f * unit, style = stroke)
        clipRect(bottom = 52f * unit) {
            drawCircle(brass, 23f * unit, Offset(50f, 52f) * unit)
            drawCircle(sky, 17f * unit, Offset(56f, 52f) * unit)
        }
        horizon(58, 48)
        horizon(66, 17)
        horizon(73, 6)
        drawCircle(sky, 7f * unit, Offset(76.16f, 23.84f) * unit)
        drawCircle(brass, 4.5f * unit, Offset(76.16f, 23.84f) * unit)
    }
}

@Composable
internal fun LockMark() {
    val tint = MaterialTheme.colorScheme.primary
    Canvas(Modifier.size(16.dp)) {
        val u = size.width / 16f
        val stroke = Stroke(width = 1.4f * u, cap = StrokeCap.Round)
        drawArc(tint, 180f, 180f, false, Offset(5f, 5f) * u, Size(6f, 7f) * u, style = stroke)
        for (x in listOf(5f, 11f)) drawLine(tint, Offset(x, 5f) * u, Offset(x, 7f) * u, stroke.width)
        drawRoundRect(tint, Offset(3f, 7f) * u, Size(10f, 7f) * u,
            androidx.compose.ui.geometry.CornerRadius(1.5f * u), style = stroke)
        drawCircle(tint, u, Offset(8f, 10.5f) * u)
    }
}
