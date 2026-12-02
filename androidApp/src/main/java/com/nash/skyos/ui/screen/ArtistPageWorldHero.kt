package com.nash.skyos.ui.screen

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ArrowDownward
import androidx.compose.runtime.Composable
import androidx.compose.runtime.key
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import coil3.compose.AsyncImage
import com.nash.skyos.R
import com.nash.skyos.ui.component.BrandActionButton
import com.nash.skyos.ui.component.SkydownAtmosphereWorld
import com.nash.skyos.ui.component.SkydownCinemaTokens
import com.nash.skyos.ui.component.SkydownUiTokens
import com.nash.skyos.ui.component.SkydownWorldPhoto
import com.nash.skyos.ui.component.SkydownImageTintWash
import com.nash.skyos.ui.component.rememberSkydownImageTint
import com.nash.skyos.ui.component.SkydownPhotoArtDirection
import com.nash.skyos.ui.component.skydownCinematicArrival
import com.nash.skyos.ui.component.normalizedHeroComparisonText
import com.nash.skyos.ui.theme.SkydownCinemaEditorialTextStyle
import com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle

/** Decorative photograph and unmixed artist identity; footer actions remain independent. */
@Composable
internal fun ArtistPageWorldHero(
    metaLine: String,
    artistName: String,
    tagline: String,
    backgroundImageUrl: String?,
    profileImageUrl: String?,
    modifier: Modifier = Modifier,
    detail: String? = null,
    latestReleaseText: String? = null,
    onSurfaceClick: (() -> Unit)? = null,
    footer: @Composable ColumnScope.() -> Unit = {},
) {
    val largeText = LocalDensity.current.fontScale >= 1.5f
    val remoteImage = backgroundImageUrl?.trim()?.takeIf { it.isNotEmpty() }
    val visibleDetail = detail?.takeIf {
        it.isNotBlank() && it.normalizedHeroComparisonText().isNotEmpty() &&
            it.normalizedHeroComparisonText() != tagline.normalizedHeroComparisonText()
    }

    BoxWithConstraints(modifier = modifier.fillMaxWidth()) {
        val stackedIdentity = maxWidth < 360.dp || LocalDensity.current.fontScale >= 1.3f
        if (remoteImage != null) {
            val photoHeight = if (largeText) SkydownCinemaTokens.portraitPhotoAccessibleHeight
                else SkydownCinemaTokens.portraitPhotoHeight
            // Like Apple Music: the photograph's own tone colours the page beneath it.
            SkydownImageTintWash(
                tint = rememberSkydownImageTint(remoteImage),
                modifier = Modifier.fillMaxWidth().height((photoHeight * 1.5f).dp).align(Alignment.TopCenter),
            )
            // Fixed decoration bounds: expanded copy never stretches the photo's mask.
            key(artistName) {
                SkydownWorldPhoto(
                    world = SkydownAtmosphereWorld.Music,
                    artDirection = SkydownPhotoArtDirection.Portrait,
                    backgroundImageUrl = remoteImage,
                    modifier = Modifier
                        .fillMaxWidth()
                        .height((if (largeText) SkydownCinemaTokens.portraitPhotoAccessibleHeight
                            else SkydownCinemaTokens.portraitPhotoHeight).dp)
                        .align(Alignment.TopCenter).skydownCinematicArrival(),
                )
            }
        }
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = SkydownCinemaTokens.worldStagePadding.dp)
                // Artist photography recedes before the opaque identity/avatar reading plane.
                .padding(top = if (remoteImage != null) {
                    (if (largeText) SkydownCinemaTokens.portraitAccessibleReadingTop
                        else SkydownCinemaTokens.portraitReadingTop).dp
                } else SkydownCinemaTokens.worldStagePadding.dp,
                    bottom = SkydownCinemaTokens.worldStagePadding.dp),
            verticalArrangement = Arrangement.spacedBy(SkydownCinemaTokens.worldStageSpacing.dp),
        ) {
            Column(
                modifier = Modifier.fillMaxWidth(),
                verticalArrangement = Arrangement.spacedBy(SkydownCinemaTokens.worldStageSpacing.dp),
            ) {
                com.nash.skyos.ui.component.SkydownCinemaHorizon(world = SkydownAtmosphereWorld.Music)
                // SKYDOWN Deep: camera-slate meta line.
                if (metaLine.isNotBlank()) Text(metaLine.uppercase(), style = com.nash.skyos.ui.theme.SkydownHeroEyebrowTextStyle,
                    letterSpacing = 3.sp, color = MaterialTheme.colorScheme.onSurfaceVariant)
                if (stackedIdentity) {
                    Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingComfortable)) {
                        ArtistIdentityAvatar(profileImageUrl, artistName)
                        ArtistIdentityCopy(artistName, tagline, latestReleaseText, Modifier.fillMaxWidth())
                    }
                } else {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingComfortable),
                        verticalAlignment = Alignment.Bottom,
                    ) {
                        ArtistIdentityAvatar(profileImageUrl, artistName)
                        ArtistIdentityCopy(artistName, tagline, latestReleaseText, Modifier.weight(1f))
                    }
                }
                if (visibleDetail != null) {
                    Text(
                        text = visibleDetail,
                        style = MaterialTheme.typography.bodyLarge,
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                    )
                }
            }
            if (onSurfaceClick != null) {
                BrandActionButton(stringResource(R.string.artist_works_explore), onSurfaceClick,
                    MaterialTheme.colorScheme.primary, filled = false, icon = Icons.Default.ArrowDownward,
                    modifier = Modifier.fillMaxWidth().testTag("artist.works.explore"))
            }
            // No enclosing header click target or image mask around video/presence content.
            Column(modifier = Modifier.fillMaxWidth(), content = footer)
        }
    }
}

@Composable
private fun ArtistIdentityCopy(
    artistName: String,
    tagline: String,
    latestReleaseText: String?,
    modifier: Modifier = Modifier,
) {
    Column(
        modifier = modifier,
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingDense),
    ) {
        Text(
            text = artistName,
            style = SkydownCinemaEditorialTextStyle,
            color = MaterialTheme.colorScheme.onSurface,
            modifier = Modifier.semantics { heading() },
        )
        if (tagline.isNotBlank()) Text(
            text = tagline,
            style = MaterialTheme.typography.bodyMedium,
            fontWeight = FontWeight.SemiBold,
            color = MaterialTheme.colorScheme.onSurfaceVariant,
        )
        if (!latestReleaseText.isNullOrBlank()) {
            Text(
                text = latestReleaseText,
            style = SkydownBodyCaptionTextStyle,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
            )
        }
    }
}

@Composable
private fun ArtistIdentityAvatar(imageUrl: String?, artistName: String) {
    Box(
        modifier = Modifier
            .size(96.dp)
            .clip(CircleShape)
            .background(MaterialTheme.colorScheme.surface)
            .background(MaterialTheme.colorScheme.primary.copy(alpha = 0.16f))
            .clearAndSetSemantics {},
        contentAlignment = Alignment.Center,
    ) {
        Text(
            text = artistName.take(1).uppercase(),
            style = MaterialTheme.typography.headlineLarge,
            fontWeight = FontWeight.Black,
            color = MaterialTheme.colorScheme.primary,
        )
        imageUrl?.trim()?.takeIf { it.isNotEmpty() }?.let { remoteImage ->
            AsyncImage(
                model = remoteImage,
                contentDescription = null,
                contentScale = ContentScale.Crop,
                modifier = Modifier.fillMaxSize(),
            )
        }
    }
}
