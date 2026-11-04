package com.nash.skyos.ui.component

import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.lifecycle.viewmodel.initializer
import androidx.lifecycle.viewmodel.viewModelFactory
import com.nash.skyos.data.AppSessionStore
import com.nash.skyos.ui.model.YouTubePlaybackSession
import com.nash.skyos.ui.viewmodel.YouTubePlaybackViewModel

val LocalYouTubePlaybackSession = staticCompositionLocalOf<YouTubePlaybackSession?> { null }

@Composable
fun rememberAppYouTubePlaybackSession(): YouTubePlaybackSession {
    val epoch by AppSessionStore.sessionGeneration.collectAsState()
    val owner: YouTubePlaybackViewModel = viewModel(key = "youtube.playback.checkpoints", factory = remember {
        viewModelFactory { initializer { YouTubePlaybackViewModel { AppSessionStore.sessionGeneration.value } } }
    })
    // The canonical getter also retires callbacks synchronously before this recomposition can occur.
    owner.session.bindCurrentAccount()
    return remember(owner, epoch) { owner.session }
}

@Composable
fun rememberYouTubePlaybackSession(): YouTubePlaybackSession =
    LocalYouTubePlaybackSession.current ?: rememberAppYouTubePlaybackSession()
