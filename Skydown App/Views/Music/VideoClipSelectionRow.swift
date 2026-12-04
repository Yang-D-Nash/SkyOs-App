import SwiftUI

enum VideoClipSelectionTokens {
    static let iconSize: CGFloat = 20
    static let horizontalInset: CGFloat = 12
    static let radius: CGFloat = 14
    static let selectedTint = 0.08
    static let duration = 0.18
}

/// Focus selection, deliberately separate from playback and admin actions.
struct VideoClipSelectionRow: View {
    let title: String
    let project: String
    let isSelected: Bool
    let colorScheme: ColorScheme
    let onSelect: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private var visibleProject: String? {
        let value = project.trimmingCharacters(in: .whitespacesAndNewlines)
        return value.isEmpty || value.caseInsensitiveCompare(title.trimmingCharacters(in: .whitespacesAndNewlines)) == .orderedSame ? nil : value
    }

    var body: some View {
        Button {
            // Re-selecting the focused work returns to its player without pretending it is a new choice.
            if !isSelected { SkydownHaptics.selection() }
            onSelect()
        } label: {
            HStack(alignment: .center, spacing: SkydownLayout.stackSpacingCompact) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "film")
                    .contentTransition(.symbolEffect(.replace))
                    .animation(SkydownMotion.microInteraction, value: isSelected)
                    .font(.system(size: VideoClipSelectionTokens.iconSize))
                    .frame(width: VideoClipSelectionTokens.iconSize)
                    .foregroundStyle(AppColors.accent(for: colorScheme))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
                    if isSelected {
                        Text(AppLocalized.text("video.selection.selected", fallback: "Selected"))
                            .font(AppTypography.bodyCaption)
                            .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    }
                    Text(title)
                        .font(AppTypography.listTitle)
                        .foregroundStyle(AppColors.text(for: colorScheme))
                    if let visibleProject {
                        Text(visibleProject)
                            .font(AppTypography.bodyCaption)
                            .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, SkydownLayout.stackSpacingCompact)
            .padding(.horizontal, VideoClipSelectionTokens.horizontalInset)
            .frame(minHeight: SkydownLayout.minimumTouchTarget)
            .background {
                LinearGradient(colors: [AppColors.accent(for: colorScheme).opacity(VideoClipSelectionTokens.selectedTint), .clear],
                    startPoint: .leading, endPoint: .trailing)
                    .opacity(isSelected ? 1 : 0)
                    .clipShape(RoundedRectangle(cornerRadius: VideoClipSelectionTokens.radius))
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .skydownTactileAction()
        .animation(reduceMotion ? nil : .easeOut(duration: VideoClipSelectionTokens.duration), value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityHint(AppLocalized.text("video.selection.hint", fallback: "Show this clip in the player without starting playback"))
    }
}
