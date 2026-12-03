package com.nash.skyos.ui.component

import androidx.annotation.DrawableRes
import androidx.compose.foundation.Image
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.nash.skyos.ui.theme.SkydownHeroEyebrowTextStyle
import com.nash.skyos.ui.theme.SkydownSectionTitleTextStyle

/** Photo-led content dissolves into its screen's light world, never a separate card. */
@Composable
fun SkydownWorldHeroStage(
    eyebrow: String,
    title: String,
    subtitle: String,
    modifier: Modifier = Modifier,
    world: SkydownAtmosphereWorld = SkydownAtmosphereWorld.Home,
    artDirection: SkydownPhotoArtDirection = SkydownPhotoArtDirection.World,
    detail: String? = null,
    backgroundImageUrl: String? = null,
    @DrawableRes backgroundImageRes: Int? = null,
    marks: List<BrandArtwork> = emptyList(),
    topContentPadding: Dp = 0.dp,
    onSurfaceClick: (() -> Unit)? = null,
    footer: @Composable ColumnScope.() -> Unit = {},
) {
    val large = LocalDensity.current.fontScale >= 1.5f
    val colorScheme = MaterialTheme.colorScheme
    val headerInteraction = remember { MutableInteractionSource() }
    val shouldShowEyebrow = eyebrow.isNotBlank() && !title.startsWith(eyebrow, ignoreCase = true)
    val visibleDetail = detail?.takeIf {
        it.isNotBlank() && it.normalizedHeroComparisonText().isNotEmpty() &&
            it.normalizedHeroComparisonText() != subtitle.normalizedHeroComparisonText()
    }
    // Video world: the viewfinder replaces the small brand tile on the photo (no clutter in the corner).
    val primaryMark = marks.firstOrNull()?.takeIf { world != SkydownAtmosphereWorld.Video }

    Box(modifier = modifier.fillMaxWidth()) {
        // Fixed decorative bounds: longer Owner copy and larger text cannot stretch the photo.
        SkydownWorldPhoto(
            world = world,
            artDirection = artDirection,
            backgroundImageUrl = backgroundImageUrl,
            imageRes = backgroundImageRes,
            modifier = Modifier
                .fillMaxWidth()
                .height((if (large) SkydownCinemaTokens.heroPhotoAccessibleHeight
                    else SkydownCinemaTokens.heroPhotoHeight).dp)
                .align(Alignment.TopCenter).skydownWorldPhotoBleed().skydownCinematicArrival(),
        )
        // SKYDOWN Deep: the film world looks through a viewfinder.
        if (world == SkydownAtmosphereWorld.Video) SkydownCameraHUD(
            Modifier.fillMaxWidth().height((if (large) SkydownCinemaTokens.heroPhotoAccessibleHeight
                else SkydownCinemaTokens.heroPhotoHeight).dp).align(Alignment.TopCenter),
            showsFormat = false,
        )
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = SkydownCinemaTokens.worldStagePadding.dp)
                .padding(top = SkydownCinemaTokens.worldStagePadding.dp + topContentPadding,
                    bottom = SkydownCinemaTokens.worldStagePadding.dp),
            verticalArrangement = Arrangement.spacedBy(SkydownCinemaTokens.worldStageSpacing.dp),
        ) {
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .then(
                        if (onSurfaceClick != null) {
                            Modifier
                                .skydownPressable(headerInteraction)
                                .clickable(
                                    interactionSource = headerInteraction,
                                    indication = null,
                                    role = Role.Button,
                                    onClick = onSurfaceClick,
                                )
                        } else Modifier,
                    ),
                verticalArrangement = Arrangement.spacedBy(SkydownCinemaTokens.worldStageSpacing.dp),
            ) {
                Spacer(Modifier.height((if (large) SkydownCinemaTokens.heroAccessibleImageRoom
                    else SkydownCinemaTokens.heroImageRoom).dp))
                Box(Modifier.size(width = SkydownCinemaTokens.worldLogoWidth.dp,
                    height = SkydownCinemaTokens.worldLogoHeight.dp)) {
                    if (primaryMark != null) Image(
                        painter = painterResource(primaryMark.drawableRes),
                        contentDescription = null,
                        contentScale = ContentScale.Fit,
                        modifier = Modifier.size(
                            width = SkydownCinemaTokens.worldLogoWidth.dp,
                            height = SkydownCinemaTokens.worldLogoHeight.dp,
                        ),
                    )
                }
                SkydownCinemaHorizon(world = world)
                if (shouldShowEyebrow) {
                    Text(
                        text = eyebrow.uppercase(),
                        style = SkydownHeroEyebrowTextStyle,
                        color = colorScheme.onSurfaceVariant,
                    )
                }
                Text(
                    text = title,
                    style = SkydownSectionTitleTextStyle.copy(
                        fontFamily = androidx.compose.ui.text.font.FontFamily(androidx.compose.ui.text.font.Font(
                            com.nash.skyos.R.font.sky_bodoni_display_bold, FontWeight.Bold)),
                        fontWeight = FontWeight.Bold,
                        fontSize = SkydownCinemaTokens.heroTitleSize.sp,
                        lineHeight = (SkydownCinemaTokens.heroTitleSize * 1.04f).sp,
                        letterSpacing = (-SkydownCinemaTokens.heroTitleSize * 0.01f).sp,
                    ),
                    color = colorScheme.onSurface,
                    modifier = Modifier.semantics { heading() },
                )
                Text(
                    text = subtitle,
                    style = MaterialTheme.typography.bodyLarge.copy(
                        fontSize = 18.5.sp,
                        lineHeight = 25.sp,
                        fontWeight = FontWeight.SemiBold,
                    ),
                    color = colorScheme.onSurfaceVariant,
                )
                if (visibleDetail != null) {
                    Text(text = visibleDetail, style = MaterialTheme.typography.bodyLarge, color = colorScheme.onSurfaceVariant)
                }
            }
            // The surface action never wraps the footer's independent navigation buttons.
            Column(modifier = Modifier.fillMaxWidth()) {
                footer()
            }
        }
    }
}
