package com.nash.skyos.data

enum class HomeMediaPriority {
    Music, Video;

    companion object {
        fun choose(hasTrack: Boolean, hasVideo: Boolean, hour: Int): HomeMediaPriority = when {
            hasVideo && !hasTrack -> Video
            hasTrack && !hasVideo -> Music
            !hasTrack && !hasVideo -> Music
            hour < 12 -> Music
            else -> Video
        }
    }
}
