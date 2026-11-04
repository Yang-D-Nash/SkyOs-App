package com.nash.skyos.data.music

import androidx.media3.common.Player
import com.nash.skyos.ui.model.NativeVideoPositionSource

/** Main-thread read adapter. Call capture before releasing/replacing the actual player item. */
class AndroidNativeVideoPositionSource(private val player: Player) : NativeVideoPositionSource {
    override fun workID(): String? = player.currentMediaItem?.mediaId
    override fun source(): String? = player.currentMediaItem?.localConfiguration?.uri?.toString()
    override fun positionMillis(): Long = player.currentPosition
    override fun completed(): Boolean = player.playbackState == Player.STATE_ENDED
}
