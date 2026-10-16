import SwiftUI

/// Readable outside the player, so titles do not cover native playback controls.
struct VideoFocusDetails: View {
    let title: String
    let project: String
    let notes: String
    let colorScheme: ColorScheme
    @State private var showsNotes = false

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingRelaxed) {
            Text(title)
                .font(AppTypography.cardTitle)
                .foregroundStyle(AppColors.text(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if !project.isEmpty {
                Text(project)
                    .font(AppTypography.bodyCaption)
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                SkydownDisclosureSection(
                    title: AppLocalized.text("video.focus.about", fallback: "About this film"),
                    systemImage: "text.alignleft", colorScheme: colorScheme,
                    isExpanded: $showsNotes
                ) {
                    Text(notes)
                        .font(AppTypography.body)
                        .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                        .textSelection(.enabled)
                }
            }
        }
    }
}
