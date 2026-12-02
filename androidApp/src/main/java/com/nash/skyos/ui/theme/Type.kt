package com.nash.skyos.ui.theme

import androidx.compose.material3.Typography
import androidx.compose.ui.text.PlatformTextStyle
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.Font
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.sp
import com.nash.skyos.R
import com.nash.skyos.ui.component.SkydownCinemaTokens

/** SKYDOWN Deep: Bodoni Moda (as in the offer book); ExtraBold stays the shared Syne poster face. */
private val SyneTitleFontFamily = FontFamily(
    Font(R.font.sky_bodoni_mid, FontWeight.Normal),
    Font(R.font.sky_bodoni_mid, FontWeight.Medium),
    Font(R.font.sky_bodoni_mid, FontWeight.SemiBold),
    Font(R.font.sky_bodoni_display_bold, FontWeight.Bold),
    Font(R.font.syne_extrabold, FontWeight.ExtraBold),
    Font(R.font.syne_extrabold, FontWeight.Black),
)

/** Condensed camera-slate labels, same files as Swift `BarlowCondensed-*`. */
private val SkydownLabelFontFamily = FontFamily(
    Font(R.font.sky_barlow_condensed_semibold, FontWeight.SemiBold),
    Font(R.font.sky_barlow_condensed_bold, FontWeight.Bold),
)

private val AwergyDisplayFontFamily = FontFamily(
    Font(R.font.awergy_regular, FontWeight.Normal),
)

private val TightPlatformStyle = PlatformTextStyle(includeFontPadding = false)

val SkydownHeroEyebrowTextStyle = TextStyle(
    fontFamily = SkydownLabelFontFamily,
    fontWeight = FontWeight.Bold,
    fontSize = 14.sp,
    lineHeight = 15.sp,
    letterSpacing = 2.4.sp,
    platformStyle = TightPlatformStyle,
)

val SkydownSectionEyebrowTextStyle = TextStyle(
    fontFamily = SkydownLabelFontFamily, fontWeight = FontWeight.SemiBold,
    fontSize = 13.sp, lineHeight = 16.sp, letterSpacing = 1.6.sp, platformStyle = TightPlatformStyle,
)

val SkydownHeroTitleTextStyle = TextStyle(
    fontFamily = AwergyDisplayFontFamily,
    fontWeight = FontWeight.Normal,
    fontSize = 38.sp,
    lineHeight = 40.sp,
    letterSpacing = 0.sp,
    platformStyle = TightPlatformStyle,
)

val SkydownCompactHeroTitleTextStyle = TextStyle(
    fontFamily = AwergyDisplayFontFamily,
    fontWeight = FontWeight.Normal,
    fontSize = 35.sp,
    lineHeight = 37.sp,
    letterSpacing = 0.sp,
    platformStyle = TightPlatformStyle,
)

val SkydownHeroSubtitleTextStyle = TextStyle(
    fontFamily = FontFamily.Default,
    fontWeight = FontWeight.Medium,
    fontSize = 17.sp,
    lineHeight = 23.sp,
    letterSpacing = 0.sp,
    platformStyle = TightPlatformStyle,
)

val SkydownEditorialCaptionTextStyle = TextStyle(
    fontFamily = FontFamily.Default,
    fontWeight = FontWeight.Medium,
    fontSize = 13.4.sp,
    lineHeight = 18.sp,
    letterSpacing = 0.18.sp,
    platformStyle = TightPlatformStyle,
)

/** Working surfaces: readable field labels, distinct from compact editorial metadata. */
val SkydownFieldLabelTextStyle = SkydownEditorialCaptionTextStyle.copy(
    fontSize = 15.sp,
    lineHeight = 20.sp,
    fontWeight = FontWeight.SemiBold,
    letterSpacing = 0.sp,
)

val SkydownBodyCaptionTextStyle = TextStyle(
    fontFamily = FontFamily.Default,
    fontWeight = FontWeight.Medium,
    fontSize = 13.4.sp,
    lineHeight = 18.sp,
    letterSpacing = 0.04.sp,
    platformStyle = TightPlatformStyle,
)

val SkydownCardTitleTextStyle = TextStyle(
    fontFamily = SyneTitleFontFamily,
    fontWeight = FontWeight.SemiBold,
    fontSize = 22.sp,
    lineHeight = 27.sp,
    letterSpacing = 0.sp,
    platformStyle = TightPlatformStyle,
)

val SkydownSectionTitleTextStyle = TextStyle(
    fontFamily = SyneTitleFontFamily,
    fontWeight = FontWeight.Bold,
    fontSize = 31.sp,
    lineHeight = 35.sp,
    letterSpacing = 0.sp,
    platformStyle = TightPlatformStyle,
)

/** The same Syne editorial role as Swift AppTypography.cinemaEditorialTitle. */
internal val SkydownCinemaEditorialTextStyle = SkydownSectionTitleTextStyle.copy(
    fontSize = SkydownCinemaTokens.editorialTitleSize.sp, lineHeight = 52.sp,
)
val SkydownPrimaryActionTextStyle = TextStyle(
    fontFamily = FontFamily.Default, fontWeight = FontWeight.SemiBold,
    fontSize = 17.sp, lineHeight = 22.sp, platformStyle = TightPlatformStyle,
)
/** Native interface section role, matching Swift AppTypography.sectionHeadline. */
val SkydownSectionHeadlineTextStyle = SkydownPrimaryActionTextStyle.copy(fontSize = 18.5.sp, lineHeight = 24.sp)
val SkydownListTitleTextStyle = TextStyle(
    fontFamily = FontFamily.Default, fontWeight = FontWeight.SemiBold,
    fontSize = 16.2.sp, lineHeight = 21.sp, platformStyle = TightPlatformStyle,
)
val SkydownListMetaTextStyle = SkydownBodyCaptionTextStyle.copy(fontSize = 12.8.sp, lineHeight = 17.sp)

val SkydownPanelTitleTextStyle = TextStyle(
    fontFamily = SyneTitleFontFamily,
    fontWeight = FontWeight.Bold,
    fontSize = 22.sp,
    lineHeight = 28.sp,
    letterSpacing = 0.sp,
    platformStyle = TightPlatformStyle,
)

/** Kompaktes Awergy-Label: Music-Katalog Künstlernamen-Buttons. */
val SkydownMusicArtistNameTextStyle = TextStyle(
    fontFamily = FontFamily(
        Font(R.font.awergy_regular, FontWeight.Normal),
    ),
    fontWeight = FontWeight.Normal,
    fontSize = 17.5.sp,
    lineHeight = 21.sp,
    letterSpacing = 0.2.sp,
    platformStyle = TightPlatformStyle,
)

val Typography = Typography(
    headlineLarge = TextStyle(
        fontFamily = AwergyDisplayFontFamily,
        fontWeight = FontWeight.Normal,
        fontSize = 40.sp,
        lineHeight = 42.sp,
        letterSpacing = 0.sp,
        platformStyle = TightPlatformStyle,
    ),
    headlineMedium = TextStyle(
        fontFamily = SyneTitleFontFamily,
        fontWeight = FontWeight.ExtraBold,
        fontSize = 28.sp,
        lineHeight = 31.sp,
        letterSpacing = 0.sp,
        platformStyle = TightPlatformStyle,
    ),
    headlineSmall = TextStyle(
        fontFamily = SyneTitleFontFamily,
        fontWeight = FontWeight.Bold,
        fontSize = 23.sp,
        lineHeight = 27.sp,
        letterSpacing = 0.sp,
        platformStyle = TightPlatformStyle,
    ),
    titleLarge = TextStyle(
        fontFamily = SyneTitleFontFamily,
        fontWeight = FontWeight.SemiBold,
        fontSize = 18.5.sp,
        lineHeight = 23.sp,
        letterSpacing = 0.sp,
        platformStyle = TightPlatformStyle,
    ),
    titleMedium = TextStyle(
        fontFamily = FontFamily.Default,
        fontWeight = FontWeight.SemiBold,
        fontSize = 16.sp,
        lineHeight = 20.sp,
        letterSpacing = 0.sp,
        platformStyle = TightPlatformStyle,
    ),
    titleSmall = TextStyle(
        fontFamily = FontFamily.Default,
        fontWeight = FontWeight.Medium,
        fontSize = 15.sp,
        lineHeight = 19.sp,
        platformStyle = TightPlatformStyle,
    ),
    bodyLarge = TextStyle(
        fontFamily = FontFamily.Default,
        fontWeight = FontWeight.Normal,
        fontSize = 17.sp,
        lineHeight = 24.sp,
        platformStyle = TightPlatformStyle,
    ),
    bodyMedium = TextStyle(
        fontFamily = FontFamily.Default,
        fontWeight = FontWeight.Normal,
        fontSize = 15.sp,
        lineHeight = 22.sp,
        platformStyle = TightPlatformStyle,
    ),
    bodySmall = TextStyle(
        fontFamily = FontFamily.Default,
        fontWeight = FontWeight.Medium,
        fontSize = 13.4.sp,
        lineHeight = 19.sp,
        platformStyle = TightPlatformStyle,
    ),
    labelLarge = TextStyle(
        fontFamily = FontFamily.Default,
        fontWeight = FontWeight.SemiBold,
        fontSize = 14.2.sp,
        lineHeight = 18.sp,
        letterSpacing = 0.12.sp,
        platformStyle = TightPlatformStyle,
    ),
    labelMedium = TextStyle(
        fontFamily = FontFamily.Default,
        fontWeight = FontWeight.Medium,
        fontSize = 11.5.sp,
        lineHeight = 16.sp,
        letterSpacing = 0.18.sp,
        platformStyle = TightPlatformStyle,
    ),
    labelSmall = TextStyle(
        fontFamily = FontFamily.Default,
        fontWeight = FontWeight.SemiBold,
        fontSize = 10.5.sp,
        lineHeight = 14.sp,
        letterSpacing = 0.32.sp,
        platformStyle = TightPlatformStyle,
    ),
)
