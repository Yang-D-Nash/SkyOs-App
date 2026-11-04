package com.nash.skyos.data.music

import android.content.Context
import android.os.Handler
import android.os.Looper
import androidx.media3.common.MediaItem
import androidx.media3.common.Player
import com.nash.skyos.data.SkydownMediaAudio
import com.nash.skyos.data.createSkydownMediaPlayer
import com.nash.skyos.data.MediaPlaybackArbitrator
import com.nash.skyos.ui.model.MusicPreviewEvent
import com.nash.skyos.ui.model.MusicPreviewIdentity
import com.nash.skyos.ui.model.MusicPreviewTransport

/** One existing Media3 player per foreground preview session, not one per screen/list item. */
class AndroidMusicPreviewPlayer(context: Context,
    arbitration: MediaPlaybackArbitrator = MediaPlaybackArbitrator.shared) : MusicPreviewTransport {
    private val player = createSkydownMediaPlayer(context.applicationContext, SkydownMediaAudio.Music)
    private val handler = Handler(Looper.getMainLooper())
    private var listener: AndroidMusicPreviewObserver? = null
    private var observation = 0L
    private var released = false
    private var currentObserver: ((MusicPreviewEvent) -> Unit)? = null
    private val registration = arbitration.register {
        val attempt = observation
        val source = player.currentMediaItem
        if (!released) {
            currentObserver?.invoke(MusicPreviewEvent.Paused)
            if (!released && observation == attempt && player.currentMediaItem === source) pause()
        }
    }

    private fun detach() {
        observation++
        listener?.close()
        listener?.let(player::removeListener)
        listener = null
        currentObserver = null
        handler.removeCallbacksAndMessages(null)
    }

    private fun observe(observer: (MusicPreviewEvent) -> Unit): Long {
        detach()
        currentObserver = observer
        val attempt = observation
        val expectedID = player.currentMediaItem?.mediaId
        val expectedSource = player.currentMediaItem?.localConfiguration?.uri
        fun current(): Boolean = !released && observation == attempt && expectedID != null &&
            expectedSource != null && player.currentMediaItem?.mediaId == expectedID &&
            player.currentMediaItem?.localConfiguration?.uri == expectedSource
        fun emit(event: MusicPreviewEvent) {
            if (current()) {
                if (event in setOf(MusicPreviewEvent.Paused, MusicPreviewEvent.Ended, MusicPreviewEvent.Failed)) registration.deactivate()
                observer(event)
            }
        }
        lateinit var next: AndroidMusicPreviewObserver
        fun watchdog() {
            handler.removeCallbacksAndMessages(null)
            handler.postDelayed({
                if (current()) next.timeout()
            }, 15_000)
        }
        next = AndroidMusicPreviewObserver(::current, { player.isPlaying }, { player.playWhenReady },
            { player.playbackState }, { player.playbackSuppressionReason }, { player.playerError }, ::emit,
            ::watchdog, { handler.removeCallbacksAndMessages(null) }, ::pause)
        listener = next
        player.addListener(next)
        watchdog()
        return attempt
    }

    override fun start(identity: MusicPreviewIdentity, positionMillis: Long, observer: (MusicPreviewEvent) -> Unit) {
        if (released) return
        detach()
        player.pause()
        player.setMediaItem(MediaItem.Builder().setMediaId(identity.toString()).setUri(identity.source).build(), positionMillis)
        val attempt = observe(observer)
        player.prepare()
        registration.activate()
        if (!released && observation == attempt) player.play()
    }

    override fun resume(observer: (MusicPreviewEvent) -> Unit) {
        if (released || player.currentMediaItem == null) { observer(MusicPreviewEvent.Failed); return }
        val attempt = observe(observer)
        if (player.playbackState == Player.STATE_IDLE) player.prepare()
        registration.activate()
        if (!released && observation == attempt) player.play()
    }

    override fun pause() { registration.deactivate(); detach(); if (!released) player.pause() }
    override fun positionMillis(): Long = if (released) 0L else player.currentPosition
    override fun retains(identity: MusicPreviewIdentity): Boolean = !released && player.playerError == null &&
        player.playbackState in listOf(Player.STATE_BUFFERING, Player.STATE_READY) &&
        player.currentMediaItem?.mediaId == identity.toString() &&
        player.currentMediaItem?.localConfiguration?.uri?.toString() == identity.source
    override fun clear() { if (!released) { pause(); player.stop(); player.clearMediaItems() } }
    override fun close() { if (!released) { clear(); released = true; registration.close(); player.release() } }
}
