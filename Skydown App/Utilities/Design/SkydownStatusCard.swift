import SwiftUI

/// Informational surface only: no hidden action, persistence, or automatic announcement.
struct SkydownStatusCard: View {
    let title: String
    let message: String
    let systemImage: String
    let accent: Color
    let colorScheme: ColorScheme
    var details: [String] = []
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        let tokens = SkydownStatusTokens(
            colorScheme: colorScheme, accent: accent, increasedContrast: contrast == .increased
        )
        VStack(alignment: .leading, spacing: tokens.spacing) {
            HStack(alignment: .firstTextBaseline, spacing: SkydownLayout.stackSpacingMicro) {
                Image(systemName: systemImage)
                    .foregroundStyle(accent)
                    .accessibilityHidden(true)
                Text(title)
                    .foregroundStyle(tokens.foreground)
                    .accessibilityAddTraits(.isHeader)
            }
            .font(tokens.titleFont)
            Text(message)
                .font(tokens.bodyFont)
                .foregroundStyle(tokens.supportingText)
                .fixedSize(horizontal: false, vertical: true)
            ForEach(Array(details.filter { !$0.isEmpty }.enumerated()), id: \.offset) { _, detail in
                Text(detail)
                    .font(tokens.detailFont)
                    .foregroundStyle(tokens.supportingText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(tokens.inset)
        .background(tokens.background, in: RoundedRectangle(cornerRadius: tokens.radius))
        .overlay {
            RoundedRectangle(cornerRadius: tokens.radius)
                .stroke(tokens.border, lineWidth: tokens.borderWidth)
        }
    }
}

#Preview("Status · light / dark / large text") {
    ScrollView {
        ForEach([ColorScheme.light, .dark], id: \.self) { scheme in
            SkydownStatusCard(
                title: "Connection unavailable",
                message: "Your changes are still here. Check the connection before trying again.",
                systemImage: "wifi.slash",
                accent: AppColors.error(for: scheme), colorScheme: scheme,
                details: ["Nothing has been submitted."]
            )
            .padding()
            .environment(\.colorScheme, scheme)
        }
    }
    .dynamicTypeSize(.accessibility2)
}
