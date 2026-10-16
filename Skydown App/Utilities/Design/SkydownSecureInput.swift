import SwiftUI

struct SkydownSecureInput: View {
    let title: String
    @Binding var text: String
    let colorScheme: ColorScheme
    let placeholder: String
    var errorMessage: String? = nil
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
            SkydownFieldLabel(title: title, colorScheme: colorScheme)
            SecureField(placeholder, text: $text)
                .accessibilityLabel(title)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .submitLabel(.done)
                .onSubmit { isFocused = false }
                .focused($isFocused)
                .modifier(SkydownFieldSurface(colorScheme: colorScheme, isFocused: isFocused, errorMessage: errorMessage))
                .modifier(SkydownKeyboardDone(isFocused: isFocused, colorScheme: colorScheme, onDone: { isFocused = false }))
        }
    }
}
