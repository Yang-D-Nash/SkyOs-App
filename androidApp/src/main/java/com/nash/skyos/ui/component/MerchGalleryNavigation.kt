package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.KeyboardArrowLeft
import androidx.compose.material.icons.automirrored.filled.KeyboardArrowRight
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.nash.skyos.R

@Composable
fun MerchGalleryNavigation(current: Int, count: Int, onSelect: (Int) -> Unit) {
    Row(horizontalArrangement = Arrangement.spacedBy(20.dp), verticalAlignment = Alignment.CenterVertically) {
        IconButton(onClick = { onSelect(current - 1) }, enabled = current > 0) {
            Icon(Icons.AutoMirrored.Filled.KeyboardArrowLeft, stringResource(R.string.shop_image_previous),
                tint = Color.White.copy(alpha = if (current > 0) 1f else 0.35f))
        }
        Text(stringResource(R.string.shop_image_position, if (count == 0) 0 else current + 1, count), color = Color.White)
        IconButton(onClick = { onSelect(current + 1) }, enabled = current < count - 1) {
            Icon(Icons.AutoMirrored.Filled.KeyboardArrowRight, stringResource(R.string.shop_image_next),
                tint = Color.White.copy(alpha = if (current < count - 1) 1f else 0.35f))
        }
    }
}
