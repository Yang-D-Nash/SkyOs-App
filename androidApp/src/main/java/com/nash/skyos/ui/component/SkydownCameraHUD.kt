package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.background
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.nash.skyos.ui.theme.SkydownSectionEyebrowTextStyle

/** Same geometry as Swift `SkydownCameraHUDTokens`. */
object SkydownCameraHUDTokens {
    const val inset = 16f
    const val topOffset = 72f
    const val frameFraction = 0.30f
    const val cornerArm = 22f
    const val cornerRadius = 10f
    const val format = "4K · S-LOG3"
}

/**
 * SKYDOWN Deep signature: a camera viewfinder over hero photographs.
 * Decorative only: no timer, no input, removed from accessibility semantics.
 */
@Composable
fun SkydownCameraHUD(modifier: Modifier = Modifier, showsFormat: Boolean = true) {
    BoxWithConstraints(modifier.fillMaxSize().clearAndSetSemantics {}) {
        val inset = SkydownCameraHUDTokens.inset.dp
        val top = SkydownCameraHUDTokens.topOffset.dp
        val frameHeight = maxHeight * SkydownCameraHUDTokens.frameFraction
        Box(
            Modifier.fillMaxSize().drawBehind {
                val l = inset.toPx()
                val t = top.toPx()
                val r = size.width - l
                val b = t + frameHeight.toPx()
                val arm = SkydownCameraHUDTokens.cornerArm.dp.toPx()
                val stroke = 1.5.dp.toPx()
                val rad = SkydownCameraHUDTokens.cornerRadius.dp.toPx()
                val c = Color.White.copy(alpha = 0.85f)
                listOf(Triple(l, t, 1f to 1f), Triple(r, t, -1f to 1f), Triple(l, b, 1f to -1f), Triple(r, b, -1f to -1f))
                    .forEach { (x, y, d) ->
                        val path = Path().apply {
                            moveTo(x, y + d.second * arm)
                            lineTo(x, y + d.second * rad)
                            quadraticTo(x, y, x + d.first * rad, y)
                            lineTo(x + d.first * arm, y)
                        }
                        drawPath(path, c, style = Stroke(width = stroke, cap = StrokeCap.Round, join = StrokeJoin.Round))
                    }
            },
        )
        Row(
            Modifier.align(Alignment.TopEnd).offset(x = -(inset + 12.dp), y = top + 12.dp),
            horizontalArrangement = Arrangement.spacedBy(6.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Box(Modifier.size(8.dp).background(Color(0xFFE0302B), CircleShape))
            Text("REC", style = SkydownSectionEyebrowTextStyle, color = Color.White)
        }
        if (showsFormat) Text(
            SkydownCameraHUDTokens.format,
            style = SkydownSectionEyebrowTextStyle,
            letterSpacing = 2.sp,
            color = Color.White.copy(alpha = 0.8f),
            modifier = Modifier.offset(x = inset + 12.dp, y = top + frameHeight - 28.dp),
        )
    }
}
