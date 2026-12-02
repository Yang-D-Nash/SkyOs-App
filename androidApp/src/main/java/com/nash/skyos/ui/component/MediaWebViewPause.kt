package com.nash.skyos.ui.component

import android.webkit.WebView

/** Best-effort pause of this view only. No reload, seek, global timers or automatic return playback. */
internal fun WebView.pauseSkydownMediaWhenHidden() {
    if (isSkydownDisposed()) return
    runCatching { evaluateJavascript("""
        (function() {
          document.querySelectorAll('video,audio').forEach(function(media) { media.pause(); });
          document.querySelectorAll('iframe').forEach(function(frame) {
            if (!frame.contentWindow) return;
            frame.contentWindow.postMessage('{"event":"command","func":"pauseVideo","args":[]}', '*');
            frame.contentWindow.postMessage('{"method":"pause"}', '*');
          });
        })();
    """.trimIndent(), null) }
    runCatching { onPause() }
}
