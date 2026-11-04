package com.nash.skyos.ui.component

import android.graphics.Bitmap
import android.webkit.RenderProcessGoneDetail
import android.webkit.WebResourceError
import android.webkit.WebResourceRequest
import android.webkit.WebResourceResponse
import android.webkit.WebView
import android.webkit.WebViewClient
import androidx.compose.foundation.layout.Box
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.viewinterop.AndroidView
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.compose.LocalLifecycleOwner
import androidx.webkit.WebViewFeature
import com.nash.skyos.data.AppSessionStore
import com.nash.skyos.ui.model.YouTubeExternalLinkPolicy
import com.nash.skyos.ui.screen.openExternalLink
import java.util.Locale
import kotlinx.coroutines.launch

/** Dedicated official-IFrame-API host. Generic/non-YouTube embeds never acquire this bridge. */
@Composable
internal fun YouTubeResumeWebPlayer(videoID: String, modifier: Modifier = Modifier,
    isMediaVisible: Boolean = true, actions: YouTubeResumeActions? = null,
    onLoadState: (EmbeddedMediaLoadState) -> Unit = {}) {
    val context = LocalContext.current
    val origin = remember(context.packageName) { "https://${context.packageName.lowercase(Locale.ROOT)}" }
    val session = rememberYouTubePlaybackSession()
    val epoch by AppSessionStore.sessionGeneration.collectAsState()
    val report by rememberUpdatedState(onLoadState)
    val scope = rememberCoroutineScope()
    val controller = remember(session, videoID, origin, epoch) {
        val expectedEpoch = epoch
        YouTubeResumeController(session, videoID, origin) {
            if (AppSessionStore.sessionGeneration.value == expectedEpoch) report(it)
        }
    }
    val externalWindow = remember(controller, context) { YouTubeExternalWindow { url ->
        scope.launch { controller.captureAndOpen(url) { openExternalLink(context, it) } }
    } }
    val lifecycle = LocalLifecycleOwner.current.lifecycle
    val lifecycleState by lifecycle.currentStateFlow.collectAsState()
    val foreground = lifecycleState.isAtLeast(Lifecycle.State.RESUMED)
    val currentMediaVisible by rememberUpdatedState(isMediaVisible)
    DisposableEffect(controller, lifecycle) {
        val observer = MediaForegroundObserver({ lifecycle.currentState }) { active ->
            if (active && currentMediaVisible) controller.resumeViewWithoutPlaying() else controller.pauseForHidden()
        }
        observer.synchronize()
        lifecycle.addObserver(observer)
        onDispose { observer.close(); lifecycle.removeObserver(observer) }
    }
    var requestedMount by remember(controller) { mutableStateOf(false) }
    LaunchedEffect(controller, foreground, isMediaVisible) {
        if (foreground && isMediaVisible) {
            requestedMount = true
            controller.resumeViewWithoutPlaying()
        } else { controller.pauseForHidden(); controller.captureAndPause() }
    }
    DisposableEffect(actions, controller, externalWindow) {
        actions?.controller = controller
        onDispose { actions?.let { if (it.controller === controller) it.controller = null }; externalWindow.close() }
    }
    if (!requestedMount) { Box(modifier); return }
    AndroidView(modifier = modifier, factory = { playerContext ->
        WebView(playerContext).apply {
            applySkydownMediaWebViewDefaults()
            settings.setSupportMultipleWindows(true)
            setBackgroundColor(android.graphics.Color.BLACK)
            webChromeClient = externalWindow
            webViewClient = object : WebViewClient() {
                override fun shouldOverrideUrlLoading(view: WebView?, request: WebResourceRequest?): Boolean {
                    if (request?.isForMainFrame == true) {
                        YouTubeExternalLinkPolicy.destination(request.url.toString(), request.hasGesture())?.let { url ->
                            scope.launch { controller.captureAndOpen(url) { openExternalLink(context, it) } }
                        }
                        return true
                    }
                    return request?.url?.scheme !in setOf("https", "about")
                }
                override fun onPageStarted(view: WebView?, url: String?, favicon: Bitmap?) { controller.loading() }
                override fun onReceivedError(view: WebView?, request: WebResourceRequest?, error: WebResourceError?) {
                    if (request?.isForMainFrame == true) controller.fail()
                }
                override fun onReceivedHttpError(view: WebView?, request: WebResourceRequest?, response: WebResourceResponse?) {
                    if (request?.isForMainFrame == true && (response?.statusCode ?: 0) >= 400) controller.fail()
                }
                override fun onRenderProcessGone(view: WebView?, detail: RenderProcessGoneDetail?): Boolean {
                    controller.fail()
                    view?.let(controller::release)
                    return true
                }
            }
            runCatching {
                check(WebViewFeature.isFeatureSupported(WebViewFeature.WEB_MESSAGE_LISTENER))
                val lease = checkNotNull(controller.attach(this))
                loadDataWithBaseURL("$origin/", playerContext.youTubeResumeDocument(lease, origin), "text/html", "UTF-8", null)
            }.onFailure { controller.fail() }
        }
    }, update = { if (!foreground || !isMediaVisible) controller.pauseForHidden() },
        onReset = null, onRelease = controller::release)
}
