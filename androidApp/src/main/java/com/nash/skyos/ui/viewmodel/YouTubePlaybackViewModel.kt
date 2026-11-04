package com.nash.skyos.ui.viewmodel

import androidx.lifecycle.ViewModel
import com.nash.skyos.ui.model.YouTubePlaybackSession

/** One bounded RAM owner at Activity scope; recreating a Dialog does not recreate its checkpoints. */
class YouTubePlaybackViewModel(currentEpoch: () -> Long) : ViewModel() {
    val session = YouTubePlaybackSession(currentEpoch)
}
