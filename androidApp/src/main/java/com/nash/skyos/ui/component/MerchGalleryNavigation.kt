package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.KeyboardArrowLeft
import androidx.compose.material.icons.automirrored.filled.KeyboardArrowRight
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.nash.skyos.R

@Composable
fun MerchGalleryNavigation(current: Int, count: Int, onSelect: (Int) -> Unit) {
    // SKYDOWN Deep: runde Flächen über dem Foto, Position als ruhige Kapsel (iOS: Liquid Glass).
    Row(horizontalArrangement = Arrangement.spacedBy(14.dp), verticalAlignment = Alignment.CenterVertically) {
        SkydownScrimIconButton(Icons.AutoMirrored.Filled.KeyboardArrowLeft, stringResource(R.string.shop_image_previous),
            onClick = { onSelect(current - 1) }, enabled = current > 0)
        Text(stringResource(R.string.shop_image_position, if (count == 0) 0 else current + 1, count), color = Color.White,
            style = MaterialTheme.typography.labelLarge, maxLines = 1,
            modifier = Modifier.clip(CircleShape).background(Color.Black.copy(alpha = 0.32f)).padding(horizontal = 14.dp, vertical = 12.dp))
        SkydownScrimIconButton(Icons.AutoMirrored.Filled.KeyboardArrowRight, stringResource(R.string.shop_image_next),
            onClick = { onSelect(current + 1) }, enabled = current < count - 1)
    }
}
