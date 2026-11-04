package com.nash.skyos.ui.model

import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonNull
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.doubleOrNull
import kotlinx.serialization.json.booleanOrNull

data class YouTubePlaybackMessage(val token: String, val videoID: String,
    val sample: YouTubePlaybackCheckpoint.Sample, val requestID: String?, val tracked: Boolean = true) {
    fun matches(lease: YouTubePlaybackCheckpoint.Lease): Boolean = token == lease.token && videoID == lease.videoID

    companion object {
        fun decode(raw: String): YouTubePlaybackMessage? = runCatching {
            require(raw.toByteArray(Charsets.UTF_8).size <= 2048)
            val data = Json.parseToJsonElement(raw) as? JsonObject ?: return null
            require(data.number("version")?.doubleOrNull == 1.0)
            val token = data.string("token") ?: return null
            val videoID = data.string("videoID") ?: return null
            require(token.isNotEmpty() && token.length <= 128 && token.all { it.code in 33..126 })
            require(Regex("[A-Za-z0-9_-]{11}").matches(videoID))
            val rawSequence = data.number("sequence")?.doubleOrNull ?: return null
            require(rawSequence.isFinite() && rawSequence in 1.0..2_147_483_647.0 && rawSequence % 1.0 == 0.0)
            val sequence = rawSequence.toLong()
            val state = when (data.string("state")) {
                "ready" -> YouTubePlaybackCheckpoint.State.Ready
                "playing" -> YouTubePlaybackCheckpoint.State.Playing
                "paused" -> YouTubePlaybackCheckpoint.State.Paused
                "ended" -> YouTubePlaybackCheckpoint.State.Ended
                "error" -> YouTubePlaybackCheckpoint.State.Error
                else -> return null
            }
            fun seconds(key: String): Double? {
                if (data[key] == null || data[key] == JsonNull) return null
                val value = data.number(key)?.doubleOrNull ?: error("Invalid numeric sample")
                require(value.isFinite() && value in 0.0..86_400.0)
                return value
            }
            val requestID = if (data["requestID"] == null || data["requestID"] == JsonNull) null
                else data.string("requestID")?.also {
                    require(it.isNotEmpty() && it.length <= 128 && it.all { character -> character.code in 33..126 })
                } ?: error("Invalid capture request")
            val tracked = if (data["tracked"] == null) true else
                (data["tracked"] as? JsonPrimitive)?.takeUnless { it.isString }?.booleanOrNull
                    ?: error("Invalid tracked flag")
            YouTubePlaybackMessage(token, videoID,
                YouTubePlaybackCheckpoint.Sample(sequence, state, seconds("seconds"), seconds("duration")), requestID, tracked)
        }.getOrNull()

        private fun JsonObject.string(key: String): String? = (this[key] as? JsonPrimitive)?.takeIf { it.isString }?.content
        private fun JsonObject.number(key: String): JsonPrimitive? = (this[key] as? JsonPrimitive)?.takeUnless { it.isString }
    }
}
