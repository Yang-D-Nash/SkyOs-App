import SwiftUI

struct SkydownFieldLabel: View {
    let title: String
    let colorScheme: ColorScheme

    var body: some View {
        Text(title)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(AppColors.text(for: colorScheme))
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Each field contributes a keyboard action only while it owns focus.
struct SkydownKeyboardDone: ViewModifier {
    let isFocused: Bool
    let colorScheme: ColorScheme
    let onDone: () -> Void

    func body(content: Content) -> some View {
        content.toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                if isFocused {
                    Spacer()
                    SkydownBrandActionButton(
                        title: AppLocalized.text("common.done", fallback: "Done"),
                        accent: AppColors.accent(for: colorScheme),
                        colorScheme: colorScheme,
                        role: .muted,
                        font: .subheadline.weight(.semibold),
                        cornerRadius: SkydownLayout.denseRadius,
                        verticalPadding: SkydownLayout.stackSpacingMicro,
                        expandToFullWidth: false,
                        action: onDone
                    )
                }
            }
        }
    }
}
