package com.nash.skyos.ui.component

import androidx.compose.runtime.Composable
import androidx.media3.common.Player

/** Explicit films are one-shot and disarm on system interruption; ambient entries keep their existing behavior. */
@Composable
internal fun ArtistHeroPlaybackLifecycle(player: Player, explicit: Boolean, ownerKey: Any = player,
    isCurrent: () -> Boolean = { true }, onStopped: () -> Unit) {
    if (explicit) OneShotMediaPlaybackLifecycle(player, ownerKey, isCurrent, onStopped)
}
