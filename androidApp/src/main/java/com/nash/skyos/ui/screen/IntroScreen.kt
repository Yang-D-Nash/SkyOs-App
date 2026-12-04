package com.nash.skyos.ui.screen

import com.nash.skyos.ui.component.skydownPressable
import androidx.compose.ui.graphics.graphicsLayer
import android.net.Uri
import androidx.compose.foundation.background
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.layout.width
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Close
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.Alignment
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.viewinterop.AndroidView
import androidx.media3.common.AudioAttributes
import androidx.media3.common.C
import androidx.media3.common.MediaItem
import androidx.media3.common.PlaybackException
import androidx.media3.common.Player
import androidx.media3.exoplayer.ExoPlayer
import androidx.media3.ui.AspectRatioFrameLayout
import androidx.media3.ui.PlayerView
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.data.mediaAttributionContext
import kotlinx.coroutines.delay

private const val INTRO_PLAYBACK_FALLBACK_MILLIS = 30_000L

@androidx.media3.common.util.UnstableApi
@Composable
fun IntroScreen(
    onFinished: () -> Unit,
) {
    val context = LocalContext.current
    val playbackLifecycleState by androidx.lifecycle.compose.LocalLifecycleOwner.current.lifecycle.currentStateFlow.collectAsState()
    val mediaIsVisible = playbackLifecycleState.isAtLeast(androidx.lifecycle.Lifecycle.State.RESUMED)
    val mediaContext = remember(context) { context.mediaAttributionContext() }
    val currentOnFinished = rememberUpdatedState(onFinished)
    var hasFinished by remember { mutableStateOf(false) }
    val uri = remember(mediaContext) {
        Uri.parse("android.resource://${mediaContext.packageName}/${com.nash.skyos.R.raw.intro_launch}")
    }
    val player = remember(mediaContext, uri) {
        ExoPlayer.Builder(mediaContext).build().apply {
            setMediaItem(MediaItem.Builder().setMediaId("intro.launch").setUri(uri).build())
            setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(C.USAGE_MEDIA)
                    .setContentType(C.AUDIO_CONTENT_TYPE_MOVIE)
                    .build(),
                true,
            )
            volume = 1f
            setHandleAudioBecomingNoisy(true)
            playWhenReady = false
            repeatMode = ExoPlayer.REPEAT_MODE_OFF
            prepare()
        }
    }
    val alive = remember(player) { java.util.concurrent.atomic.AtomicBoolean(true) }
    var playbackRequested by rememberSaveable { mutableStateOf(true) }
    val currentIntroSource = { alive.get() && player.currentMediaItem?.mediaId == "intro.launch" &&
        player.currentMediaItem?.localConfiguration?.uri == uri }
    val finishOnce = remember(player, uri) {
        {
            if (currentIntroSource() && !hasFinished) {
                hasFinished = true
                playbackRequested = false
                player.pause()
                currentOnFinished.value()
            }
        }
    }
    com.nash.skyos.ui.component.OneShotMediaPlaybackLifecycle(player, uri, currentIntroSource, finishOnce)
    com.nash.skyos.ui.component.NativeVideoMediaOwnershipLifecycle(player, uri, currentIntroSource,
        capture = finishOnce, isMediaVisible = playbackRequested && mediaIsVisible)
    androidx.lifecycle.compose.LifecycleEventEffect(androidx.lifecycle.Lifecycle.Event.ON_PAUSE) { finishOnce() }

    DisposableEffect(player) {
        var disposed = false
        val listener = object : Player.Listener {
            override fun onPlaybackStateChanged(playbackState: Int) {
                if (!disposed && playbackState == Player.STATE_ENDED && player.playbackState == playbackState) {
                    finishOnce()
                }
            }

            override fun onPlayerError(error: PlaybackException) {
                if (!disposed && player.playerError === error) finishOnce()
            }
        }

        player.addListener(listener)
        onDispose {
            disposed = true
            alive.set(false)
            player.removeListener(listener)
            player.release()
        }
    }

    LaunchedEffect(player, mediaIsVisible, playbackRequested) {
        if (mediaIsVisible && playbackRequested) player.play() else {
            player.pause()
            if (!playbackRequested) finishOnce()
        }
    }

    LaunchedEffect(player) {
        delay(INTRO_PLAYBACK_FALLBACK_MILLIS)
        finishOnce()
    }

    Box(
        modifier = Modifier
            .fillMaxSize()
            .background(Color.Black),
    ) {
        AndroidView(
            modifier = Modifier.fillMaxSize(),
            factory = {
                PlayerView(it).apply {
                    useController = false
                    resizeMode = AspectRatioFrameLayout.RESIZE_MODE_ZOOM
                    this.player = player
                }
            },
        )

        Box(Modifier.fillMaxSize().background(Brush.verticalGradient(listOf(
            Color.Black.copy(alpha = 0.10f), Color.Transparent, Color.Black.copy(alpha = 0.18f),
        ))))

        // Schwebt nach dem ersten Bild weich herein statt hart dazustehen (iOS gleich); Reduce Motion = sofort.
        val closeReduceMotion = com.nash.skyos.ui.component.rememberSkydownReduceMotion()
        val closeVisible = androidx.compose.runtime.remember { androidx.compose.animation.core.Animatable(if (closeReduceMotion) 1f else 0f) }
        androidx.compose.runtime.LaunchedEffect(Unit) {
            if (!closeReduceMotion) closeVisible.animateTo(1f,
                androidx.compose.animation.core.tween(500, delayMillis = 600, easing = androidx.compose.animation.core.FastOutSlowInEasing))
        }
        val closeInteraction = androidx.compose.runtime.remember { androidx.compose.foundation.interaction.MutableInteractionSource() }
        TextButton(
            onClick = finishOnce,
            interactionSource = closeInteraction,
            colors = ButtonDefaults.textButtonColors(containerColor = Color.Black.copy(alpha = 0.46f),
                contentColor = Color.White.copy(alpha = 0.94f)),
            modifier = Modifier
                .align(Alignment.TopEnd)
                .safeDrawingPadding()
                .padding(top = 8.dp, end = 12.dp)
                .graphicsLayer { alpha = closeVisible.value; translationY = (1f - closeVisible.value) * -10f * density }
                .skydownPressable(closeInteraction)
                .heightIn(min = 48.dp)
                .testTag("launch.intro.close"),
        ) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Icon(Icons.Default.Close, contentDescription = null)
                Spacer(Modifier.width(6.dp))
                Text(text = stringResource(R.string.common_close))
            }
        }
    }
}
