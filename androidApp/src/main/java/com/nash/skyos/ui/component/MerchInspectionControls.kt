package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.widthIn
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ZoomIn
import androidx.compose.material.icons.filled.ZoomOut
import androidx.compose.material.icons.filled.RestartAlt
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.unit.dp
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.style.TextAlign
import com.nash.skyos.R
import kotlin.math.roundToInt

@Composable
internal fun MerchInspectionControls(scale: Float, ready: Boolean, onZoomOut: () -> Unit, onZoomIn: () -> Unit, onReset: () -> Unit) {
    val zoomLabel = stringResource(R.string.shop_image_zoom_level)
    Row(horizontalArrangement = Arrangement.spacedBy(12.dp), verticalAlignment = Alignment.CenterVertically) {
        IconButton(onClick = onZoomOut, enabled = ready && scale > 1.01f) {
            Icon(Icons.Default.ZoomOut, stringResource(R.string.shop_image_zoom_out), tint = Color.White.copy(alpha = if (ready && scale > 1.01f) 1f else 0.35f))
        }
        Text("${(scale * 100).roundToInt()}%", style = MaterialTheme.typography.bodyMedium, color = Color.White,
            fontFamily = FontFamily.Monospace, textAlign = TextAlign.Center,
            modifier = Modifier.widthIn(min = 56.dp).semantics { contentDescription = zoomLabel; stateDescription = "${(scale * 100).roundToInt()}%" })
        IconButton(onClick = onZoomIn, enabled = ready && scale < 3.99f) {
            Icon(Icons.Default.ZoomIn, stringResource(R.string.shop_image_zoom_in), tint = Color.White.copy(alpha = if (ready && scale < 3.99f) 1f else 0.35f))
        }
        IconButton(onClick = onReset, enabled = ready && scale > 1.01f) {
            Icon(Icons.Default.RestartAlt, stringResource(R.string.shop_image_reset), tint = Color.White.copy(alpha = if (ready && scale > 1.01f) 1f else 0.35f))
        }
    }
}
