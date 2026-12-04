import SwiftUI

struct SkydownTextEditor: View {
    let title: String
    @Binding var text: String
    let colorScheme: ColorScheme
    let placeholder: String
    var minHeight: CGFloat = 110
    var errorMessage: String? = nil
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
            SkydownFieldLabel(title: title, colorScheme: colorScheme)
            TextEditor(text: $text)
                .accessibilityLabel(title)
                .font(.inter(.body))
                .scrollContentBackground(.hidden)
                .frame(minHeight: minHeight)
                .focused($isFocused)
                .overlay(alignment: .topLeading) {
                    if text.isEmpty {
                        Text(placeholder)
                            .font(.inter(.body))
                            .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                            .padding(.horizontal, SkydownLayout.stackSpacingSubtle)
                            .padding(.vertical, SkydownLayout.stackSpacingMicro)
                            .allowsHitTesting(false)
                            .accessibilityHidden(true)
                    }
                }
                .modifier(SkydownFieldSurface(colorScheme: colorScheme, isFocused: isFocused, errorMessage: errorMessage, verticalPadding: SkydownLayout.pillSoftRadius))
                .modifier(SkydownKeyboardDone(isFocused: isFocused, colorScheme: colorScheme, onDone: { isFocused = false }))
        }
    }
}
