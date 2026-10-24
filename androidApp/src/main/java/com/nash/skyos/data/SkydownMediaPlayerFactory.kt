package com.nash.skyos.data

import android.content.Context
import androidx.media3.common.AudioAttributes
import androidx.media3.common.C
import androidx.media3.exoplayer.ExoPlayer

/** Audible media cooperate with platform focus; decorative muted video never takes it. */
enum class SkydownMediaAudio { Music, Video, SilentVideo }

fun createSkydownMediaPlayer(context: Context, audio: SkydownMediaAudio): ExoPlayer =
    ExoPlayer.Builder(context).build().apply {
        setAudioAttributes(
            AudioAttributes.Builder()
                .setUsage(C.USAGE_MEDIA)
                .setContentType(if (audio == SkydownMediaAudio.Music) C.AUDIO_CONTENT_TYPE_MUSIC else C.AUDIO_CONTENT_TYPE_MOVIE)
                .build(),
            audio != SkydownMediaAudio.SilentVideo,
        )
        setHandleAudioBecomingNoisy(audio != SkydownMediaAudio.SilentVideo)
        if (audio == SkydownMediaAudio.SilentVideo) volume = 0f
        playWhenReady = false
    }
