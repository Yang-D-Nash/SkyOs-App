package com.nash.skyos.ui.component

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.HourglassEmpty
import androidx.compose.material.icons.filled.MusicNote
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.semantics.clearAndSetSemantics
import coil3.compose.AsyncImage
import com.nash.skyos.ui.theme.skydownSecondaryBackground
import com.nash.skyos.ui.theme.skydownSecondaryText
import java.net.URI

/** Decorative real artwork. The enclosing row retains identity, selection and navigation. */
@Composable
internal fun MusicArtworkThumbnail(
    url: String?,
    modifier: Modifier = Modifier,
    fallbackIcon: ImageVector = Icons.Default.MusicNote,
) {
    val image = remember(url) {
        url?.trim()?.takeIf { raw ->
            runCatching {
                val uri = URI(raw)
                uri.scheme?.lowercase() in listOf("https", "http") && !uri.host.isNullOrBlank()
            }.getOrDefault(false)
        }
    }
    val scheme = MaterialTheme.colorScheme
    val reduceMotion = rememberSkydownReduceMotion()
    val placeholder: @Composable (Boolean) -> Unit = { loading ->
        Box(Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
            if (loading && !reduceMotion) CircularProgressIndicator(
                modifier = Modifier.size(SkydownUiTokens.stateIconProgressSize),
                strokeWidth = SkydownUiTokens.progressStrokeWidth,
                color = scheme.skydownSecondaryText(),
            ) else Icon(
                if (loading) Icons.Default.HourglassEmpty else fallbackIcon,
                contentDescription = null,
                tint = scheme.skydownSecondaryText(),
            )
        }
    }
    Box(modifier.clip(RoundedCornerShape(SkydownUiTokens.compactRadius))
        .background(scheme.skydownSecondaryBackground()).clearAndSetSemantics {}) {
        if (image == null) placeholder(false)
        else key(image) {
            // Keep old-request callbacks scoped to their own image, without lazy-list subcomposition.
            var loading by remember { mutableStateOf(true) }
            var ready by remember { mutableStateOf(false) }
            if (!ready) placeholder(loading)
            AsyncImage(
                model = image,
                contentDescription = null,
                contentScale = ContentScale.Crop,
                modifier = Modifier.fillMaxSize(),
                onLoading = { loading = true; ready = false },
                onSuccess = { loading = false; ready = true },
                onError = { loading = false; ready = false },
            )
        }
    }
}
