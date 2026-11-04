import AVKit
import SwiftUI

/// The handoff's hero never constructs/loads a media item until the explicit play action.
struct ArtistHeroUserPlayback: View {
    let player: AVPlayer
    let hasStarted: Bool
    let imageURL: String?
    let colorScheme: ColorScheme
    let onPlay: () -> Void

    var body: some View {
        Group {
            if hasStarted {
                VideoPlayer(player: player)
            } else {
                ZStack(alignment: .bottomLeading) {
                    SkydownWorldPhoto(colorScheme: colorScheme, world: .music,
                        imageURL: imageURL, imageName: nil, artDirection: .artist)
                    SkydownBrandActionButton(
                        title: AppLocalized.text("artist.media.play_hero", fallback: "Play artist film"),
                        systemImage: "play.fill", accent: AppColors.accent(for: colorScheme),
                        colorScheme: colorScheme, expandToFullWidth: false, action: onPlay)
                        .padding(SkydownLayout.cardPadding)
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.elevatedPanelRadius))
    }
}
