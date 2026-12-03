package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.widthIn
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ZoomIn
import androidx.compose.material.icons.filled.ZoomOut
import androidx.compose.material.icons.filled.RestartAlt
import androidx.compose.material3.Icon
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
        SkydownScrimIconButton(Icons.Default.ZoomOut, stringResource(R.string.shop_image_zoom_out), onZoomOut, enabled = ready && scale > 1.01f)
        Text("${(scale * 100).roundToInt()}%", style = MaterialTheme.typography.bodyMedium, color = Color.White,
            fontFamily = FontFamily.Monospace, textAlign = TextAlign.Center,
            modifier = Modifier.widthIn(min = 56.dp).semantics { contentDescription = zoomLabel; stateDescription = "${(scale * 100).roundToInt()}%" })
        SkydownScrimIconButton(Icons.Default.ZoomIn, stringResource(R.string.shop_image_zoom_in), onZoomIn, enabled = ready && scale < 3.99f)
        SkydownScrimIconButton(Icons.Default.RestartAlt, stringResource(R.string.shop_image_reset), onReset, enabled = ready && scale > 1.01f)
    }
}
