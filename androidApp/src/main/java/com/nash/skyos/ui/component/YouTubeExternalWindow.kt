package com.nash.skyos.ui.component

import android.graphics.Bitmap
import android.os.Message
import android.webkit.RenderProcessGoneDetail
import android.webkit.WebChromeClient
import android.webkit.WebResourceRequest
import android.webkit.WebSettings
import android.webkit.WebView
import android.webkit.WebViewClient
import com.nash.skyos.ui.model.YouTubeExternalLinkPolicy

/** At most one unprivileged popup transport; it resolves a user link, never hosts player content. */
internal class YouTubeExternalWindow(private val open: (String) -> Unit) : WebChromeClient() {
    private var pending: WebView? = null

    override fun onCreateWindow(view: WebView?, isDialog: Boolean, isUserGesture: Boolean, resultMsg: Message?): Boolean {
        if (!isUserGesture || view == null || resultMsg == null) return false
        val hit = view.hitTestResult
        if (hit.type in setOf(WebView.HitTestResult.SRC_ANCHOR_TYPE, WebView.HitTestResult.SRC_IMAGE_ANCHOR_TYPE)) {
            YouTubeExternalLinkPolicy.destination(hit.extra, true)?.let { open(it); return false }
        }
        val transport = resultMsg.obj as? WebView.WebViewTransport ?: return false
        close()
        val popup = WebView(view.context).apply {
            settings.apply {
                javaScriptEnabled = false
                javaScriptCanOpenWindowsAutomatically = false
                allowFileAccess = false
                allowContentAccess = false
                domStorageEnabled = false
                mixedContentMode = WebSettings.MIXED_CONTENT_NEVER_ALLOW
                setSupportMultipleWindows(false)
            }
            webViewClient = object : WebViewClient() {
                override fun shouldOverrideUrlLoading(view: WebView?, request: WebResourceRequest?): Boolean {
                    if (request?.isForMainFrame == true) resolve(view, request.url.toString())
                    return true
                }
                override fun onPageStarted(view: WebView?, url: String?, favicon: Bitmap?) {
                    if (url != "about:blank") resolve(view, url)
                }
                override fun onRenderProcessGone(view: WebView?, detail: RenderProcessGoneDetail?): Boolean {
                    if (pending === view) pending = null
                    view?.disposeSkydownWebView(rendererGone = true)
                    return true
                }
            }
        }
        pending = popup
        transport.webView = popup
        resultMsg.sendToTarget()
        return true
    }

    private fun resolve(view: WebView?, url: String?) {
        if (view == null || pending !== view) return
        val destination = YouTubeExternalLinkPolicy.destination(url, userGesture = true)
        close()
        destination?.let(open)
    }

    fun close() {
        val source = pending ?: return
        pending = null
        source.disposeSkydownWebView()
    }
}
