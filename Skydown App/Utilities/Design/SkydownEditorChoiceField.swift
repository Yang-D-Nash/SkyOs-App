import SwiftUI

struct SkydownEditorChoice: Identifiable {
    let id: String
    let title: String
}

/// Named selection with a persistent current value; opening the menu never edits the draft.
struct SkydownEditorChoiceField: View {
    let label: String
    @Binding var selection: String
    let choices: [SkydownEditorChoice]
    let colorScheme: ColorScheme
    @Environment(\.isEnabled) private var isEnabled

    private var currentTitle: String { choices.first { $0.id == selection }?.title ?? selection }

    var body: some View {
        Menu {
            Picker(label, selection: Binding(get: { selection }, set: { next in
                guard isEnabled, next != selection, choices.contains(where: { $0.id == next }) else { return }
                selection = next
            })) {
                ForEach(choices) { choice in Text(choice.title).tag(choice.id) }
                if !choices.contains(where: { $0.id == selection }) {
                    Text(currentTitle).tag(selection)
                }
            }
        } label: {
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    SkydownFieldLabel(title: label, colorScheme: colorScheme)
                    Text(currentTitle).font(AppTypography.body)
                        .foregroundStyle(AppColors.text(for: colorScheme))
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.down").font(.caption.weight(.semibold))
                    .frame(width: 20, height: 20)
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme)).accessibilityHidden(true)
            }
            .frame(maxWidth: .infinity, alignment: .leading).frame(minHeight: 48)
            .padding(.horizontal, 12).padding(.vertical, 8)
            .skydownPanelSurface(colorScheme: colorScheme,
                cornerRadius: SkydownLayout.elevatedPanelRadius, appearance: .quiet)
            .contentShape(Rectangle())
        }
        .accessibilityLabel(label).accessibilityValue(currentTitle)
    }
}
