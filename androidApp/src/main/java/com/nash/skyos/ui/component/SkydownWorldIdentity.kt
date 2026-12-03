package com.nash.skyos.ui.component

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.AutoAwesome
import androidx.compose.material.icons.filled.ChatBubbleOutline
import androidx.compose.material.icons.filled.Home
import androidx.compose.material.icons.filled.MusicNote
import androidx.compose.material.icons.filled.PersonOutline
import androidx.compose.material.icons.filled.PlayCircleOutline
import androidx.compose.material.icons.filled.ShoppingBag
import androidx.compose.material.icons.filled.Tune
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.unit.dp

/** A second orientation cue beside a readable section name, never a status or an action. */
internal val SkydownAtmosphereWorld.orientationSymbol: ImageVector get() = when (this) {
    SkydownAtmosphereWorld.Home -> Icons.Default.Home
    SkydownAtmosphereWorld.Music -> Icons.Default.MusicNote
    SkydownAtmosphereWorld.Video -> Icons.Default.PlayCircleOutline
    SkydownAtmosphereWorld.Shop -> Icons.Default.ShoppingBag
    SkydownAtmosphereWorld.Intelligence -> Icons.Default.AutoAwesome
    SkydownAtmosphereWorld.Administration -> Icons.Default.Tune
    SkydownAtmosphereWorld.Connection -> Icons.Default.ChatBubbleOutline
    SkydownAtmosphereWorld.Identity -> Icons.Default.PersonOutline
}

internal object SkydownWorldIdentityTokens {
    const val symbolSize = 18f
    const val symbolSlot = 24f
    const val horizonHeight = 12f
}

/** Only editorial entry gets a finite light cue. Editing stays still and task-focused. */
@Composable
@Suppress("UNUSED_PARAMETER")
internal fun SkydownWorldEntryLight(key: Color, role: SkydownWorldHeaderRole) {
    // A static neutral rule beside the section name: print, not prototype. No colour gradient, no animation.
    val ink = androidx.compose.material3.MaterialTheme.colorScheme.onSurface
    val editorial = role == SkydownWorldHeaderRole.Editorial
    Box(Modifier.height(SkydownWorldIdentityTokens.horizonHeight.dp), contentAlignment = Alignment.Center) {
        Box(Modifier.width((if (editorial) SkydownWorldHeaderTokens.lineWidth else SkydownWorldHeaderTokens.workspaceLineWidth).dp)
            .height(1.dp).background(ink.copy(alpha = if (editorial) 0.55f else 0.30f)))
    }
}
