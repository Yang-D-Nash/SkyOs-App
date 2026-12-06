package com.nash.skyos.ui.component

import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.snap
import androidx.compose.animation.core.spring
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.size
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

/** Presentation-only quota math: no invented progress when unlimited or the limit is unknown. */
object AiUsageQuota {
    fun remainingFraction(remaining: Int, limit: Int, unit: String): Float? =
        if (unit == "unlimited" || limit <= 0) null else (remaining.toFloat() / limit.toFloat()).coerceIn(0f, 1f)

    /** Whole percent, rounded down so "100 %" only shows when nothing is used. */
    fun remainingPercent(remaining: Int, limit: Int, unit: String): Int? =
        remainingFraction(remaining, limit, unit)?.let { (it * 100f).toInt() }
}

/** Remaining quota as a ring: full = everything left. Colour shifts with the server warning level. */
@Composable
fun AiUsageRing(fraction: Float, warningLevel: String, size: Dp = 18.dp, strokeWidth: Dp = 3.dp,
    showsPercent: Boolean = false, modifier: Modifier = Modifier) {
    val scheme = MaterialTheme.colorScheme
    val reduceMotion = rememberSkydownReduceMotion()
    val animated by animateFloatAsState(fraction, if (reduceMotion) snap() else spring(dampingRatio = 0.85f, stiffness = 120f),
        label = "aiUsageRing")
    val tint = when (warningLevel) {
        "critical" -> scheme.error
        "high" -> scheme.tertiary
        else -> scheme.primary
    }
    val track = scheme.onSurfaceVariant.copy(alpha = 0.18f)
    Box(modifier.size(size).clearAndSetSemantics {}, contentAlignment = Alignment.Center) {
        Canvas(Modifier.size(size)) {
            val stroke = strokeWidth.toPx()
            val inset = stroke / 2
            val arcSize = androidx.compose.ui.geometry.Size(this.size.width - stroke, this.size.height - stroke)
            val topLeft = androidx.compose.ui.geometry.Offset(inset, inset)
            drawArc(track, 0f, 360f, false, topLeft, arcSize, style = Stroke(stroke))
            drawArc(tint, -90f, 360f * animated, false, topLeft, arcSize, style = Stroke(stroke, cap = StrokeCap.Round))
        }
        if (showsPercent) Text("${(fraction * 100f).toInt()} %", maxLines = 1,
            style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold, fontSize = (size.value * 0.22f).sp),
            color = scheme.onSurface)
    }
}
