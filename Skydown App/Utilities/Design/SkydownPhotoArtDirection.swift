import SwiftUI

/// Authored roles, not one crop for every motif. Foreground reading planes stay semantic.
enum SkydownPhotoArtDirection {
    case world, release, artist, portrait, film

    var verticalAnchor: CGFloat {
        switch self {
        case .world: return SkydownCinemaTokens.photoVerticalAnchor
        case .release: return SkydownCinemaTokens.releasePhotoAnchor
        case .artist: return SkydownCinemaTokens.artistPhotoAnchor
        case .portrait: return SkydownCinemaTokens.portraitPhotoAnchor
        case .film: return SkydownCinemaTokens.filmPhotoAnchor
        }
    }
    var fadeStart: CGFloat {
        switch self {
        case .world: return SkydownCinemaTokens.photoFadeStart
        case .release: return SkydownCinemaTokens.releasePhotoFadeStart
        case .artist: return SkydownCinemaTokens.artistPhotoFadeStart
        case .portrait: return SkydownCinemaTokens.portraitPhotoFadeStart
        case .film: return SkydownCinemaTokens.filmPhotoFadeStart
        }
    }
    var bottomClear: CGFloat {
        switch self {
        case .world: return SkydownCinemaTokens.photoBottomClear
        case .release: return SkydownCinemaTokens.releasePhotoBottomClear
        case .artist: return SkydownCinemaTokens.artistPhotoBottomClear
        case .portrait: return SkydownCinemaTokens.portraitPhotoBottomClear
        case .film: return SkydownCinemaTokens.filmPhotoBottomClear
        }
    }
    var sideFull: CGFloat {
        switch self {
        case .world: return SkydownCinemaTokens.photoSideFull
        case .release: return SkydownCinemaTokens.releasePhotoSideFull
        case .artist: return SkydownCinemaTokens.artistPhotoSideFull
        case .portrait: return SkydownCinemaTokens.portraitPhotoSideFull
        case .film: return SkydownCinemaTokens.filmPhotoSideFull
        }
    }
}
