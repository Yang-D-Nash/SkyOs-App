package com.nash.skyos.ui.component

import android.webkit.WebView
import androidx.webkit.WebMessageCompat
import androidx.webkit.WebViewCompat
import androidx.webkit.WebViewFeature
import com.nash.skyos.ui.model.YouTubePlaybackCheckpoint
import com.nash.skyos.ui.model.YouTubePlaybackMessage
import com.nash.skyos.ui.model.YouTubePlaybackSession
import com.nash.skyos.ui.model.YouTubePlaybackObservation
import com.nash.skyos.ui.model.YouTubePlaybackActivity
import com.nash.skyos.data.MediaPlaybackArbitrator
import java.util.UUID
import kotlinx.coroutines.suspendCancellableCoroutine
import kotlinx.coroutines.withTimeoutOrNull
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonPrimitive
import kotlin.coroutines.resume

/** The privileged bridge is installed only in our exact HTTPS main-frame origin. */
internal class YouTubeResumeController(private val session: YouTubePlaybackSession,
    private val videoID: String, private val origin: String,
    private val arbitration: MediaPlaybackArbitrator = MediaPlaybackArbitrator.shared,
    private val report: (EmbeddedMediaLoadState) -> Unit) {
    private var view: WebView? = null
    private var releasedView: WebView? = null
    private var lease: YouTubePlaybackCheckpoint.Lease? = null
    private var observation: YouTubePlaybackObservation? = null
    private var nativeFailed = false
    private var verified = false
    private var visible = true
    private var released = false
    private val activity = YouTubePlaybackActivity()
    private var pauseTimeout: Runnable? = null
    private var registration: MediaPlaybackArbitrator.Registration? = null

    fun attach(webView: WebView): YouTubePlaybackCheckpoint.Lease? {
        check(view == null && !released)
        if (!WebViewFeature.isFeatureSupported(WebViewFeature.WEB_MESSAGE_LISTENER)) return null
        val acquired = session.begin(videoID, UUID.randomUUID().toString()) ?: return null
        lease = acquired
        observation = YouTubePlaybackObservation(session, acquired)
        view = webView
        registration = arbitration.register(::pauseForTakeover)
        WebViewCompat.addWebMessageListener(webView, "skydownYouTube", setOf(origin)) { source, message, sourceOrigin, isMainFrame, _ ->
            if (source !== view || !isMainFrame || sourceOrigin.toString() != origin ||
                message.type != WebMessageCompat.TYPE_STRING) return@addWebMessageListener
            receive(message.data.orEmpty(), source, trustedFrame = true)
        }
        return acquired
    }

    private fun receive(raw: String, source: WebView, trustedFrame: Boolean = false): YouTubePlaybackMessage? {
        val activeLease = lease ?: return null
        if (nativeFailed || released) return null
        if (source !== view || !session.isCurrent(activeLease)) {
            source.pauseSkydownMediaWhenHidden()
            report(EmbeddedMediaLoadState.Failed)
            return null
        }
        val decoded = YouTubePlaybackMessage.decode(raw)?.takeIf { it.matches(activeLease) } ?: return null
        if (trustedFrame && decoded.sample.state in setOf(YouTubePlaybackCheckpoint.State.Ready, YouTubePlaybackCheckpoint.State.Error)) {
            val firstHandshake = !verified
            verified = true
            if (firstHandshake && !visible) updateDocumentVisibility(false)
        }
        if (!verified) return null
        if (activity.acknowledge(decoded.requestID, decoded.sample.state)) {
            pauseTimeout?.let(source::removeCallbacks); pauseTimeout = null
        }
        if (!activity.accepts(decoded.sample.state)) return decoded
        when (observation?.receive(decoded, visible)) {
            YouTubePlaybackObservation.Outcome.HiddenPlaying -> pauseForHidden()
            YouTubePlaybackObservation.Outcome.Accepted, YouTubePlaybackObservation.Outcome.Untracked ->
                {
                    when (activity.observeAccepted(decoded.sample.state)) {
                        YouTubePlaybackActivity.Transition.Activate -> registration?.activate()
                        YouTubePlaybackActivity.Transition.Deactivate -> registration?.deactivate()
                        YouTubePlaybackActivity.Transition.None -> Unit
                    }
                    report(if (decoded.sample.state == YouTubePlaybackCheckpoint.State.Error) EmbeddedMediaLoadState.Failed
                        else EmbeddedMediaLoadState.Ready)
                }
            else -> Unit
        }
        return decoded
    }

    suspend fun captureAndPause() {
        val source = view ?: return
        val activeLease = lease ?: return
        if (!session.isCurrent(activeLease)) { fail(); return }
        if (!verified) { source.onPause(); return }
        val requestID = UUID.randomUUID().toString()
        withTimeoutOrNull(300) {
            suspendCancellableCoroutine { continuation ->
                capture(source, requestID) { response ->
                    if (continuation.isActive) {
                        if (response?.requestID == requestID) continuation.resume(Unit)
                    }
                }
            }
        }
        // A timeout preserves the last trusted sample, but still disarms native media playback.
        if (source === view && (!visible || nativeFailed || activity.pendingRequestID == requestID)) source.onPause()
    }

    private fun pauseForTakeover() {
        val source = view ?: return
        if (released || nativeFailed) return
        capture(source, UUID.randomUUID().toString()) { _ -> }
    }

    private fun capture(source: WebView, requestID: String, completion: (YouTubePlaybackMessage?) -> Unit) {
        registration?.deactivate()
        activity.beginPause(requestID)
        pauseTimeout?.let(source::removeCallbacks)
        val timeout = Runnable {
            if (view === source && activity.pendingRequestID == requestID) fail()
        }
        pauseTimeout = timeout
        source.postDelayed(timeout, 300)
        source.evaluateJavascript("window.SkydownYouTube && window.SkydownYouTube.captureAndPause('$requestID')") { result ->
            val raw = runCatching { (Json.parseToJsonElement(result) as? JsonPrimitive)
                ?.takeIf { it.isString }?.content }.getOrNull()
            val response = raw?.let { receive(it, source) }
            completion(response)
        }
    }

    suspend fun captureAndOpen(destination: String, open: (String) -> Unit) {
        val source = view ?: return
        val expected = lease ?: return
        if (!visible || !session.isCurrent(expected)) return
        captureAndPause()
        if (view === source && lease == expected && visible && session.isCurrent(expected)) open(destination)
    }

    fun pauseForHidden() { visible = false; registration?.deactivate(); updateDocumentVisibility(false); runCatching { view?.onPause() } }
    fun resumeViewWithoutPlaying() {
        visible = true
        val active = lease ?: return
        if (session.isCurrent(active)) { view?.onResume(); updateDocumentVisibility(true) } else fail()
    }
    private fun updateDocumentVisibility(value: Boolean) {
        if (verified) runCatching {
            view?.evaluateJavascript("window.SkydownYouTube && window.SkydownYouTube.setVisible($value)", null)
        }
    }
    fun loading() { if (!nativeFailed && !released) report(EmbeddedMediaLoadState.Loading) }
    fun fail() {
        if (released) return
        nativeFailed = true; pauseForHidden(); report(EmbeddedMediaLoadState.Failed)
    }

    fun rendererGone(source: WebView) {
        val owned = source === view && !released
        if (owned) { nativeFailed = true; verified = false }
        releaseView(source, rendererGone = true)
        if (owned) report(EmbeddedMediaLoadState.Failed)
    }

    fun release(source: WebView) { releaseView(source, rendererGone = false) }

    private fun releaseView(source: WebView, rendererGone: Boolean) {
        if (releasedView === source) return
        if (source !== view) { source.disposeSkydownWebView(rendererGone); return }
        released = true
        registration?.close(); registration = null
        releasedView = source
        if (!rendererGone) runCatching { source.evaluateJavascript("window.SkydownYouTube && window.SkydownYouTube.dispose()", null) }
        pauseTimeout?.let(source::removeCallbacks); pauseTimeout = null
        lease?.let(session::close)
        if (!rendererGone && WebViewFeature.isFeatureSupported(WebViewFeature.WEB_MESSAGE_LISTENER)) {
            runCatching { WebViewCompat.removeWebMessageListener(source, "skydownYouTube") }
        }
        view = null
        lease = null
        observation = null
        source.disposeSkydownWebView(rendererGone)
    }
}
