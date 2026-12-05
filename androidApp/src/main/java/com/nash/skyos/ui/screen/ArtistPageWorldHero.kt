package com.nash.skyos.ui.screen

import androidx.compose.runtime.remember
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
import androidx.compose.ui.semantics.contentDescription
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
    affiliation: com.nash.skyos.ui.model.ArtistAffiliation? = null,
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
                modifier = Modifier.align(Alignment.TopCenter).homeCinemaBleed()
                    .fillMaxWidth().height((photoHeight * 1.5f).dp),
            )
            // Fixed decoration bounds: expanded copy never stretches the photo's mask.
            key(artistName) {
                SkydownWorldPhoto(
                    world = SkydownAtmosphereWorld.Music,
                    artDirection = SkydownPhotoArtDirection.Portrait,
                    backgroundImageUrl = remoteImage,
                    modifier = Modifier.align(Alignment.TopCenter).homeCinemaBleed()
                        .fillMaxWidth().height(photoHeight.dp).skydownCinematicArrival(),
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
                if (metaLine.isNotBlank() || affiliation != null) Row(
                    horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    if (affiliation != null) ArtistAffiliationBadge(affiliation)
                    if (metaLine.isNotBlank()) Text(metaLine.uppercase(), style = com.nash.skyos.ui.theme.SkydownHeroEyebrowTextStyle,
                        letterSpacing = 3.sp, color = MaterialTheme.colorScheme.onSurfaceVariant)
                }
                if (stackedIdentity) {
                    Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingComfortable)) {
                        ArtistIdentityAvatar(profileImageUrl, artistName)
                        ArtistIdentityCopy(artistName, tagline, latestReleaseText, Modifier.fillMaxWidth(), remoteImage != null && !largeText)
                    }
                } else {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingComfortable),
                        verticalAlignment = Alignment.Bottom,
                    ) {
                        ArtistIdentityAvatar(profileImageUrl, artistName)
                        ArtistIdentityCopy(artistName, tagline, latestReleaseText, Modifier.weight(1f), remoteImage != null && !largeText)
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
    modifier: Modifier,
    usePosterTitle: Boolean,
) {
    Column(
        modifier = modifier,
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingDense),
    ) {
        // Name nie mitten im Wort umbrechen: größte Sedgwick-Stufe, die in eine Zeile passt (wie iOS).
        androidx.compose.foundation.layout.BoxWithConstraints(Modifier.fillMaxWidth()) {
            val measurer = androidx.compose.ui.text.rememberTextMeasurer()
            val widthPx = constraints.maxWidth
            val posterSize = remember(artistName, widthPx) {
                ArtistHeroNameSizes.steps.firstOrNull { size ->
                    measurer.measure(artistName, SkydownCinemaEditorialTextStyle.copy(fontSize = size.sp),
                        maxLines = 1, softWrap = false).size.width <= widthPx
                } ?: ArtistHeroNameSizes.steps.last()
            }
            Text(
                text = artistName,
                style = SkydownCinemaEditorialTextStyle.let { editorial ->
                    if (usePosterTitle) editorial.copy(fontSize = posterSize.sp, lineHeight = (posterSize * 1.12f).sp)
                    else editorial
                },
                color = MaterialTheme.colorScheme.onSurface,
                modifier = Modifier.semantics { heading() },
            )
        }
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

/** Bodoni-Stufen für den Künstlernamen im Foto-Hero (iOS: `ArtistHeroNameSizes`). */
internal object ArtistHeroNameSizes {
    val steps = listOf(SkydownCinemaTokens.heroTitleSize, 46f, 38f, 32f)
}


/** Kleines Original-Logo der Crew neben der Meta-Zeile. iOS: `ArtistAffiliationBadge` in `ArtistPageWorldHero.swift`. */
@Composable
private fun ArtistAffiliationBadge(affiliation: com.nash.skyos.ui.model.ArtistAffiliation) {
    val label = if (affiliation == com.nash.skyos.ui.model.ArtistAffiliation.Skydown) "Skydown" else "ZweiZwei"
    val semantics = Modifier.semantics { contentDescription = label }
    when (affiliation) {
        // Logo liegt auf Schwarz: kreisrund zuschneiden, damit nur das Siegel bleibt.
        com.nash.skyos.ui.model.ArtistAffiliation.Zweizwei -> androidx.compose.foundation.Image(
            painter = androidx.compose.ui.res.painterResource(R.drawable.zweizwei_brand_logo),
            contentDescription = null,
            contentScale = ContentScale.Crop,
            modifier = semantics.size(40.dp).clip(CircleShape),
        )
        // Skydown-Skyline ist dunkelblau und transparent: heller Kreis für den Dunkelmodus.
        com.nash.skyos.ui.model.ArtistAffiliation.Skydown -> Box(
            modifier = semantics.size(40.dp).clip(CircleShape).background(androidx.compose.ui.graphics.Color.White).padding(5.dp),
        ) {
            androidx.compose.foundation.Image(
                painter = androidx.compose.ui.res.painterResource(R.drawable.skydown_brand_logo),
                contentDescription = null,
                contentScale = ContentScale.Fit,
                modifier = Modifier.fillMaxSize(),
            )
        }
    }
}
