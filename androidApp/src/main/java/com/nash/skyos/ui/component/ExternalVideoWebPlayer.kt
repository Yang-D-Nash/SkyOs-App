package com.nash.skyos.ui.component

import android.annotation.SuppressLint
import android.graphics.Bitmap
import android.webkit.RenderProcessGoneDetail
import android.webkit.WebResourceError
import android.webkit.WebResourceRequest
import android.webkit.WebResourceResponse
import android.webkit.WebChromeClient
import android.webkit.WebView
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.key
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.SideEffect
import androidx.compose.foundation.layout.Box
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.Modifier
import com.nash.skyos.data.resolveYouTubeEmbedUrl
import com.nash.skyos.data.resolveYouTubeVideoId
import java.util.Locale

enum class EmbeddedMediaLoadState { Loading, Ready, Failed, Slow }

@SuppressLint("SetJavaScriptEnabled")
@Composable
fun ExternalVideoWebPlayer(
    url: String,
    modifier: Modifier = Modifier,
    onLoadState: (EmbeddedMediaLoadState) -> Unit = {},
    isMediaVisible: Boolean = true,
) {
    val youtubeID = remember(url) { resolveYouTubeVideoId(url) }
    if (youtubeID != null) {
        YouTubeWebPlayer(videoID = youtubeID, fallbackUrl = url, modifier = modifier,
            onLoadState = onLoadState, isMediaVisible = isMediaVisible)
        return
    }
    UnprivilegedExternalVideoWebPlayer(url, modifier, onLoadState, isMediaVisible)
}

@Composable
internal fun UnprivilegedExternalVideoWebPlayer(url: String, modifier: Modifier,
    onLoadState: (EmbeddedMediaLoadState) -> Unit, isMediaVisible: Boolean = true) {
    val appID = LocalContext.current.packageName.lowercase(Locale.ROOT)
    val playerSource = remember(url, appID) { externalVideoWebPlayerSource(url, appID) }
    val report = rememberUpdatedState(onLoadState)
    val visible = rememberUpdatedState(isMediaVisible)

    key(playerSource.renderKey) {
    var requestedMount by remember { mutableStateOf(isMediaVisible) }
    SideEffect { if (isMediaVisible) requestedMount = true }
    if (!requestedMount) {
        Box(modifier)
    } else {
    ManagedAndroidWebView(
        modifier = modifier,
        isMediaVisible = isMediaVisible,
        factory = { playerContext ->
            WebView(playerContext).apply {
                webViewClient = object : SkydownMediaWebViewClient() {
                    private var mainFrameFailed = false
                    override fun onRenderProcessGone(view: WebView?, detail: RenderProcessGoneDetail?): Boolean {
                        val active = view != null && !view.isSkydownDisposed()
                        super.onRenderProcessGone(view, detail)
                        if (active) { mainFrameFailed = true; report.value(EmbeddedMediaLoadState.Failed) }
                        return true
                    }
                    override fun onPageStarted(view: WebView?, url: String?, favicon: Bitmap?) {
                        if (view?.isSkydownDisposed() != false) return
                        if (!visible.value) view.pauseSkydownMediaWhenHidden()
                        mainFrameFailed = false
                        report.value(EmbeddedMediaLoadState.Loading)
                    }
                    override fun onPageFinished(view: WebView?, url: String?) {
                        if (view?.isSkydownDisposed() != false) return
                        if (!visible.value) view.pauseSkydownMediaWhenHidden()
                        if (!mainFrameFailed) report.value(EmbeddedMediaLoadState.Ready)
                    }
                    override fun onReceivedError(view: WebView?, request: WebResourceRequest?, error: WebResourceError?) {
                        if (view?.isSkydownDisposed() != false) return
                        if (request?.isForMainFrame == true) {
                            mainFrameFailed = true
                            report.value(EmbeddedMediaLoadState.Failed)
                        }
                    }
                    override fun onReceivedHttpError(view: WebView?, request: WebResourceRequest?, response: WebResourceResponse?) {
                        if (view?.isSkydownDisposed() != false) return
                        if (request?.isForMainFrame == true && (response?.statusCode ?: 0) >= 400) {
                            mainFrameFailed = true
                            report.value(EmbeddedMediaLoadState.Failed)
                        }
                    }
                }
                webChromeClient = WebChromeClient()
                applySkydownMediaWebViewDefaults()
                setBackgroundColor(android.graphics.Color.BLACK)
                loadSkydownWebUrl(playerSource.url, playerSource.headers)
                tag = playerSource.renderKey
            }
        },
        update = { webView ->
            if (webView.tag != playerSource.renderKey) {
                webView.tag = playerSource.renderKey
                if (webView.url != playerSource.url) {
                    webView.loadSkydownWebUrl(playerSource.url, playerSource.headers)
                }
            }
        },
    )
    }
    }
}

private data class ExternalVideoWebPlayerSource(
    val url: String,
    val headers: Map<String, String>,
    val renderKey: String,
)

private fun externalVideoWebPlayerSource(rawUrl: String, appID: String): ExternalVideoWebPlayerSource {
    val youtubeEmbedUrl = resolveYouTubeEmbedUrl(rawUrl)
    if (youtubeEmbedUrl != null) {
        return ExternalVideoWebPlayerSource(
            url = youtubeEmbedUrl,
            headers = mapOf(
                "Referer" to "https://$appID",
            ),
            renderKey = youtubeEmbedUrl,
        )
    }

    return ExternalVideoWebPlayerSource(
        url = rawUrl,
        headers = emptyMap(),
        renderKey = rawUrl,
    )
}
