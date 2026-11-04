package com.nash.skyos.ui.component

import androidx.compose.foundation.background
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.viewinterop.AndroidView
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.compose.LifecycleEventEffect
import androidx.media3.common.MediaItem
import androidx.media3.ui.PlayerView
import com.nash.skyos.data.AppSessionStore
import com.nash.skyos.data.SkydownMediaAudio
import com.nash.skyos.data.createSkydownMediaPlayer
import com.nash.skyos.data.mediaAttributionContext

/** Generated audio/video is user-controlled media, not decorative background footage. */
@Composable
internal fun AgentInlineMediaPlayer(url: String, modifier: Modifier = Modifier) {
    val context = LocalContext.current
    val mediaContext = remember(context) { context.mediaAttributionContext() }
    val generation by AppSessionStore.sessionGeneration.collectAsState()
    val player = remember(mediaContext, url) {
        createSkydownMediaPlayer(mediaContext, SkydownMediaAudio.Video).apply {
            setMediaItem(MediaItem.Builder().setMediaId(url).setUri(url).build())
            prepare()
            playWhenReady = false
        }
    }
    val alive = remember(player) { java.util.concurrent.atomic.AtomicBoolean(true) }
    val boundGeneration = remember(player) { AppSessionStore.sessionGeneration.value }
    val ownerKey = boundGeneration to url
    val current = { alive.get() && boundGeneration == AppSessionStore.sessionGeneration.value &&
        player.currentMediaItem?.mediaId == url && player.currentMediaItem?.localConfiguration?.uri?.toString() == url }
    NativeVideoInterruptionLifecycle(player, ownerKey, current) { }
    NativeVideoMediaOwnershipLifecycle(player, ownerKey, current, capture = { })
    LifecycleEventEffect(Lifecycle.Event.ON_PAUSE) { if (alive.get()) player.pause() }
    LaunchedEffect(generation, player) {
        if (alive.get() && boundGeneration != AppSessionStore.sessionGeneration.value) {
            player.pause(); player.stop(); player.clearMediaItems()
        }
    }
    DisposableEffect(player) { onDispose { alive.set(false); player.release() } }
    AndroidView(modifier = modifier.background(Color.Black), factory = { playerContext ->
        PlayerView(playerContext).apply { useController = true; this.player = player }
    }, update = { it.player = player })
}
