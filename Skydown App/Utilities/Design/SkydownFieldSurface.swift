import SwiftUI

/// Visual field state only. Callers supply validation messages; no domain rules here.
struct SkydownFieldSurface: ViewModifier {
    let colorScheme: ColorScheme
    let isFocused: Bool
    var errorMessage: String? = nil
    var horizontalPadding: CGFloat? = nil
    var verticalPadding: CGFloat? = nil
    var accent: Color? = nil
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.colorSchemeContrast) private var contrast
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        let hasError = errorMessage?.isEmpty == false
        let tokens = SkydownFieldTokens(
            colorScheme: colorScheme, isFocused: isFocused,
            hasError: hasError, increasedContrast: contrast == .increased, accent: accent
        )
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
            content
                .accessibilityHint(Text(errorMessage ?? ""), isEnabled: hasError)
                .font(tokens.bodyFont)
                .padding(.horizontal, horizontalPadding ?? tokens.horizontalInset)
                .padding(.vertical, verticalPadding ?? tokens.verticalInset)
                .frame(minHeight: SkydownLayout.minimumTouchTarget)
                .background(tokens.background, in: RoundedRectangle(cornerRadius: tokens.radius))
                .overlay {
                    RoundedRectangle(cornerRadius: tokens.radius)
                        .stroke(tokens.border, lineWidth: tokens.borderWidth)
                        .allowsHitTesting(false)
                }
                .animation(reduceMotion ? nil : SkydownMotion.microInteraction, value: isFocused)
            if let errorMessage, hasError {
                Label(errorMessage, systemImage: "exclamationmark.circle")
                    .font(tokens.errorFont)
                    .foregroundStyle(AppColors.error(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .opacity(isEnabled ? 1 : tokens.disabledOpacity)
        .animation(reduceMotion ? nil : SkydownMotion.microInteraction, value: hasError)
    }
}

#Preview("Field states") {
    ScrollView {
        ForEach([ColorScheme.light, .dark], id: \.self) { scheme in
            VStack {
                TextField("Normal", text: .constant("Example"))
                    .modifier(SkydownFieldSurface(colorScheme: scheme, isFocused: false))
                TextField("Focused", text: .constant("Example"))
                    .modifier(SkydownFieldSurface(colorScheme: scheme, isFocused: true))
                TextField("Invalid", text: .constant("Example"))
                    .modifier(SkydownFieldSurface(colorScheme: scheme, isFocused: false, errorMessage: "Check this value before saving."))
                TextField("Disabled", text: .constant("Example"))
                    .modifier(SkydownFieldSurface(colorScheme: scheme, isFocused: false))
                    .disabled(true)
            }
            .padding()
            .environment(\.colorScheme, scheme)
        }
    }
}
