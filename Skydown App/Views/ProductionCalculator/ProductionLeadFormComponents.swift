import SwiftUI

struct ProductionInlineStatusMessage: View {
    let message: String
    let systemImage: String
    let tint: Color
    let colorScheme: ColorScheme
    var body: some View {
        SkydownStatusCard(
            title: AppLocalized.text("support.notice.review", fallback: "Check your request"),
            message: message, systemImage: systemImage, accent: tint, colorScheme: colorScheme
        )
    }
}

struct ProductionLeadSummaryMetric: View {
    let title: String
    let value: String
    let accent: Color
    let colorScheme: ColorScheme
    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
            Text(title).font(.inter(.caption)).foregroundStyle(AppColors.secondaryText(for: colorScheme))
            Text(value).font(.inter(.subheadline).weight(.semibold)).foregroundStyle(AppColors.text(for: colorScheme))
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(SkydownLayout.inlineSurfacePadding)
        .skydownPanelSurface(colorScheme: colorScheme, accent: accent, appearance: .quiet)
    }
}

struct ProductionLeadField: View {
    let title: String
    @Binding var text: String
    let colorScheme: ColorScheme
    var keyboard: UIKeyboardType = .default
    var textContentType: UITextContentType?
    var autocapitalization: TextInputAutocapitalization = .words
    var autocorrectionDisabled = false
    var errorMessage: String? = nil
    var body: some View {
        SkydownPremiumTextInput(
            title: title, text: $text, colorScheme: colorScheme,
            keyboardType: keyboard, autocapitalization: autocapitalization,
            autocorrectionDisabled: autocorrectionDisabled, textContentType: textContentType, errorMessage: errorMessage
        )
    }
}

struct ProductionLeadMessageField: View {
    let title: String
    @Binding var text: String
    let colorScheme: ColorScheme
    var body: some View {
        SkydownTextEditor(title: title, text: $text, colorScheme: colorScheme, placeholder: title, minHeight: 118)
    }
}

struct ProductionConsentToggle: View {
    @Binding var isOn: Bool
    let colorScheme: ColorScheme
    var body: some View {
        SkydownToggleRow(
            title: AppLocalized.text("production.contact.consent", fallback: "Permission to contact"),
            isOn: $isOn, colorScheme: colorScheme,
            subtitle: "Ich bin einverstanden, dass Skydown meine Angaben zur Bearbeitung dieser Anfrage nutzt und mich dazu kontaktiert."
        )
    }
}
