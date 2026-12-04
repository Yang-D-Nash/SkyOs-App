package com.nash.skyos.ui.theme

import androidx.compose.material3.Typography
import androidx.compose.ui.text.PlatformTextStyle
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontSynthesis
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.LineHeightStyle
import androidx.compose.ui.unit.TextUnit
import androidx.compose.ui.unit.sp
import com.nash.skyos.ui.component.SkydownCinemaTokens

/*
 * Skydown graffiti type system (iOS twin: AppTextStyles.swift).
 *
 * Display faces only for large headlines, Inter for everything else:
 *  - displayLarge … headlineLarge  → Sedgwick Ave Display
 *  - headlineMedium … titleLarge   → Caveat Brush
 *  - every other slot              → Inter
 *  - AppTextStyles.spray / .marker → Rubik Spray Paint / Permanent Marker
 *
 * Rules (enforced by scripts/check_graffiti_typography.mjs):
 *  - brush/display faces ≥ 24 sp, spray ≥ 30 sp, display line height 1.1–1.2 × size;
 *  - never for body copy, forms, prices or error messages;
 *  - at most two display faces per screen;
 *  - sizes in sp only: every style follows the system font scale (200 % must wrap, never clip).
 * Faces are swapped in SkydownFonts.kt.
 */

private val TightPlatformStyle = PlatformTextStyle(includeFontPadding = false)

/** Display faces ship one weight; never let Compose fake a bold or italic cut of them. */
private val DisplayLineHeightStyle = LineHeightStyle(
    alignment = LineHeightStyle.Alignment.Center,
    trim = LineHeightStyle.Trim.None,
)

/** Builds a display style and refuses sizes below the face's floor or line heights outside 1.1–1.2. */
private fun displayStyle(
    family: FontFamily,
    size: Float,
    lineHeightFactor: Float,
    minimumSize: Float = SkydownFonts.BRUSH_MIN_SP,
    letterSpacing: TextUnit = 0.sp,
): TextStyle {
    require(size >= minimumSize) { "Display face used at $size sp, floor is $minimumSize sp" }
    require(lineHeightFactor in SkydownFonts.DISPLAY_LINE_HEIGHT_MIN..SkydownFonts.DISPLAY_LINE_HEIGHT_MAX) {
        "Display line height $lineHeightFactor outside 1.1–1.2"
    }
    return TextStyle(
        fontFamily = family,
        fontWeight = FontWeight.Normal,
        fontSynthesis = FontSynthesis.None,
        fontSize = size.sp,
        lineHeight = (size * lineHeightFactor).sp,
        letterSpacing = letterSpacing,
        lineHeightStyle = DisplayLineHeightStyle,
        platformStyle = TightPlatformStyle,
    )
}

private fun interStyle(
    weight: FontWeight,
    size: TextUnit,
    lineHeight: TextUnit,
    letterSpacing: TextUnit = 0.sp,
) = TextStyle(
    fontFamily = SkydownFonts.text,
    fontWeight = weight,
    fontSize = size,
    lineHeight = lineHeight,
    letterSpacing = letterSpacing,
    platformStyle = TightPlatformStyle,
)

/** Extra graffiti styles outside the Material slots. */
object AppTextStyles {
    /** Rubik Spray Paint: hero and splash only (≥ 30 sp). */
    val spray: TextStyle = displayStyle(
        SkydownFonts.spray, size = 38f, lineHeightFactor = 1.15f, minimumSize = SkydownFonts.SPRAY_MIN_SP,
    )

    /** Compact hero spray for narrow or very large text layouts. */
    val sprayCompact: TextStyle = displayStyle(
        SkydownFonts.spray, size = 32f, lineHeightFactor = 1.15f, minimumSize = SkydownFonts.SPRAY_MIN_SP,
    )

    /** Permanent Marker: badges and calls to action (≥ 24 sp, short labels only). */
    val marker: TextStyle = displayStyle(
        SkydownFonts.marker, size = 24f, lineHeightFactor = 1.2f, letterSpacing = 0.4.sp,
    )
}

/* ---- Skydown roles (shared names with Swift AppTypography) ---- */

val SkydownHeroEyebrowTextStyle = interStyle(FontWeight.SemiBold, 14.sp, 17.sp, letterSpacing = 2.4.sp)

val SkydownSectionEyebrowTextStyle = interStyle(FontWeight.Medium, 13.sp, 16.sp, letterSpacing = 1.6.sp)

/** Hero statement: Rubik Spray Paint. */
val SkydownHeroTitleTextStyle = AppTextStyles.spray

val SkydownCompactHeroTitleTextStyle = AppTextStyles.sprayCompact

val SkydownHeroSubtitleTextStyle = interStyle(FontWeight.Medium, 17.sp, 23.sp)

val SkydownEditorialCaptionTextStyle = interStyle(FontWeight.Medium, 13.4.sp, 18.sp, letterSpacing = 0.18.sp)

/** Working surfaces: readable field labels, distinct from compact editorial metadata. */
val SkydownFieldLabelTextStyle = SkydownEditorialCaptionTextStyle.copy(
    fontSize = 15.sp,
    lineHeight = 20.sp,
    fontWeight = FontWeight.SemiBold,
    letterSpacing = 0.sp,
)

val SkydownBodyCaptionTextStyle = interStyle(FontWeight.Medium, 13.4.sp, 18.sp, letterSpacing = 0.04.sp)

/** Card titles carry content names: Inter, not a display face. */
val SkydownCardTitleTextStyle = interStyle(FontWeight.SemiBold, 22.sp, 27.sp)

/** Large section headline: Sedgwick Ave Display (headlineLarge family). */
val SkydownSectionTitleTextStyle = displayStyle(SkydownFonts.display, size = 31f, lineHeightFactor = 1.16f)

/** The same Sedgwick editorial role as Swift AppTypography.cinemaEditorialTitle (46 sp, 1.13). */
internal val SkydownCinemaEditorialTextStyle = SkydownSectionTitleTextStyle.copy(
    fontSize = SkydownCinemaTokens.editorialTitleSize.sp, lineHeight = 52.sp,
)
val SkydownPrimaryActionTextStyle = interStyle(FontWeight.SemiBold, 17.sp, 22.sp)

/** Native interface section role, matching Swift AppTypography.sectionHeadline. */
val SkydownSectionHeadlineTextStyle = SkydownPrimaryActionTextStyle.copy(fontSize = 18.5.sp, lineHeight = 24.sp)
val SkydownListTitleTextStyle = interStyle(FontWeight.SemiBold, 16.2.sp, 21.sp)
val SkydownListMetaTextStyle = SkydownBodyCaptionTextStyle.copy(fontSize = 12.8.sp, lineHeight = 17.sp)

val SkydownPanelTitleTextStyle = interStyle(FontWeight.SemiBold, 22.sp, 28.sp)

/** Artist name buttons in the music catalogue: Inter (content names stay readable). */
val SkydownMusicArtistNameTextStyle = interStyle(FontWeight.SemiBold, 17.5.sp, 22.sp, letterSpacing = 0.2.sp)

/** Large figures, amounts and prices: Inter (prices never use a display face). */
val SkydownFigureTextStyle = interStyle(FontWeight.SemiBold, 38.sp, 44.sp)

/** Content titles that used to be set in Bodoni (track, product names): Inter. */
val SkydownContentTitleTextStyle = interStyle(FontWeight.SemiBold, 26.sp, 31.sp)

/** Short accent titles (Caveat Brush) for places that are not a Material slot. */
val SkydownAccentTitleTextStyle = displayStyle(SkydownFonts.brush, size = 28f, lineHeightFactor = 1.15f)

/* ---- Material 3 slots ---- */

val Typography = Typography(
    displayLarge = displayStyle(SkydownFonts.display, size = 57f, lineHeightFactor = 1.12f),
    displayMedium = displayStyle(SkydownFonts.display, size = 45f, lineHeightFactor = 1.15f),
    displaySmall = displayStyle(SkydownFonts.display, size = 36f, lineHeightFactor = 1.17f),
    headlineLarge = displayStyle(SkydownFonts.display, size = 40f, lineHeightFactor = 1.15f),
    headlineMedium = displayStyle(SkydownFonts.brush, size = 30f, lineHeightFactor = 1.17f),
    headlineSmall = displayStyle(SkydownFonts.brush, size = 27f, lineHeightFactor = 1.15f),
    titleLarge = displayStyle(SkydownFonts.brush, size = 24f, lineHeightFactor = 1.17f),
    titleMedium = interStyle(FontWeight.SemiBold, 16.sp, 21.sp),
    titleSmall = interStyle(FontWeight.Medium, 15.sp, 20.sp),
    bodyLarge = interStyle(FontWeight.Normal, 17.sp, 24.sp),
    bodyMedium = interStyle(FontWeight.Normal, 15.sp, 22.sp),
    bodySmall = interStyle(FontWeight.Medium, 13.4.sp, 19.sp),
    labelLarge = interStyle(FontWeight.SemiBold, 14.2.sp, 18.sp, letterSpacing = 0.12.sp),
    labelMedium = interStyle(FontWeight.Medium, 11.5.sp, 16.sp, letterSpacing = 0.18.sp),
    labelSmall = interStyle(FontWeight.SemiBold, 10.5.sp, 14.sp, letterSpacing = 0.32.sp),
)
