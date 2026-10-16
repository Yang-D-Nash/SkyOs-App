import SwiftUI

/// Focus selection, deliberately separate from playback and admin actions.
struct VideoClipSelectionRow: View {
    let title: String
    let project: String
    let isSelected: Bool
    let colorScheme: ColorScheme
    let onSelect: () -> Void

    var body: some View {
        Button {
            guard !isSelected else { return }
            SkydownHaptics.selection()
            onSelect()
        } label: {
            HStack(alignment: .center, spacing: SkydownLayout.stackSpacingCompact) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "film")
                    .foregroundStyle(AppColors.accent(for: colorScheme))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
                    Text(title)
                        .font(AppTypography.listTitle)
                        .foregroundStyle(AppColors.text(for: colorScheme))
                    if !project.isEmpty {
                        Text(project)
                            .font(AppTypography.bodyCaption)
                            .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, SkydownLayout.stackSpacingCompact)
            .frame(minHeight: SkydownLayout.minimumTouchTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .skydownTactileAction()
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityHint(AppLocalized.text("video.selection.hint", fallback: "Show this clip in the player without starting playback"))
    }
}
