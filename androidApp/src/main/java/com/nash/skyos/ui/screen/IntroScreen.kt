package com.nash.skyos.ui.screen

import android.net.Uri
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.statusBarsPadding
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
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.Alignment
import androidx.compose.ui.graphics.Color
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
    val mediaIsVisible = playbackLifecycleState.isAtLeast(androidx.lifecycle.Lifecycle.State.STARTED)
    val mediaContext = remember(context) { context.mediaAttributionContext() }
    val currentOnFinished = rememberUpdatedState(onFinished)
    var hasFinished by remember { mutableStateOf(false) }
    val uri = remember(mediaContext) {
        Uri.parse("android.resource://${mediaContext.packageName}/${com.nash.skyos.R.raw.intro_launch}")
    }
    val player = remember(mediaContext, uri) {
        ExoPlayer.Builder(mediaContext).build().apply {
            setMediaItem(MediaItem.fromUri(uri))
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
    val finishOnce = remember(currentOnFinished.value) {
        {
            if (!hasFinished) {
                hasFinished = true
                currentOnFinished.value()
            }
        }
    }

    DisposableEffect(player) {
        val listener = object : Player.Listener {
            override fun onPlaybackStateChanged(playbackState: Int) {
                if (playbackState == Player.STATE_ENDED) {
                    finishOnce()
                }
            }

            override fun onPlayerError(error: PlaybackException) {
                finishOnce()
            }
        }

        player.addListener(listener)
        onDispose {
            player.removeListener(listener)
            player.release()
        }
    }

    LaunchedEffect(player, mediaIsVisible) {
        if (mediaIsVisible) player.play() else player.pause()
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

        TextButton(
            onClick = finishOnce,
            modifier = Modifier
                .align(Alignment.TopEnd)
                .statusBarsPadding()
                .padding(top = 8.dp, end = 12.dp)
                .testTag("launch.intro.close"),
        ) {
            Text(
                text = stringResource(R.string.common_close),
                color = Color.White,
            )
        }
    }
}
