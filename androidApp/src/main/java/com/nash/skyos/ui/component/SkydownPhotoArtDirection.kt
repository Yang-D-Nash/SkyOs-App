package com.nash.skyos.ui.component

/** Authored roles, not one crop for every motif. No renderer or execution state. */
enum class SkydownPhotoArtDirection {
    World, Release, Artist, Portrait, Film;

    val verticalAnchor: Float get() = when (this) {
        World -> SkydownCinemaTokens.photoVerticalAnchor
        Release -> SkydownCinemaTokens.releasePhotoAnchor
        Artist -> SkydownCinemaTokens.artistPhotoAnchor
        Portrait -> SkydownCinemaTokens.portraitPhotoAnchor
        Film -> SkydownCinemaTokens.filmPhotoAnchor
    }
    val fadeStart: Float get() = when (this) {
        World -> SkydownCinemaTokens.photoFadeStart
        Release -> SkydownCinemaTokens.releasePhotoFadeStart
        Artist -> SkydownCinemaTokens.artistPhotoFadeStart
        Portrait -> SkydownCinemaTokens.portraitPhotoFadeStart
        Film -> SkydownCinemaTokens.filmPhotoFadeStart
    }
    val bottomClear: Float get() = when (this) {
        World -> SkydownCinemaTokens.photoBottomClear
        Release -> SkydownCinemaTokens.releasePhotoBottomClear
        Artist -> SkydownCinemaTokens.artistPhotoBottomClear
        Portrait -> SkydownCinemaTokens.portraitPhotoBottomClear
        Film -> SkydownCinemaTokens.filmPhotoBottomClear
    }
    val sideFull: Float get() = when (this) {
        World -> SkydownCinemaTokens.photoSideFull
        Release -> SkydownCinemaTokens.releasePhotoSideFull
        Artist -> SkydownCinemaTokens.artistPhotoSideFull
        Portrait -> SkydownCinemaTokens.portraitPhotoSideFull
        Film -> SkydownCinemaTokens.filmPhotoSideFull
    }
}
