package com.nash.skyos.ui.component

import androidx.annotation.DrawableRes
import androidx.annotation.StringRes
import androidx.compose.animation.core.animateDpAsState
import androidx.compose.animation.core.snap
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.IntrinsicSize
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.sizeIn
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.HourglassEmpty
import androidx.compose.material.icons.automirrored.filled.ArrowForward
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawWithContent
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.compositeOver
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import coil3.compose.AsyncImage
import com.nash.skyos.R
import com.nash.skyos.ui.model.SkydownActionPhase
import com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle
import com.nash.skyos.ui.theme.SkydownCardTitleTextStyle
import com.nash.skyos.ui.theme.SkydownCompactHeroTitleTextStyle
import com.nash.skyos.ui.theme.SkydownEditorialCaptionTextStyle
import com.nash.skyos.ui.theme.SkydownHeroEyebrowTextStyle
import com.nash.skyos.ui.theme.SkydownHeroSubtitleTextStyle
import com.nash.skyos.ui.theme.SkydownHeroTitleTextStyle
import com.nash.skyos.ui.theme.skydownCardBackground
import com.nash.skyos.ui.theme.skydownCinematicShadow
import com.nash.skyos.ui.theme.skydownIsDarkPalette
import com.nash.skyos.ui.theme.skydownLuminanceLift
import com.nash.skyos.ui.theme.skydownSecondaryBackground
import com.nash.skyos.ui.theme.skydownSecondaryText
import com.nash.skyos.ui.theme.skydownText
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.role
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.stateDescription
import java.util.Locale

enum class BrandArtwork(
    @param:DrawableRes val drawableRes: Int,
    @param:StringRes val labelRes: Int,
) {
    System(
        drawableRes = R.drawable.sky22_brand_logo,
        labelRes = R.string.brand_system_name,
    ),
    Sky22(
        drawableRes = R.drawable.sky22_brand_logo,
        labelRes = R.string.brand_music_name,
    ),
    Skydown(
        drawableRes = R.drawable.skydown_brand_logo,
        labelRes = R.string.brand_product_name,
    ),
    Zweizwei(
        drawableRes = R.drawable.zweizwei_brand_logo,
        labelRes = R.string.brand_music_name,
    ),
    Combined(
        drawableRes = R.drawable.skydown_x22_brand_logo,
        labelRes = R.string.brand_merch_name,
    ),
}

@Composable
fun BrandHeroCard(
    eyebrow: String,
    title: String,
    subtitle: String,
    modifier: Modifier = Modifier,
    detail: String? = null,
    backgroundImageUrl: String? = null,
    @DrawableRes backgroundImageRes: Int? = null,
    accent: Color = MaterialTheme.colorScheme.primary,
    secondaryAccent: Color = MaterialTheme.colorScheme.secondary,
    marks: List<BrandArtwork> = emptyList(),
    compactVisualDensity: Boolean = false,
    /** Flache Unterkante, kein Karten-Schatten — für Home-Gesamtraum. */
    immersive: Boolean = false,
    /** Volle Header-Buehne statt Card im gepolsterten Scroll-Stack. */
    edgeToEdge: Boolean = false,
    cinematic: Boolean = false,
    signatureTitle: Boolean = false,
    /** Zusaetzlicher Abstand fuer Inhalte, wenn die Buehne hinter eine transparente Topbar laeuft. */
    topContentPadding: Dp = 0.dp,
    /** Tap auf Titelzeile (ohne Footer mit Pills) — gleiche Fläche wie iOS `onSurfaceTap`. */
    onSurfaceClick: (() -> Unit)? = null,
    world: SkydownAtmosphereWorld? = null,
    editorialCinema: Boolean = false,
    blendsWithWorld: Boolean = false,
    artDirection: SkydownPhotoArtDirection = SkydownPhotoArtDirection.World,
    footer: @Composable ColumnScope.() -> Unit = {},
) {
    if (editorialCinema || (blendsWithWorld && (!backgroundImageUrl.isNullOrBlank() || backgroundImageRes != null))) {
        SkydownWorldHeroStage(
            world = world ?: SkydownAtmosphereWorld.Home,
            artDirection = artDirection,
            eyebrow = eyebrow,
            title = title,
            subtitle = subtitle,
            modifier = modifier,
            detail = detail,
            backgroundImageUrl = backgroundImageUrl,
            backgroundImageRes = backgroundImageRes,
            marks = marks,
            topContentPadding = topContentPadding,
            onSurfaceClick = onSurfaceClick,
            footer = footer,
        )
        return
    }
    val autoCompactDensity = compactVisualDensity || rememberUsesCompactVisualDensity()
    val colorScheme = MaterialTheme.colorScheme
    val r = SkydownUiTokens.heroCornerRadius
    val shape = when {
        edgeToEdge -> RoundedCornerShape(r)
        immersive -> RoundedCornerShape(topStart = r, topEnd = r, bottomStart = 0.dp, bottomEnd = 0.dp)
        else -> RoundedCornerShape(r)
    }
    val remoteImage = backgroundImageUrl?.trim()?.takeIf { it.isNotEmpty() }
    val hasBackgroundImage = remoteImage != null || backgroundImageRes != null
    val titleColor = if (hasBackgroundImage) Color.White else colorScheme.skydownText()
    val subtitleColor = if (hasBackgroundImage) {
        Color.White.copy(alpha = 0.84f)
    } else {
        colorScheme.skydownSecondaryText().copy(alpha = 0.96f)
    }
    val detailColor = if (hasBackgroundImage) {
        Color.White.copy(alpha = 0.86f)
    } else {
        colorScheme.skydownText().copy(alpha = 0.86f)
    }
    val contentHorizontalPadding = if (autoCompactDensity) SkydownUiTokens.heroCompactHorizontalPadding else SkydownUiTokens.heroPadding
    val contentVerticalPadding = if (autoCompactDensity) SkydownUiTokens.heroCompactVerticalPadding else SkydownUiTokens.heroPadding + SkydownUiTokens.stackSpacingSingle
    val contentSpacing = if (autoCompactDensity) SkydownUiTokens.heroCompactContentSpacing else SkydownUiTokens.heroContentSpacing
    val eyebrowStyle = SkydownHeroEyebrowTextStyle
    val titleStyle = if (cinematic && signatureTitle) SkydownHeroTitleTextStyle.copy(fontSize = 52.sp, lineHeight = 56.sp)
        else if (autoCompactDensity) SkydownCompactHeroTitleTextStyle else SkydownHeroTitleTextStyle
    val subtitleStyle = if (cinematic) SkydownHeroSubtitleTextStyle.copy(fontSize = 18.5.sp, lineHeight = 25.sp)
        else SkydownHeroSubtitleTextStyle
    val detailStyle = SkydownEditorialCaptionTextStyle
    val isDarkPalette = colorScheme.skydownIsDarkPalette()
    // Decorative room light must not replace semantic text/action colors.
    val sceneKey = world?.palette(isDarkPalette)?.key ?: accent
    val sceneRim = world?.palette(isDarkPalette)?.rim ?: secondaryAccent
    val shouldShowEyebrow = eyebrow.isNotBlank() && !title.startsWith(eyebrow, ignoreCase = true)
    val normalizedSubtitle = subtitle.normalizedHeroComparisonText()
    val normalizedDetail = detail?.normalizedHeroComparisonText().orEmpty()
    val shouldShowDetail = !detail.isNullOrBlank() &&
        normalizedDetail.isNotEmpty() &&
        normalizedDetail != normalizedSubtitle
    val heroTextShadow = if (hasBackgroundImage) {
        androidx.compose.ui.graphics.Shadow(
            color = Color.Black.copy(alpha = if (isDarkPalette) 0.34f else 0.28f),
            offset = Offset(0f, 8f),
            blurRadius = 22f,
        )
    } else {
        null
    }
    val surfaceHeaderInteraction = remember { MutableInteractionSource() }
    Box(modifier = modifier.fillMaxWidth().skydownArrivalLight(shape = shape, accent = accent, topOnly = immersive)) {
        val stageModifier = Modifier.fillMaxWidth()

        Box(
            modifier = stageModifier
                .then(
                    if (immersive) {
                        Modifier
                    } else {
                        Modifier.shadow(
                            elevation = when {
                                edgeToEdge -> if (autoCompactDensity) SkydownUiTokens.elevationRaised else SkydownUiTokens.elevationHeroEdge
                                autoCompactDensity -> SkydownUiTokens.elevationHeroCompact
                                else -> SkydownUiTokens.elevationHero
                            },
                            shape = shape,
                            ambientColor = colorScheme.skydownCinematicShadow().copy(alpha = if (isDarkPalette) 0.36f else 0.16f),
                            spotColor = colorScheme.skydownCinematicShadow().copy(alpha = if (isDarkPalette) 0.32f else 0.16f),
                        )
                    },
                )
                .clip(shape)
                .drawWithContent {
                    // Opaque stage, then separate light planes: the canvas cannot wash out this reading surface.
                    val baseBrush = Brush.linearGradient(
                        colors = listOf(
                            colorScheme.skydownCardBackground().copy(alpha = 1f),
                            colorScheme.skydownSecondaryBackground().copy(alpha = 1f),
                            (if (isDarkPalette) colorScheme.background else colorScheme.skydownCardBackground()).copy(alpha = 1f),
                        ),
                        start = Offset(size.width * 0.08f, 0f),
                        end = Offset(size.width, size.height),
                    )
                    val keyLight = Brush.radialGradient(
                        colors = listOf(
                            sceneKey.copy(alpha = if (isDarkPalette) 0.24f else 0.14f),
                            sceneRim.copy(alpha = if (isDarkPalette) 0.06f else 0.03f),
                            Color.Transparent,
                        ),
                        center = Offset(size.width * 0.96f, size.height * 0.02f),
                        radius = size.width * 0.92f,
                    )
                    val edgeLight = Brush.verticalGradient(
                        colors = listOf(
                            colorScheme.skydownLuminanceLift().copy(alpha = if (isDarkPalette) 0.09f else 0.24f),
                            Color.Transparent,
                            colorScheme.skydownCinematicShadow().copy(alpha = if (isDarkPalette) 0.20f else 0.04f),
                        ),
                        endY = size.height,
                    )

                    drawRect(baseBrush)
                    drawRect(Brush.linearGradient(
                        0f to Color.Transparent,
                        0.54f to Color.Transparent,
                        0.545f to sceneKey.copy(alpha = if (isDarkPalette) 0.22f else 0.10f),
                        1f to sceneRim.copy(alpha = if (isDarkPalette) 0.12f else 0.06f),
                        start = Offset.Zero,
                        end = Offset(size.width, size.height),
                    ))
                    drawRect(keyLight)
                    drawRect(edgeLight)
                    drawContent()
                }
                .then(
                    if (immersive) {
                        Modifier
                    } else {
                        Modifier.border(
                            width = if (edgeToEdge) SkydownUiTokens.elevationFineHairline else SkydownUiTokens.elevationBrandBorder,
                            brush = Brush.linearGradient(
                                colors = listOf(
                                    colorScheme.skydownLuminanceLift().copy(alpha = if (isDarkPalette) 0.48f else 0.90f),
                                    accent.copy(alpha = if (isDarkPalette) 0.42f else 0.26f),
                                    colorScheme.skydownCinematicShadow().copy(alpha = if (isDarkPalette) 0.64f else 0.22f),
                                ),
                            ),
                            shape = shape,
                        )
                    },
                ),
        ) {
            if (hasBackgroundImage) {
                Box(
                    modifier = Modifier
                        .matchParentSize()
                        .clip(shape)
                        .background(Color.Black),
                ) {
                    AsyncImage(
                        model = remoteImage ?: backgroundImageRes,
                        placeholder = backgroundImageRes?.let { painterResource(it) },
                        error = backgroundImageRes?.let { painterResource(it) },
                        contentDescription = null,
                        modifier = Modifier.matchParentSize(),
                        contentScale = ContentScale.Crop,
                    )
                }

            Box(
                modifier = Modifier
                    .matchParentSize()
                    .background(
                        Brush.linearGradient(
                            colors = listOf(
                                Color.White.copy(alpha = 0.10f),
                                Color.Black.copy(alpha = 0.08f),
                                accent.copy(alpha = if (isDarkPalette) 0.08f else 0.07f),
                                secondaryAccent.copy(alpha = if (isDarkPalette) 0.06f else 0.05f),
                            ),
                            start = Offset.Zero,
                            end = Offset.Infinite,
                        ),
                    ),
            )

            if (cinematic) {
                SkydownCinemaScrim(secondaryAccent, Modifier.matchParentSize())
                SkydownCinemaFrame(accent, Modifier.matchParentSize())
            } else Box(
                modifier = Modifier
                    .matchParentSize()
                    .background(Color.Black.copy(alpha = 0.45f)),
            )

            Box(
                modifier = Modifier
                    .matchParentSize()
                    .background(
                        Brush.radialGradient(
                            colors = listOf(
                                Color.White.copy(alpha = if (isDarkPalette) 0.08f else 0.14f),
                                accent.copy(alpha = if (isDarkPalette) 0.08f else 0.10f),
                                Color.Transparent,
                            ),
                            center = Offset.Zero,
                            radius = 980f,
                        ),
                    ),
            )
        }

        Column(
            modifier = Modifier
                .padding(horizontal = contentHorizontalPadding)
                .padding(top = contentVerticalPadding + topContentPadding, bottom = contentVerticalPadding),
            verticalArrangement = Arrangement.spacedBy(contentSpacing),
        ) {
            if (cinematic && hasBackgroundImage) {
                androidx.compose.foundation.layout.Spacer(Modifier.height(
                    (if (androidx.compose.ui.platform.LocalDensity.current.fontScale >= 1.5f)
                        SkydownCinemaTokens.accessibleBreathingRoom
                    else SkydownCinemaTokens.imageBreathingRoom).dp))
            }
            Box(modifier = Modifier.fillMaxWidth()) {
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .then(
                            if (onSurfaceClick != null) {
                                Modifier
                                    .skydownPressable(surfaceHeaderInteraction)
                                    .clickable(
                                        interactionSource = surfaceHeaderInteraction,
                                        indication = null,
                                        role = Role.Button,
                                        onClick = onSurfaceClick,
                                    )
                            } else {
                                Modifier
                            },
                        ),
                    horizontalArrangement = Arrangement.spacedBy(if (autoCompactDensity) SkydownUiTokens.stackSpacingPill else SkydownUiTokens.stackSpacingRelaxed),
                    verticalAlignment = Alignment.Top,
                ) {
                    Column(
                        modifier = Modifier.weight(1f),
                        verticalArrangement = Arrangement.spacedBy(if (autoCompactDensity) SkydownUiTokens.stackSpacingDense else SkydownUiTokens.stackSpacingMicro),
                    ) {
                        Row(
                            horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
                            verticalAlignment = Alignment.CenterVertically,
                        ) {
                            if (autoCompactDensity) marks.firstOrNull()?.let { mark ->
                                Image(painterResource(mark.drawableRes), contentDescription = null,
                                    contentScale = ContentScale.Fit, modifier = Modifier.size(32.dp))
                            }
                            if (shouldShowEyebrow) {
                                Text(
                                    text = eyebrow.uppercase(),
                                    style = if (heroTextShadow != null) eyebrowStyle.copy(shadow = heroTextShadow) else eyebrowStyle,
                                    color = if (hasBackgroundImage) Color.White.copy(alpha = 0.92f) else accent,
                                    modifier = Modifier.weight(1f),
                                )
                            }
                            Box(
                                modifier = Modifier
                                    .width(if (autoCompactDensity) SkydownUiTokens.heroCompactMarkSize else SkydownUiTokens.heroMarkSize)
                                    .height(SkydownUiTokens.heroRuleHeight)
                                    .background(
                                        Brush.horizontalGradient(
                                            colors = listOf(
                                                Color.White.copy(alpha = if (isDarkPalette) 0.34f else 0.80f),
                                                accent.copy(alpha = 0.86f),
                                                secondaryAccent.copy(alpha = 0.30f),
                                            ),
                                        ),
                                        shape = RoundedCornerShape(SkydownUiTokens.fullCapsuleRadius),
                                    ),
                            )
                        }
                        Text(
                            text = title,
                            style = if (heroTextShadow != null) titleStyle.copy(shadow = heroTextShadow) else titleStyle,
                            color = titleColor,
                            modifier = Modifier.semantics { heading() },
                        )
                        Text(
                            text = subtitle,
                            style = if (heroTextShadow != null) {
                                subtitleStyle.copy(shadow = heroTextShadow.copy(blurRadius = 18f, offset = Offset(0f, 6f)))
                            } else {
                                subtitleStyle
                            },
                            color = subtitleColor,
                        )
                        if (shouldShowDetail) {
                            Text(
                                text = detail,
                                style = if (heroTextShadow != null) {
                                    detailStyle.copy(shadow = heroTextShadow.copy(blurRadius = 16f, offset = Offset(0f, 5f)))
                                } else {
                                    detailStyle
                                },
                                color = detailColor,
                            )
                        }
                    }

                    if (marks.isNotEmpty() && !autoCompactDensity) {
                        Column(
                            modifier = Modifier
                                .width(
                                    if (marks.size == 1) SkydownUiTokens.heroSingleArtworkWidth else SkydownUiTokens.heroStackedArtworkWidth,
                                ),
                            verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
                        ) {
                            marks.take(2).forEach { mark ->
                                BrandArtworkTile(
                                    mark = mark,
                                    isFeatured = marks.size == 1,
                                )
                            }
                        }
                    }
                }
            }

            Column(modifier = Modifier.padding(top = SkydownUiTokens.stackSpacingNano)) {
                footer()
            }
        }
    }
    }
}

internal fun String.normalizedHeroComparisonText(): String {
    return lowercase(Locale.ROOT)
        .replace(Regex("[^\\p{L}\\p{N}]+"), " ")
        .trim()
}

@Composable
fun BrandHeroMetricCard(
    label: String,
    value: String,
    accent: Color,
    modifier: Modifier = Modifier,
    icon: ImageVector? = null,
    isActive: Boolean = true,
) {
    val resolvedAccent = if (isActive) accent else MaterialTheme.colorScheme.onSurface.copy(alpha = 0.58f)
    Column(
        modifier = modifier
            .skydownPanelSurface(
                accent = resolvedAccent,
                cornerRadius = SkydownUiTokens.messageBubbleRadius,
                shadowRadius = SkydownUiTokens.stackSpacingPill,
                shadowYOffset = SkydownUiTokens.panelShadowYOffset,
            )
            .padding(horizontal = SkydownUiTokens.stackSpacingToast, vertical = SkydownUiTokens.stackSpacingPill),
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingDense),
    ) {
        if (icon != null) {
            Row(
                horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingDense),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Box(
                modifier = Modifier
                    .size(SkydownUiTokens.metricIconSurfaceSize)
                    .clip(CircleShape)
                    .background(resolvedAccent.copy(alpha = if (isActive) 0.14f else 0.08f)),
                contentAlignment = Alignment.Center,
            ) {
                Icon(
                    imageVector = icon,
                    contentDescription = null,
                    tint = if (isActive) accent else MaterialTheme.colorScheme.onSurface.copy(alpha = 0.78f),
                    modifier = Modifier.size(SkydownUiTokens.metricIconContentSize),
                )
            }
                Text(
                    text = label,
                    style = MaterialTheme.typography.labelSmall,
                    color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.78f),
                    fontWeight = FontWeight.SemiBold,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis,
                )
            }
        } else {
            Text(
                text = label,
                style = MaterialTheme.typography.labelSmall,
                color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.72f),
                fontWeight = FontWeight.SemiBold,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
            )
        }

        Text(
            text = value,
            style = MaterialTheme.typography.labelLarge,
            color = MaterialTheme.colorScheme.onSurface.copy(alpha = if (isActive) 0.96f else 0.72f),
            fontWeight = FontWeight.Bold,
            maxLines = 2,
            overflow = TextOverflow.Ellipsis,
        )
    }
}

@Composable
fun BrandSectionBanner(
    title: String,
    accent: Color,
    modifier: Modifier = Modifier,
    subtitle: String? = null,
    icon: ImageVector? = null,
    tag: String? = null,
) {
    Row(
        modifier = modifier.fillMaxWidth(),
        horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingToast),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        if (icon != null) {
            Box(
                modifier = Modifier
                    .skydownPanelSurface(
                        accent = accent,
                        cornerRadius = 15.dp,
                        shadowRadius = 6.dp,
                        shadowYOffset = 3.dp,
                    )
                    .padding(8.dp),
                contentAlignment = Alignment.Center,
            ) {
                Icon(
                    imageVector = icon,
                    contentDescription = null,
                    tint = accent,
                    modifier = Modifier.size(15.dp),
                )
            }
        }

        Column(
            modifier = Modifier.weight(1f),
            verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingNano),
        ) {
            Text(
                text = title,
                style = SkydownCardTitleTextStyle,
                color = MaterialTheme.colorScheme.onSurface,
                fontWeight = FontWeight.Bold,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
            )
            subtitle?.takeIf { it.isNotBlank() }?.let { copy ->
                Text(
                    text = copy,
                    style = SkydownBodyCaptionTextStyle,
                    color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.68f),
                    maxLines = 2,
                    overflow = TextOverflow.Ellipsis,
                )
            }
        }

        tag?.takeIf { it.isNotBlank() }?.let { label ->
            Box(
                modifier = Modifier
                    .skydownCapsuleSurface(accent = accent)
                    .padding(horizontal = 9.dp, vertical = 5.dp),
            ) {
                Text(
                    text = label,
                    style = MaterialTheme.typography.labelSmall,
                    color = accent,
                    fontWeight = FontWeight.Bold,
                )
            }
        }
    }
}

@Composable
fun BrandStatusChip(
    text: String,
    accent: Color,
    modifier: Modifier = Modifier,
    icon: ImageVector? = null,
    isActive: Boolean = true,
    onClick: (() -> Unit)? = null,
) {
    val contentColor = if (isActive) accent else MaterialTheme.colorScheme.onSurface.copy(alpha = 0.78f)
    val interactive = onClick != null
    val clickHandler = onClick
    val interactionSource = remember { MutableInteractionSource() }
    val chipModifier = if (clickHandler != null) {
        modifier
            .skydownPressable(
                interactionSource = interactionSource,
                pressedScale = 0.992f,
            )
            .clickable(
                interactionSource = interactionSource,
                indication = null,
                role = Role.Button,
                onClick = clickHandler,
            )
    } else {
        modifier
    }

    Row(
        modifier = chipModifier
            .skydownCapsuleSurface(
                accent = if (isActive) accent else MaterialTheme.colorScheme.onSurface.copy(alpha = 0.42f),
            )
            .padding(horizontal = 13.dp, vertical = 9.dp),
        horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        if (icon != null) {
            Icon(
                imageVector = icon,
                contentDescription = null,
                tint = contentColor,
                modifier = Modifier.size(16.dp),
            )
        }
        Text(
            text = text,
            color = contentColor,
            style = MaterialTheme.typography.labelLarge,
            fontWeight = FontWeight.SemiBold,
        )
        if (interactive) {
            Box(
                modifier = Modifier
                    .size(18.dp)
                    .clip(CircleShape)
                    .background(contentColor.copy(alpha = 0.10f)),
                contentAlignment = Alignment.Center,
            ) {
                Icon(
                    imageVector = Icons.AutoMirrored.Filled.ArrowForward,
                    contentDescription = null,
                    tint = contentColor.copy(alpha = 0.82f),
                    modifier = Modifier.size(11.dp),
                )
            }
        }
    }
}

@Composable
fun BrandActionButton(
    text: String,
    onClick: () -> Unit,
    accent: Color,
    modifier: Modifier = Modifier,
    icon: ImageVector? = null,
    enabled: Boolean = true,
    filled: Boolean = true,
    compact: Boolean = false,
    isLoading: Boolean = false,
    mediaAction: Boolean = false,
    maxLines: Int = Int.MAX_VALUE,
) {
    val shape = RoundedCornerShape(
        if (mediaAction) SkydownUiTokens.fullCapsuleRadius
        else if (compact) SkydownUiTokens.buttonCompactCornerRadius else SkydownActionTokens.cornerRadius,
    )
    val interactionSource = remember { MutableInteractionSource() }
    val phase = SkydownActionPhase.resolve(enabled = enabled, isLoading = isLoading)
    val keepsIntent = phase.preservesIntentAppearance
    val isPressed by interactionSource.collectIsPressedAsState()
    val reduceMotion = rememberSkydownReduceMotion()
    val activePress = isPressed && phase.canActivate
    val busyDescription = stringResource(R.string.common_action_busy)
    val colorScheme = MaterialTheme.colorScheme
    val opaqueBase = colorScheme.skydownSecondaryBackground().copy(alpha = 1f)
    val opaqueAccent = accent.compositeOver(opaqueBase)
    val filledContentColor = if (SkydownActionTokens.labelUsesWhite(
            opaqueAccent.red,
            opaqueAccent.green,
            opaqueAccent.blue,
        )
    ) Color.White else Color.Black
    val labelColor = when {
        !keepsIntent -> colorScheme.onSurfaceVariant
        filled -> filledContentColor
        else -> colorScheme.skydownText()
    }
    val surfaceColor = when {
        !keepsIntent -> colorScheme.surfaceVariant
        filled -> opaqueAccent
        else -> opaqueBase
    }
    val elevation by animateDpAsState(
        targetValue = when {
            !filled || !keepsIntent -> 0.dp
            activePress -> SkydownActionTokens.pressedElevation
            else -> SkydownActionTokens.restingElevation
        },
        animationSpec = if (reduceMotion) snap() else skydownPressTween(),
        label = "brandActionElevation",
    )
    val chrome = when {
        activePress -> BorderStroke(1.dp, Color.White.copy(alpha = 0.22f))
        filled -> null
        else -> BorderStroke(1.dp, accent.copy(alpha = if (keepsIntent) 0.14f else 0.10f))
    }
    val contentPadding = PaddingValues(
        horizontal = SkydownActionTokens.horizontalPadding,
        vertical = if (compact) SkydownUiTokens.buttonCompactVerticalPadding else SkydownActionTokens.standardVerticalPadding,
    )

    Surface(
        onClick = onClick,
        enabled = phase.canActivate,
        modifier = modifier
            .sizeIn(minWidth = SkydownActionTokens.minimumTarget, minHeight = SkydownActionTokens.minimumTarget)
            .skydownPressable(
                interactionSource = interactionSource,
                pressedScale = SkydownActionTokens.pressedScale,
                enabled = phase.canActivate,
                pressedAlpha = 1f,
            )
            .semantics {
                role = Role.Button
                if (phase == SkydownActionPhase.Busy) {
                    stateDescription = busyDescription
                    liveRegion = LiveRegionMode.Polite
                }
            },
        shape = shape,
        color = surfaceColor,
        contentColor = labelColor,
        border = chrome,
        shadowElevation = elevation,
        interactionSource = interactionSource,
    ) {
        Row(
            // Intrinsic width retains compact CTAs; full-width caller constraints still win.
            modifier = Modifier.width(IntrinsicSize.Max).padding(contentPadding),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.Center,
        ) {
            Box(
                modifier = Modifier.size(SkydownActionTokens.indicatorSize),
                contentAlignment = Alignment.Center,
            ) {
                if (phase == SkydownActionPhase.Busy) {
                    if (reduceMotion) Icon(Icons.Default.HourglassEmpty, contentDescription = null,
                        tint = labelColor, modifier = Modifier.size(SkydownActionTokens.indicatorSize))
                    else SkydownPremiumCircularProgress(
                        modifier = Modifier.size(SkydownActionTokens.indicatorSize).clearAndSetSemantics {},
                        accent = labelColor,
                        strokeWidth = SkydownUiTokens.progressStrokeWidth,
                    )
                } else if (icon != null) {
                    Icon(icon, contentDescription = null, tint = labelColor, modifier = Modifier.size(SkydownActionTokens.indicatorSize))
                }
            }
            if (text.isNotBlank()) {
                Spacer(Modifier.width(SkydownActionTokens.contentSpacing))
                Text(
                    text = text,
                    modifier = Modifier.weight(1f, fill = false),
                    style = MaterialTheme.typography.labelLarge,
                    fontSize = SkydownActionTokens.labelSize,
                    fontWeight = FontWeight.SemiBold,
                    textAlign = TextAlign.Center,
                    maxLines = maxLines.coerceAtLeast(1),
                    softWrap = maxLines > 1,
                    overflow = TextOverflow.Ellipsis,
                    color = labelColor,
                )
                Spacer(Modifier.width(SkydownActionTokens.contentSpacing))
                Spacer(Modifier.size(SkydownActionTokens.indicatorSize))
            }
        }
    }
}

@Composable
fun BrandPill(
    text: String,
    tint: Color,
    opaqueBackground: Boolean = false,
    onClick: (() -> Unit)? = null,
) {
    val interactive = onClick != null
    val clickHandler = onClick
    val interactionSource = remember { MutableInteractionSource() }
    val pillModifier = if (clickHandler != null) {
        Modifier
            .skydownPressable(
                interactionSource = interactionSource,
                pressedScale = 0.993f,
            )
            .clickable(
                interactionSource = interactionSource,
                indication = null,
                role = Role.Button,
                onClick = clickHandler,
            )
    } else {
        Modifier
    }

    Box(
        modifier = pillModifier
            .heightIn(min = if (interactive) 48.dp else 0.dp)
            .clip(RoundedCornerShape(SkydownUiTokens.fullCapsuleRadius))
            .background(
                Brush.linearGradient(
                    colors = if (opaqueBackground) listOf(MaterialTheme.colorScheme.surface, MaterialTheme.colorScheme.surface)
                    else listOf(Color.White.copy(alpha = 0.18f), tint.copy(alpha = 0.16f),
                        MaterialTheme.colorScheme.surface.copy(alpha = 0.94f)),
                ),
            )
            .border(
                width = 1.dp,
                brush = Brush.linearGradient(
                    colors = listOf(
                        Color.White.copy(alpha = 0.20f),
                        tint.copy(alpha = 0.28f),
                    ),
                ),
                shape = RoundedCornerShape(SkydownUiTokens.fullCapsuleRadius),
            )
            .padding(
                horizontal = if (interactive) 14.dp else 12.dp,
                vertical = 8.dp,
            ),
    ) {
        Row(
            horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            if (interactive) {
                Box(
                    modifier = Modifier
                        .size(18.dp)
                        .clip(CircleShape)
                        .background(tint.copy(alpha = 0.12f)),
                    contentAlignment = Alignment.Center,
                ) {
                    Icon(
                        imageVector = Icons.AutoMirrored.Filled.ArrowForward,
                        contentDescription = null,
                        tint = tint.copy(alpha = 0.82f),
                        modifier = Modifier.size(11.dp),
                    )
                }
            }
            Text(
                text = text,
                style = if (opaqueBackground) SkydownEditorialCaptionTextStyle else MaterialTheme.typography.labelSmall,
                color = tint,
                fontWeight = FontWeight.Bold,
                modifier = Modifier.weight(1f, fill = false),
            )
        }
    }
}

@Composable
private fun BrandArtworkTile(
    mark: BrandArtwork,
    isFeatured: Boolean,
) {
    val label = stringResource(id = mark.labelRes)
    Column(
        modifier = Modifier.fillMaxWidth().padding(if (isFeatured) 9.dp else 8.dp),
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
    ) {
        Image(
            painter = painterResource(id = mark.drawableRes),
            contentDescription = null,
            modifier = Modifier.fillMaxWidth().height(if (isFeatured) 58.dp else 42.dp),
            contentScale = ContentScale.Fit,
        )
        Text(label, style = MaterialTheme.typography.labelSmall,
            color = MaterialTheme.colorScheme.skydownText())
    }
}
