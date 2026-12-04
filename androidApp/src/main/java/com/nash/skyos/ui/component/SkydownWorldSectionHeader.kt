package com.nash.skyos.ui.component

import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.graphics.Brush
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.snap
import androidx.compose.animation.core.tween
import androidx.compose.ui.graphics.Shadow
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.nash.skyos.ui.theme.SkydownHeroEyebrowTextStyle
import com.nash.skyos.ui.theme.SkydownSectionTitleTextStyle
import com.nash.skyos.ui.theme.skydownIsDarkPalette

enum class SkydownWorldHeaderRole { Editorial, Workspace }

internal object SkydownWorldHeaderTokens {
    const val padding = 20f
    const val spacing = 12f
    const val eyebrowSpacing = 8f
    const val lineWidth = 44f
    const val lineHeight = 3f
    const val titleShadow = 4f
    const val titleOffset = 2f
    const val workspacePadding = 16f
    const val workspaceSpacing = 8f
    const val workspaceLineWidth = 24f
    const val workspaceTitleSize = 18.5f
    // SKYDOWN Deep: every feature owns a hero place — a softly lit, rounded stage.
    const val heroMinHeight = 200f
    const val workspaceHeroMinHeight = 136f
    const val lightCenterX = 0.66f
    const val lightRadiusScale = 0.5f
}

/** A transparent orientation layer. Controls and messages keep their own reading planes. */
@Composable
fun SkydownWorldSectionHeader(section: String, title: String, message: String,
    world: SkydownAtmosphereWorld, modifier: Modifier = Modifier, titleTestTag: String? = null,
    role: SkydownWorldHeaderRole = SkydownWorldHeaderRole.Editorial,
    flush: Boolean = false,
    content: (@Composable ColumnScope.() -> Unit)? = null) {
    val scheme = MaterialTheme.colorScheme
    val dark = scheme.skydownIsDarkPalette()
    val reduceMotion = rememberSkydownReduceMotion()
    val workspace = role == SkydownWorldHeaderRole.Workspace
    val spacing = if (workspace) SkydownWorldHeaderTokens.workspaceSpacing else SkydownWorldHeaderTokens.spacing
    val key by animateColorAsState(world.palette(dark).key,
        if (reduceMotion) snap() else tween(SkydownMotionTokens.dockSelectionDurationMillis, easing = SkydownStandardEasing),
        label = "worldHeaderLight")
    Column(modifier.fillMaxWidth()
        .heightIn(min = (if (workspace) SkydownWorldHeaderTokens.workspaceHeroMinHeight else SkydownWorldHeaderTokens.heroMinHeight).dp)
        .drawBehind {
            // Fade to zero before the header edges so the surrounding world stays continuous.
            val center = Offset(size.width * SkydownWorldHeaderTokens.lightCenterX, size.height * 0.5f)
            val radius = minOf(
                size.width - center.x,
                size.height * SkydownWorldHeaderTokens.lightRadiusScale,
            ).coerceAtLeast(1f)
            drawCircle(
                brush = Brush.radialGradient(
                    listOf(key.copy(alpha = if (dark) 0.24f else 0.14f), Color.Transparent),
                    center = center,
                    radius = radius,
                ),
                radius = radius,
                center = center,
            )
        }
        // flush = keine eigene Seitenkante: Text bündig mit dem Inhalt darunter (Einstellungen, wie iOS).
        .padding(horizontal = if (flush) 0.dp else (if (workspace) SkydownWorldHeaderTokens.workspacePadding else SkydownWorldHeaderTokens.padding).dp,
            vertical = (if (workspace) SkydownWorldHeaderTokens.workspacePadding else SkydownWorldHeaderTokens.padding).dp),
        verticalArrangement = Arrangement.spacedBy(spacing.dp, Alignment.Bottom)) {
        Row(verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(SkydownWorldHeaderTokens.eyebrowSpacing.dp)) {
            Icon(world.orientationSymbol, contentDescription = null, tint = scheme.onSurfaceVariant,
                modifier = Modifier.size(SkydownWorldIdentityTokens.symbolSlot.dp)
                    .padding(((SkydownWorldIdentityTokens.symbolSlot - SkydownWorldIdentityTokens.symbolSize) / 2).dp))
            SkydownWorldEntryLight(key = key, role = role)
            Text(section, style = SkydownHeroEyebrowTextStyle.copy(fontSize = 13.sp,
                fontWeight = FontWeight.SemiBold, letterSpacing = 2.4.sp), color = scheme.onSurfaceVariant,
                modifier = Modifier.weight(1f))
        }
        val titleStyle = if (workspace) SkydownSectionTitleTextStyle
            else com.nash.skyos.ui.theme.SkydownCinemaEditorialTextStyle
        Text(title, style = titleStyle.copy(shadow = with(LocalDensity.current) {
            Shadow(Color.Black.copy(alpha = if (!workspace && dark) 0.28f else 0f),
                Offset(0f, SkydownWorldHeaderTokens.titleOffset.dp.toPx()), SkydownWorldHeaderTokens.titleShadow.dp.toPx())
        }), color = scheme.onSurface,
            modifier = Modifier.semantics { heading() }.then(
                if (titleTestTag == null) Modifier else Modifier.testTag(titleTestTag)))
        if (message.isNotBlank()) Text(message, style = MaterialTheme.typography.bodyLarge, color = scheme.onSurfaceVariant)
        if (content != null) Column(Modifier.fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(spacing.dp),
            content = content)
    }
}
