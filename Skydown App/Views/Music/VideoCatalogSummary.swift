import SwiftUI

/// Loaded metadata only. Counts and guidance never change selection or report remote totals.
struct VideoCatalogSummary: View {
    let resultCount: Int
    let loadedCount: Int
    let isFiltered: Bool
    let colorScheme: ColorScheme
    let onReset: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
            Text(String(format: AppLocalized.text("video.catalog.result_summary",
                fallback: "%d matching videos · %d loaded"), resultCount, loadedCount))
                .font(AppTypography.buttonLabel)
                .foregroundStyle(AppColors.text(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
            Text(AppLocalized.text(isFiltered ? "video.catalog.filtered_hint" : "video.catalog.browse_hint",
                fallback: isFiltered ? "Search and filters narrow the list. Your selected film stays selected."
                    : "Choose a film. Start playback in the player."))
                .font(AppTypography.bodyCaption)
                .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
            if isFiltered {
                Button(AppLocalized.text("video.catalog.reset", fallback: "Reset filters"), action: onReset)
                    .font(AppTypography.buttonLabel)
                    .frame(minHeight: SkydownLayout.minimumTouchTarget)
                    .buttonStyle(SkydownTactileButtonStyle())
                    .accessibilityIdentifier("video.catalog.reset")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
    }
}
