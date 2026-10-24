package com.nash.skyos.ui.component

import android.annotation.SuppressLint
import android.graphics.Bitmap
import android.webkit.WebResourceError
import android.webkit.WebResourceRequest
import android.webkit.WebResourceResponse
import android.webkit.WebChromeClient
import android.webkit.WebView
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.key
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.Modifier
import com.nash.skyos.data.resolveYouTubeEmbedUrl
import java.util.Locale

enum class EmbeddedMediaLoadState { Loading, Ready, Failed, Slow }

@SuppressLint("SetJavaScriptEnabled")
@Composable
fun ExternalVideoWebPlayer(
    url: String,
    modifier: Modifier = Modifier,
    onLoadState: (EmbeddedMediaLoadState) -> Unit = {},
) {
    val appID = LocalContext.current.packageName.lowercase(Locale.ROOT)
    val playerSource = remember(url, appID) { externalVideoWebPlayerSource(url, appID) }
    val report = rememberUpdatedState(onLoadState)

    key(playerSource.renderKey) {
    ManagedAndroidWebView(
        modifier = modifier,
        factory = { playerContext ->
            WebView(playerContext).apply {
                webViewClient = object : SkydownMediaWebViewClient() {
                    private var mainFrameFailed = false
                    override fun onPageStarted(view: WebView?, url: String?, favicon: Bitmap?) {
                        mainFrameFailed = false
                        report.value(EmbeddedMediaLoadState.Loading)
                    }
                    override fun onPageFinished(view: WebView?, url: String?) {
                        if (!mainFrameFailed) report.value(EmbeddedMediaLoadState.Ready)
                    }
                    override fun onReceivedError(view: WebView?, request: WebResourceRequest?, error: WebResourceError?) {
                        if (request?.isForMainFrame == true) {
                            mainFrameFailed = true
                            report.value(EmbeddedMediaLoadState.Failed)
                        }
                    }
                    override fun onReceivedHttpError(view: WebView?, request: WebResourceRequest?, response: WebResourceResponse?) {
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
