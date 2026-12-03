package com.nash.skyos.ui.screen

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowForward
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.nash.skyos.R
import com.nash.skyos.ui.component.SkydownUiTokens

@Composable
internal fun StudioCatalogEntry(onClick: () -> Unit) {
    val scheme = MaterialTheme.colorScheme
    // Studio als Kino-Plakat (Owner 03.12. „premium cinematisch“): echtes Studiofoto statt Icon-Karte.
    Surface(onClick = onClick, shape = androidx.compose.foundation.shape.RoundedCornerShape(SkydownUiTokens.cardCornerRadius),
        color = androidx.compose.ui.graphics.Color.Black, contentColor = androidx.compose.ui.graphics.Color.White,
        border = androidx.compose.foundation.BorderStroke(1.dp, androidx.compose.ui.graphics.Color.White.copy(alpha = 0.10f)),
        modifier = Modifier.fillMaxWidth().heightIn(min = 150.dp).testTag("music.studio.open")) {
        Box(contentAlignment = Alignment.BottomStart) {
            androidx.compose.foundation.Image(androidx.compose.ui.res.painterResource(R.drawable.skydown_chapter_studio), null,
                Modifier.matchParentSize(), contentScale = androidx.compose.ui.layout.ContentScale.Crop)
            Box(Modifier.matchParentSize().background(androidx.compose.ui.graphics.Brush.horizontalGradient(listOf(
                androidx.compose.ui.graphics.Color.Black.copy(alpha = 0.85f), androidx.compose.ui.graphics.Color.Black.copy(alpha = 0.25f)))))
            Row(Modifier.padding(18.dp), horizontalArrangement = Arrangement.spacedBy(12.dp), verticalAlignment = Alignment.Bottom) {
                Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                    Text(stringResource(R.string.music_hub_studio_title), style = HomeReleaseTitleStyle.copy(fontSize = 30.sp))
                    Text(stringResource(R.string.home_services_studio_title), style = MaterialTheme.typography.bodySmall,
                        color = androidx.compose.ui.graphics.Color.White.copy(alpha = 0.8f))
                }
                Icon(Icons.AutoMirrored.Filled.ArrowForward, null)
            }
        }
    }
}
