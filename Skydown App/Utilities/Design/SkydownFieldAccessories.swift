import SwiftUI

struct SkydownFieldLabel: View {
    let title: String
    let colorScheme: ColorScheme

    var body: some View {
        Text(title)
            .font(.inter(.subheadline).weight(.semibold))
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
        content.modifier(SkydownKeyboardDoneClaim(isActive: isFocused, action: onDone))
    }
}
