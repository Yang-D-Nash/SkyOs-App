package com.nash.skyos.ui.component

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBarColors
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle
import com.nash.skyos.ui.theme.SkydownHeroEyebrowTextStyle
import com.nash.skyos.ui.theme.SkydownPanelTitleTextStyle
import com.nash.skyos.ui.theme.skydownAtmosphereHorizon
import com.nash.skyos.ui.theme.skydownAtmosphereMid
import com.nash.skyos.ui.theme.skydownAtmosphereTop
import com.nash.skyos.ui.theme.skydownPrimaryBackground
import com.nash.skyos.ui.theme.skydownSecondaryText
import com.nash.skyos.ui.theme.skydownText

object SkydownUiTokens {
    val screenHorizontalPadding = 20.dp
    val screenTopPadding = 16.dp
    val screenBottomPadding = 56.dp
    val cardPadding = 16.dp
    /// Größere Karten/Module (Music, Video, Profil) — iOS `SkydownLayout.panelPadding` Parität.
    val panelPadding = 20.dp
    val heroPadding = 20.dp
    val heroCompactHorizontalPadding = 16.dp
    val heroCompactVerticalPadding = 15.dp
    val heroCompactContentSpacing = 11.dp
    val heroContentSpacing = 14.dp
    val heroCompactMarkSize = 34.dp
    val heroMarkSize = 46.dp
    val heroRuleHeight = 3.dp
    val heroCompactGlowSize = 58.dp
    val heroGlowSize = 84.dp
    val heroCompactInnerGlowSize = 42.dp
    val heroInnerGlowSize = 58.dp
    val heroCompactGlowBlur = 12.dp
    val heroGlowBlur = 20.dp
    val heroCompactInnerGlowBlur = 10.dp
    val heroInnerGlowBlur = 16.dp
    val heroSingleArtworkWidth = 118.dp
    val heroStackedArtworkWidth = 96.dp
    val cardCornerRadius = 22.dp
    val destinationCardMinimumHeight = 64.dp
    val heroCornerRadius = 32.dp
    val buttonCornerRadius = 14.dp
    val buttonCompactCornerRadius = 15.dp
    val buttonStandardCornerRadius = 16.dp
    val buttonCompactMinHeight = 40.dp
    val buttonStandardMinHeight = 46.dp
    val buttonCompactIconSize = 16.dp
    val buttonStandardIconSize = 18.dp
    val iconActionCompactSurfaceSize = 36.dp
    val iconActionSurfaceSize = 44.dp
    val iconActionContentSize = 17.dp
    val stateIconSurfaceSize = 42.dp
    val stateIconContentSize = 20.dp
    val stateIconProgressSize = 18.dp
    val toastAccentRailWidth = 3.dp
    val toastIconSurfaceSize = 40.dp
    val toastIconContentSize = 22.dp
    val toastHorizontalPadding = 12.dp
    val toastVerticalPadding = 11.dp
    val portalChipHorizontalPadding = 11.dp
    val portalChipVerticalPadding = 9.dp
    val portalChipIconSurfaceSize = 24.dp
    val portalChipIconContentSize = 13.dp
    val segmentHorizontalPadding = 12.dp
    val segmentVerticalPadding = 8.dp
    val segmentCenteredHorizontalPadding = 8.dp
    val segmentCenteredVerticalPadding = 10.dp
    val linkCompactHorizontalPadding = 10.dp
    val linkCompactVerticalPadding = 7.dp
    val linkCompactIconSize = 12.dp
    val linkCompactContentSpacing = 5.dp
    val linkStandardHorizontalPadding = 16.dp
    val linkStandardVerticalPadding = 14.dp
    val inlinePanelHorizontalPadding = 10.dp
    val inlinePanelVerticalPadding = 8.dp
    val inlinePanelIconSize = 14.dp
    val inlinePanelMinHeight = 34.dp
    val metricIconSurfaceSize = 22.dp
    val metricIconContentSize = 12.dp
    val statusDotSize = 6.dp
    val topBarMetaDotSize = 7.dp
    val inputMinHeight = 58.dp
    val progressStrokeWidth = 2.dp
    val switchTrackWidth = 50.dp
    val switchTrackHeight = 30.dp
    val switchTrackPadding = 3.dp
    val switchKnobSize = 24.dp
    val selectionIndicatorSize = 22.dp
    val selectionIndicatorDotSize = 10.dp
    val countBadgeHorizontalPadding = 6.dp
    val countBadgeVerticalPadding = 1.dp
    val editableImagePreviewHeight = 136.dp
    val editableVideoPreviewHeight = 148.dp
    val mediaOverlayHorizontalPadding = 20.dp
    val sheetDragHandleWidth = 52.dp
    val sheetDragHandleHeight = 4.dp
    val buttonIconLabelSpacing = 8.dp
    val buttonCompactHorizontalPadding = 14.dp
    val buttonStandardHorizontalPadding = 16.dp
    val buttonCompactVerticalPadding = 9.dp
    val buttonStandardVerticalPadding = 12.dp
    val screenSectionSpacing = 22.dp
    val compactScreenSectionSpacing = 16.dp
    /// Sehr kleine Ecken (z. B. kompakte Menü-Clips).
    val microCorner = 8.dp
    /// Kleine Kacheln und Tag-Container.
    val tightRadius = 12.dp
    /// Chips, kleine Clips, kompakte UI-Elemente.
    val compactRadius = 14.dp
    /// Dichte Raster / sekundäre Flächen.
    val denseRadius = 16.dp
    /// Chat-Bubbles, modale Eingaben — etwas weicher als Karte.
    val messageBubbleRadius = 18.dp
    /// Größere Paneele, Sheets (unterhalb Hero).
    val elevatedPanelRadius = 24.dp
    /// Prominente Sheet- und Dialog-Ecken.
    val sheetHeroRadius = 26.dp
    /// Große Medien-/Spotlight-Kacheln (zwischen Card und Hero).
    val spotlightRadius = 28.dp
    /// Katalog-Zeilen (Music/Video), leicht enger als Standard-Karte.
    val catalogCornerRadius = 17.dp
    /// Sanfte Mini-Pills (Badges, Micro-Chips).
    val pillSoftRadius = 10.dp
    /// Minimaler Radius (Fortschritt, Hairline-Flächen).
    val nanoCorner = 4.dp
    /// Volle Pille / Capsule (ersetzt magisches 999.dp an einer Stelle im Code).
    val fullCapsuleRadius = 999.dp
    /// Sheet-Ziehgriff (Material-nah, aber markenkonstant).
    val sheetDragHandleRadius = 99.dp

    /// Parität iOS `SkydownLayout.stackSpacingComfortable`.
    val stackSpacingComfortable get() = cardPadding
    /// Parität iOS `SkydownLayout.stackSpacingCompact`.
    val stackSpacingCompact get() = tightRadius
    /// Parität iOS `SkydownLayout.stackSpacingMicro`.
    val stackSpacingMicro get() = microCorner
    /// Parität iOS `SkydownLayout.stackSpacingPill`.
    val stackSpacingPill get() = pillSoftRadius
    /// Parität iOS `SkydownLayout.stackSpacingRelaxed`.
    val stackSpacingRelaxed get() = compactRadius
    /// Parität iOS `SkydownLayout.stackSpacingSection`.
    val stackSpacingSection get() = screenSectionSpacing

    /// Parität iOS `SkydownLayout.stackSpacingNone`.
    val stackSpacingNone get() = 0.dp
    /// Parität iOS `SkydownLayout.stackSpacingSingle`.
    val stackSpacingSingle = 1.dp
    /// Parität iOS `SkydownLayout.stackSpacingHairline`.
    val stackSpacingHairline = 2.dp
    /// Parität iOS `SkydownLayout.stackSpacingTick`.
    val stackSpacingTick = 3.dp
    /// Parität iOS `SkydownLayout.stackSpacingNano`.
    val stackSpacingNano get() = nanoCorner
    /// Parität iOS `SkydownLayout.stackSpacingSubtle`.
    val stackSpacingSubtle = 5.dp
    /// Parität iOS `SkydownLayout.stackSpacingDense`.
    val stackSpacingDense = 6.dp
    /// Parität iOS `SkydownLayout.stackSpacingChrome`.
    val stackSpacingChrome = 7.dp
    /// Parität iOS `SkydownLayout.stackSpacingSnug`.
    val stackSpacingSnug = 9.dp
    /// Parität iOS `SkydownLayout.stackSpacingToast`.
    val stackSpacingToast = 11.dp
    /// Parität iOS `SkydownLayout.stackSpacingLoft`.
    val stackSpacingLoft = 15.dp
    /// Parität iOS `SkydownLayout.stackSpacingHero`.
    val stackSpacingHero get() = heroPadding
    /// Parität iOS `SkydownLayout.stackSpacingDockRow` (Dock-/Multi-Icon-Zeile).
    val stackSpacingDockRow = 13.dp
    /// Parität iOS `SkydownLayout.layoutProminentInset` (Dock-Vertikal, betonte Schatten).
    val layoutProminentInset = 19.dp

    val elevationHairline = 1.dp
    val elevationFineHairline = 0.55.dp
    val elevationBrandBorder = 0.9.dp
    val elevationProminentBorder = 1.2.dp
    val elevationRaised = 6.dp
    val elevationStateIcon = 3.dp
    val elevationPanel = 14.dp
    val elevationHero = 18.dp
    val elevationHeroEdge = 9.dp
    val elevationHeroCompact = 13.dp
    val panelShadowYOffset = 5.dp
    val panelShadowYOffsetRelaxed = 8.dp
}

fun skydownContentPadding(innerPadding: PaddingValues): PaddingValues = PaddingValues(
    start = SkydownUiTokens.screenHorizontalPadding,
    top = innerPadding.calculateTopPadding() + SkydownUiTokens.screenTopPadding,
    end = SkydownUiTokens.screenHorizontalPadding,
    bottom = innerPadding.calculateBottomPadding() + SkydownUiTokens.screenBottomPadding,
)

@Composable
fun rememberSkydownScreenSectionSpacing() =
    if (rememberUsesCompactVisualDensity()) {
        SkydownUiTokens.compactScreenSectionSpacing
    } else {
        SkydownUiTokens.screenSectionSpacing
    }

@Composable
@Suppress("UNUSED_PARAMETER") // Compatibility facade: callers retain tint arguments; opaque room palettes own hue.
fun skydownScreenBrush(
    primaryColor: Color = MaterialTheme.colorScheme.primary,
    secondaryColor: Color = MaterialTheme.colorScheme.secondary,
    primaryAlpha: Float = 0.032f,
    secondaryAlpha: Float = 0.024f,
): Brush {
    val colorScheme = MaterialTheme.colorScheme
    // Legacy tint arguments stay source-compatible. Room lighting owns decorative hues;
    // this foundation stays opaque rather than alternating transparent color washes.
    return Brush.verticalGradient(
        0f to colorScheme.skydownAtmosphereTop(),
        .35f to colorScheme.skydownAtmosphereMid(),
        .64f to colorScheme.skydownAtmosphereHorizon(),
        1f to colorScheme.skydownPrimaryBackground(),
    )
}

@Composable
fun skydownTopBarColors(): TopAppBarColors {
    val colorScheme = MaterialTheme.colorScheme
    val iconColor = colorScheme.onSurface.copy(alpha = 0.92f)
    return TopAppBarDefaults.topAppBarColors(
        containerColor = Color.Transparent,
        scrolledContainerColor = Color.Transparent,
        navigationIconContentColor = iconColor,
        titleContentColor = colorScheme.onSurface,
        actionIconContentColor = iconColor,
    )
}

@Composable
fun SkydownTopBarTitle(
    title: String,
    subtitle: String? = null,
    accent: Color = MaterialTheme.colorScheme.primary,
    metaLabel: String? = null,
) {
    val compactLayout = rememberIsCompactAppLayout()
    val colorScheme = MaterialTheme.colorScheme
    val resolvedMetaLabel = metaLabel?.takeIf { it.isNotBlank() && !compactLayout }
    // Kein „…“ in der Leiste (Owner 04.12.): Passt der Titel neben Konto und Aktionen nicht in eine
    // Zeile, entfällt er – die Seite trägt ihren Serifentitel ohnehin. Ein zu langer Untertitel entfällt allein.
    androidx.compose.foundation.layout.BoxWithConstraints {
    val titleFits = rememberLabelsFitOneLine(listOf(title), SkydownPanelTitleTextStyle.copy(fontWeight = FontWeight.SemiBold), maxWidth, 0.dp)
    val resolvedSubtitle = subtitle?.takeIf {
        it.isNotBlank() && !compactLayout && rememberLabelsFitOneLine(listOf(it), SkydownBodyCaptionTextStyle, maxWidth, 0.dp)
    }

    if (titleFits) Column(
        verticalArrangement = Arrangement.spacedBy(
            if (resolvedMetaLabel != null || resolvedSubtitle != null) SkydownUiTokens.stackSpacingNano else SkydownUiTokens.stackSpacingNone,
        ),
    ) {
        if (resolvedMetaLabel != null) {
            Row(
                horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingDense),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Box(
                    modifier = Modifier
                        .size(SkydownUiTokens.topBarMetaDotSize)
                        .background(accent.copy(alpha = 0.90f), CircleShape),
                )
                Text(
                    text = resolvedMetaLabel.uppercase(),
                    style = SkydownHeroEyebrowTextStyle,
                    color = accent.copy(alpha = 0.92f),
                    fontWeight = FontWeight.SemiBold,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis,
                )
            }
        }

        Text(
            text = title,
            style = SkydownPanelTitleTextStyle,
            fontWeight = FontWeight.SemiBold,
            color = colorScheme.skydownText(),
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
        )

        if (resolvedSubtitle != null) {
            Text(
                text = resolvedSubtitle,
                style = SkydownBodyCaptionTextStyle,
                color = colorScheme.skydownSecondaryText().copy(alpha = 0.82f),
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
            )
        }
    }
    }
}
