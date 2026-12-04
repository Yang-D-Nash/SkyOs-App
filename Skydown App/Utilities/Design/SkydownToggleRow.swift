import SwiftUI

/// A bound control only. The feature owns persistence and permission decisions.
struct SkydownToggleRow: View {
    let title: String
    @Binding var isOn: Bool
    let colorScheme: ColorScheme
    var subtitle: String? = nil
    var isEnabled = true
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.isEnabled) private var environmentEnabled

    var body: some View {
        let tokens = SkydownToggleTokens()
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: tokens.spacing))
            : AnyLayout(HStackLayout(spacing: tokens.spacing))
        layout {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
                Text(title)
                    .font(tokens.titleFont)
                    .foregroundStyle(AppColors.text(for: colorScheme))
                if let subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                        .font(tokens.subtitleFont)
                        .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityHidden(true)
            // Kein sichtbares Label: der eigene Stil zeichnet `configuration.label` trotz `labelsHidden()`,
            // `.fixedSize()` nahm dann die ganze Breite und der Text brach je Buchstabe um (Premium-Audit 04.12.).
            Toggle(isOn: $isOn) { EmptyView() }
                .labelsHidden()
                .toggleStyle(SkydownPremiumToggleStyle(colorScheme: colorScheme))
                .fixedSize()
                .accessibilityLabel(title)
                .accessibilityHint(subtitle ?? "")
        }
        .frame(maxWidth: .infinity, minHeight: tokens.minimumHeight, alignment: .leading)
        .padding(tokens.inset)
        .background(AppColors.secondaryBackground(for: colorScheme), in: RoundedRectangle(cornerRadius: tokens.radius))
        .disabled(!isEnabled)
        .opacity(isEnabled && environmentEnabled ? 1 : tokens.disabledOpacity)
    }
}

#Preview("Toggle states") {
    VStack {
        SkydownToggleRow(title: "Enabled", isOn: .constant(true), colorScheme: .light, subtitle: "A readable explanation of this setting.")
        SkydownToggleRow(title: "Disabled", isOn: .constant(false), colorScheme: .light, isEnabled: false)
    }
    .padding()
    .dynamicTypeSize(.accessibility2)
}
