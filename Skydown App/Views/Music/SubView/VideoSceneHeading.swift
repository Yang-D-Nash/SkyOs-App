import SwiftUI

/// Film first; readable work identity below, never covering provider controls.
struct VideoSceneHeading: View {
    let title: String
    let subtitle: String
    let colorScheme: ColorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
            SkydownCinemaHorizon(colorScheme: colorScheme, world: .video)
            Text(title.isEmpty ? "YouTube" : title)
                .font(AppTypography.cinemaEditorialTitle).skydownLineHeight(.display)
                .foregroundStyle(AppColors.text(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if !subtitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
               subtitle.trimmingCharacters(in: .whitespacesAndNewlines)
                .caseInsensitiveCompare(title.trimmingCharacters(in: .whitespacesAndNewlines)) != .orderedSame {
                Text(subtitle).font(AppTypography.bodyCaption)
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityIdentifier("video.player.work_identity")
    }
}
