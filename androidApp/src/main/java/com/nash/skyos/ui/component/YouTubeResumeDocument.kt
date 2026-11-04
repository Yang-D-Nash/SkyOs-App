package com.nash.skyos.ui.component

import android.content.Context
import com.nash.skyos.ui.model.YouTubePlaybackCheckpoint
import kotlinx.serialization.json.buildJsonObject
import kotlinx.serialization.json.put

internal fun Context.youTubeResumeDocument(lease: YouTubePlaybackCheckpoint.Lease, origin: String): String {
    require(Regex("[A-Za-z0-9_-]{1,128}").matches(lease.token)) // Also safe as an HTML/CSP nonce.
    val config = buildJsonObject {
        put("version", 1); put("videoID", lease.videoID); put("token", lease.token)
        put("startSeconds", lease.startSeconds); put("origin", origin)
    }.toString().replace("<", "\\u003c")
    val template = assets.open("youtube/youtube-resume.html").bufferedReader().use { it.readText() }
    val script = assets.open("youtube/youtube-resume.js").bufferedReader().use { it.readText() }
    return template.replace("__SKYDOWN_CONFIG__", config).replace("__SKYDOWN_SCRIPT__", script)
        .replace("__SKYDOWN_NONCE__", lease.token)
}
