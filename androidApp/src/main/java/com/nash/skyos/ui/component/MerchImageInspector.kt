package com.nash.skyos.ui.component

import androidx.compose.foundation.gestures.detectTapGestures
import androidx.compose.foundation.gestures.rememberTransformableState
import androidx.compose.foundation.gestures.transformable
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clipToBounds
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.onSizeChanged
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.IntSize
import androidx.compose.ui.unit.dp
import com.nash.skyos.R

/** Image-only inspection. Content and downloads stay with the caller's existing image loader. */
@Composable
fun MerchImageInspector(imageKey: String?, isActive: Boolean, ready: Boolean = true, content: @Composable (Modifier) -> Unit) {
    var scale by remember(imageKey) { mutableFloatStateOf(1f) }
    var offset by remember(imageKey) { mutableStateOf(Offset.Zero) }
    var viewport by remember(imageKey) { mutableStateOf(IntSize.Zero) }
    fun bounded(candidate: Offset, zoom: Float): Offset {
        val maxX = viewport.width * (zoom - 1f) / 2f
        val maxY = viewport.height * (zoom - 1f) / 2f
        return Offset(candidate.x.coerceIn(-maxX, maxX), candidate.y.coerceIn(-maxY, maxY))
    }
    fun zoomTo(next: Float, focus: Offset = Offset(viewport.width / 2f, viewport.height / 2f)) {
        val newScale = next.coerceIn(1f, 4f)
        val center = Offset(viewport.width / 2f, viewport.height / 2f)
        offset = if (newScale == 1f) Offset.Zero else bounded((offset + center - focus) * (newScale / scale) - center + focus, newScale)
        scale = newScale
    }
    LaunchedEffect(imageKey, isActive) { scale = 1f; offset = Offset.Zero }
    // Zoom folgt dem Pinch-Mittelpunkt (wie Fotos/iOS), nicht der Bildmitte.
    val transforms = rememberTransformableState { centroid, zoom, pan, _ ->
        val next = (scale * zoom).coerceIn(1f, 4f)
        val center = Offset(viewport.width / 2f, viewport.height / 2f)
        offset = if (next == 1f) Offset.Zero
            else bounded((offset + center - centroid) * (next / scale) - center + centroid + pan, next)
        scale = next
    }
    Column(Modifier.fillMaxSize()) {
        Box(Modifier.weight(1f).fillMaxWidth().clipToBounds()
            .onSizeChanged { size -> if (viewport != size) { viewport = size; scale = 1f; offset = Offset.Zero } }
            // At 1x a horizontal swipe belongs to the existing gallery pager.
            .transformable(state = transforms, canPan = { scale > 1.01f }, enabled = ready)
            .pointerInput(imageKey, ready) {
                detectTapGestures(onDoubleTap = { point -> if (ready) zoomTo(if (scale > 1.01f) 1f else 2.5f, point) })
            }, contentAlignment = Alignment.Center) {
            content(Modifier.fillMaxSize().graphicsLayer {
                scaleX = scale; scaleY = scale; translationX = offset.x; translationY = offset.y
            })
        }
        Column(Modifier.fillMaxWidth().padding(horizontal = 20.dp, vertical = 8.dp),
            horizontalAlignment = Alignment.CenterHorizontally) {
            MerchInspectionControls(scale, ready, onZoomOut = { zoomTo(scale / 1.5f) },
                onZoomIn = { zoomTo(scale * 1.5f) }, onReset = { zoomTo(1f) })
            Text(stringResource(R.string.shop_image_zoom_hint), style = MaterialTheme.typography.bodySmall,
                color = Color.White.copy(alpha = 0.75f), textAlign = TextAlign.Center)
        }
    }
}
