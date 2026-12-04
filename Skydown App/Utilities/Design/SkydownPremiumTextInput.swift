import SwiftUI
import UIKit

struct SkydownPremiumTextInput: View {
    let title: String
    @Binding var text: String
    let colorScheme: ColorScheme
    var placeholder: String? = nil
    var systemImage: String? = nil
    var accent: Color? = nil
    var isSecure: Bool = false
    var keyboardType: UIKeyboardType = .default
    var autocapitalization: TextInputAutocapitalization = .sentences
    var autocorrectionDisabled: Bool = false
    var minLines: Int = 1
    var maxLines: Int = 1
    var accessibilityIdentifier: String? = nil
    var textContentType: UITextContentType? = nil
    var errorMessage: String? = nil

    @FocusState private var isFocused: Bool
    /// Premium-Audit 04.12.: Passwort anzeigen wie Android (Augen-Knopf), Fokus bleibt beim Umschalten erhalten.
    @State private var revealsSecureText = false

    private var resolvedAccent: Color {
        accent ?? AppColors.accent(for: colorScheme)
    }

    private var resolvedPlaceholder: String {
        placeholder ?? title
    }

    private var isMultiline: Bool {
        maxLines > 1
    }

    private var disablesAutocorrection: Bool {
        autocorrectionDisabled || isSecure || keyboardType == .emailAddress || keyboardType == .URL
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
            SkydownFieldLabel(title: title, colorScheme: colorScheme)

            HStack(alignment: isMultiline ? .top : .center, spacing: SkydownLayout.stackSpacingSnug) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(resolvedAccent.opacity(0.88))
                        .accessibilityHidden(true)
                        .frame(width: 20, height: 24)
                        .padding(.top, isMultiline ? 2 : 0)
                }

                inputField
                    .font(AppTypography.body)
                    .foregroundColor(AppColors.text(for: colorScheme))
                    .textInputAutocapitalization(autocapitalization)
                    .keyboardType(keyboardType)
                    .textContentType(textContentType)
                    .autocorrectionDisabled(disablesAutocorrection)
                    .textFieldStyle(.plain)
                    .submitLabel(isMultiline ? .return : .done)
                    .focused($isFocused)
                    .accessibilityLabel(title)
                    .onSubmit { if !isMultiline { isFocused = false } }
                    .modifier(SkydownOptionalAccessibilityIdentifier(identifier: accessibilityIdentifier))

                if isSecure {
                    Button {
                        let keepsFocus = isFocused
                        revealsSecureText.toggle()
                        if keepsFocus { DispatchQueue.main.async { isFocused = true } }
                    } label: {
                        Image(systemName: revealsSecureText ? "eye.slash" : "eye")
                            .contentTransition(.symbolEffect(.replace))
                            .animation(SkydownMotion.microInteraction, value: revealsSecureText)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                            // Gleiche Höhe wie das Feldsymbol (24), damit Passwort- und E-Mail-Feld gleich hoch sind.
                            .frame(width: 36, height: 24)
                            .contentShape(Rectangle())
                    }
                    .skydownTactileAction()
                    .accessibilityLabel(revealsSecureText
                        ? AppLocalized.text("auth.password.hide", fallback: "Hide password")
                        : AppLocalized.text("auth.password.show", fallback: "Show password"))
                }
            }
            .modifier(SkydownFieldSurface(
                colorScheme: colorScheme, isFocused: isFocused, errorMessage: errorMessage,
                verticalPadding: isMultiline ? SkydownLayout.inlineSurfacePadding : nil,
                accent: resolvedAccent
            ))
        }
    }

    @ViewBuilder
    private var inputField: some View {
        if isSecure && !revealsSecureText {
            SecureField(resolvedPlaceholder, text: $text)
        } else if isMultiline {
            TextField(resolvedPlaceholder, text: $text, axis: .vertical)
                .lineLimit(minLines...maxLines)
        } else {
            TextField(resolvedPlaceholder, text: $text)
        }
    }
}

private struct SkydownOptionalAccessibilityIdentifier: ViewModifier {
    let identifier: String?

    func body(content: Content) -> some View {
        if let identifier, !identifier.isEmpty {
            content.accessibilityIdentifier(identifier)
        } else {
            content
        }
    }
}
