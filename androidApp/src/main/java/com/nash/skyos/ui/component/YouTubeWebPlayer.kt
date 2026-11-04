package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import androidx.webkit.WebViewFeature
import com.nash.skyos.R

@Composable
internal fun YouTubeWebPlayer(videoID: String, fallbackUrl: String, modifier: Modifier,
    onLoadState: (EmbeddedMediaLoadState) -> Unit, isMediaVisible: Boolean = true,
    actions: YouTubeResumeActions? = null) {
    val secureBridge = remember { WebViewFeature.isFeatureSupported(WebViewFeature.WEB_MESSAGE_LISTENER) }
    if (secureBridge) {
        YouTubeResumeWebPlayer(videoID, modifier, isMediaVisible, actions, onLoadState)
    } else {
        // Never expose an unrestricted JavascriptInterface as a compatibility fallback.
        Column(modifier) {
            UnprivilegedExternalVideoWebPlayer(fallbackUrl, Modifier.fillMaxWidth().weight(1f), onLoadState, isMediaVisible)
            Text(stringResource(R.string.youtube_resume_unavailable), Modifier.padding(top = 8.dp),
                style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
        }
    }
}
