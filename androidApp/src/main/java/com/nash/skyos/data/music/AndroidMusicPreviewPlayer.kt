package com.nash.skyos.data.music

import android.content.Context
import android.os.Handler
import android.os.Looper
import androidx.media3.common.MediaItem
import androidx.media3.common.PlaybackException
import androidx.media3.common.Player
import com.nash.skyos.data.SkydownMediaAudio
import com.nash.skyos.data.createSkydownMediaPlayer
import com.nash.skyos.ui.model.MusicPreviewEvent
import com.nash.skyos.ui.model.MusicPreviewIdentity
import com.nash.skyos.ui.model.MusicPreviewTransport

/** One existing Media3 player per foreground preview session, not one per screen/list item. */
class AndroidMusicPreviewPlayer(context: Context) : MusicPreviewTransport {
    private val player = createSkydownMediaPlayer(context.applicationContext, SkydownMediaAudio.Music)
    private val handler = Handler(Looper.getMainLooper())
    private var listener: Player.Listener? = null
    private var observation = 0L
    private var released = false

    private fun detach() {
        observation++
        listener?.let(player::removeListener)
        listener = null
        handler.removeCallbacksAndMessages(null)
    }

    private fun observe(observer: (MusicPreviewEvent) -> Unit) {
        detach()
        val attempt = observation
        fun emit(event: MusicPreviewEvent) {
            if (!released && observation == attempt) observer(event)
        }
        fun watchdog() {
            handler.removeCallbacksAndMessages(null)
            handler.postDelayed({
                if (!released && observation == attempt && player.playWhenReady &&
                    player.playbackState == Player.STATE_BUFFERING) emit(MusicPreviewEvent.Failed)
            }, 15_000)
        }
        val next = object : Player.Listener {
            override fun onIsPlayingChanged(isPlaying: Boolean) {
                if (isPlaying) { handler.removeCallbacksAndMessages(null); emit(MusicPreviewEvent.Playing) }
            }
            override fun onPlaybackStateChanged(playbackState: Int) {
                when (playbackState) {
                    Player.STATE_BUFFERING -> if (player.playWhenReady) { emit(MusicPreviewEvent.Loading); watchdog() }
                    Player.STATE_ENDED -> emit(MusicPreviewEvent.Ended)
                    // Playing is still reported solely by onIsPlayingChanged; idle has no event.
                    Player.STATE_IDLE, Player.STATE_READY -> Unit
                }
            }
            override fun onPlayWhenReadyChanged(playWhenReady: Boolean, reason: Int) {
                if (!playWhenReady) emit(MusicPreviewEvent.Paused)
            }
            override fun onPlaybackSuppressionReasonChanged(playbackSuppressionReason: Int) {
                if (playbackSuppressionReason != Player.PLAYBACK_SUPPRESSION_REASON_NONE) {
                    // Disable Media3's transient-focus auto-resume; user must explicitly resume.
                    emit(MusicPreviewEvent.Paused)
                }
            }
            override fun onPlayerError(error: PlaybackException) { emit(MusicPreviewEvent.Failed) }
        }
        listener = next
        player.addListener(next)
        watchdog()
    }

    override fun start(identity: MusicPreviewIdentity, positionMillis: Long, observer: (MusicPreviewEvent) -> Unit) {
        detach()
        player.pause()
        player.setMediaItem(MediaItem.Builder().setMediaId(identity.toString()).setUri(identity.source).build(), positionMillis)
        observe(observer)
        player.prepare()
        player.play()
    }

    override fun resume(observer: (MusicPreviewEvent) -> Unit) {
        observe(observer)
        if (player.playbackState == Player.STATE_IDLE) player.prepare()
        player.play()
    }

    override fun pause() { detach(); player.pause() }
    override fun positionMillis(): Long = if (released) 0L else player.currentPosition
    override fun clear() { if (!released) { pause(); player.stop(); player.clearMediaItems() } }
    override fun close() { if (!released) { clear(); released = true; player.release() } }
}
