package com.nash.skyos.ui.theme

import androidx.compose.ui.text.font.Font
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import com.nash.skyos.R

/**
 * Single place to swap the Skydown typefaces (iOS twin: `SkydownFonts.swift`).
 *
 * The editorial face comes from the SKYDOWN website; other faces come from google/fonts.
 * Open-source licence texts live in `res/raw/license_*.txt`
 * and are listed in [SkydownFontLicenses]. To exchange a face, replace the `.ttf` in `res/font` (and the
 * same file in `Skydown App/Resources/Fonts`), keep or update the licence entry and adjust the floors below.
 */
object SkydownFonts {
    /** Sedgwick Ave Display: display and logo headlines only. */
    val display = FontFamily(Font(R.font.sedgwick_ave_display_regular, FontWeight.Normal))

    /** Rubik Spray Paint: hero and splash moments, never below [SPRAY_MIN_SP]. */
    val spray = FontFamily(Font(R.font.rubik_spray_paint_regular, FontWeight.Normal))

    /** Caveat Brush: accents and short titles. */
    val brush = FontFamily(Font(R.font.caveat_brush_regular, FontWeight.Normal))
    val editorial = FontFamily(Font(R.font.skydown_brush_regular, FontWeight.Normal))

    /** Permanent Marker: badges and calls to action. */
    val marker = FontFamily(Font(R.font.permanent_marker_regular, FontWeight.Normal))

    /** Inter (static instances of the google/fonts variable font, opsz 14): every other text. */
    val text = FontFamily(
        Font(R.font.inter_regular, FontWeight.Normal),
        Font(R.font.inter_medium, FontWeight.Medium),
        Font(R.font.inter_semibold, FontWeight.SemiBold),
    )

    /** Smallest size for Sedgwick, Caveat Brush and Permanent Marker. */
    const val BRUSH_MIN_SP = 24f

    /** Smallest size for Rubik Spray Paint. */
    const val SPRAY_MIN_SP = 30f

    /** Display line height window (multiple of the font size). */
    const val DISPLAY_LINE_HEIGHT_MIN = 1.1f
    const val DISPLAY_LINE_HEIGHT_MAX = 1.2f
}

/** One bundled typeface with its licence, shown on the Open-Source-Lizenzen screen. */
data class SkydownFontLicense(
    val name: String,
    val role: String,
    val copyright: String,
    val licenseName: String,
    val licenseResource: Int,
)

val SkydownFontLicenses: List<SkydownFontLicense> = listOf(
    SkydownFontLicense(
        name = "Sedgwick Ave Display",
        role = "Display & Logo",
        copyright = "Copyright 2017 The Sedgwick Ave Project Authors (https://github.com/googlefonts/sedgwickave)",
        licenseName = "SIL Open Font License 1.1",
        licenseResource = R.raw.license_sedgwick_ave_display,
    ),
    SkydownFontLicense(
        name = "Rubik Spray Paint",
        role = "Hero & Splash",
        copyright = "Copyright 2020 The Rubik Filtered Project Authors (https://github.com/NaN-xyz/Rubik-Filtered)",
        licenseName = "SIL Open Font License 1.1",
        licenseResource = R.raw.license_rubik_spray_paint,
    ),
    SkydownFontLicense(
        name = "Caveat Brush",
        role = "Akzente & kurze Titel",
        copyright = "Copyright 2015 Google Inc. All Rights Reserved.",
        licenseName = "SIL Open Font License 1.1",
        licenseResource = R.raw.license_caveat_brush,
    ),
    SkydownFontLicense(
        name = "Permanent Marker",
        role = "Badges & CTAs",
        copyright = "Copyright (c) 2010 by Font Diner, Inc. All rights reserved.",
        licenseName = "Apache License 2.0",
        licenseResource = R.raw.license_permanent_marker,
    ),
    SkydownFontLicense(
        name = "Inter",
        role = "Interface & Fließtext",
        copyright = "Copyright 2020 The Inter Project Authors (https://github.com/rsms/inter)",
        licenseName = "SIL Open Font License 1.1",
        licenseResource = R.raw.license_inter,
    ),
)
