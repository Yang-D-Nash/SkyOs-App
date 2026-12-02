package com.nash.skyos.ui.component

import android.content.Context
import android.webkit.WebView
import android.view.ViewGroup
import androidx.compose.runtime.Composable
import androidx.compose.foundation.layout.Box
import androidx.compose.runtime.getValue
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.viewinterop.AndroidView
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.compose.LocalLifecycleOwner
import com.nash.skyos.ui.model.WebViewRetirement

private val retiredWebViews = WebViewRetirement()
internal fun WebView.isSkydownDisposed(): Boolean = retiredWebViews.isRetired(this)

@Composable
fun ManagedAndroidWebView(
    modifier: Modifier = Modifier,
    factory: (Context) -> WebView,
    update: (WebView) -> Unit = {},
    isMediaVisible: Boolean = true,
) {
    val lifecycleState by LocalLifecycleOwner.current.lifecycle.currentStateFlow.collectAsState()
    var wasPresentationHidden by remember { mutableStateOf(false) }
    // Do not keep a hidden embed alive. Returning creates a fresh user-activated player.
    if (!lifecycleState.isAtLeast(Lifecycle.State.STARTED)) {
        Box(modifier = modifier)
        return
    }
    AndroidView(
        modifier = modifier,
        factory = factory,
        update = { view ->
            if (view.isSkydownDisposed()) return@AndroidView
            if (isMediaVisible) {
                if (wasPresentationHidden) view.onResume()
                wasPresentationHidden = false
                update(view)
            } else {
                view.pauseSkydownMediaWhenHidden()
                wasPresentationHidden = true
            }
        },
        onReset = null,
        onRelease = { view -> view.disposeSkydownWebView() },
    )
}

fun WebView.disposeSkydownWebView() {
    disposeSkydownWebView(rendererGone = false)
}

internal fun WebView.disposeSkydownWebView(rendererGone: Boolean) {
    if (!retiredWebViews.retire(this)) return
    (parent as? ViewGroup)?.removeView(this)
    webViewClient = SkydownMediaWebViewClient()
    webChromeClient = null
    // A dead renderer must never receive JS, navigation, pause or history requests.
    if (!rendererGone) {
        runCatching { stopLoading() }
        runCatching { loadUrl("about:blank") }
        runCatching { onPause() }
        runCatching { clearHistory() }
    }
    runCatching { removeAllViews() }
    runCatching { destroy() }
}
