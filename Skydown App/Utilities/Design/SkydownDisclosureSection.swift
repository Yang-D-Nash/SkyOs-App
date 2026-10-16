import SwiftUI

/// Uses native disclosure semantics. Expansion and content remain feature-owned.
struct SkydownDisclosureSection<Content: View>: View {
    let title: String
    let systemImage: String
    let colorScheme: ColorScheme
    @Binding var isExpanded: Bool
    var summary: String? = nil
    @ViewBuilder let content: Content
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let tokens = SkydownDisclosureTokens(colorScheme: colorScheme)
        DisclosureGroup(
            isExpanded: $isExpanded.animation(reduceMotion ? nil : SkydownMotion.statusTransition)
        ) {
            content
                .padding(.top, SkydownLayout.stackSpacingCompact)
        } label: {
            HStack(alignment: .firstTextBaseline, spacing: SkydownLayout.stackSpacingMicro) {
                Image(systemName: systemImage)
                    .foregroundStyle(tokens.accent)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
                    Text(title)
                        .font(tokens.titleFont)
                        .foregroundStyle(tokens.foreground)
                        .fixedSize(horizontal: false, vertical: true)
                    if let summary, !summary.isEmpty {
                        Text(summary)
                            .font(tokens.summaryFont)
                            .foregroundStyle(tokens.supportingText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .frame(maxWidth: .infinity, minHeight: tokens.headerMinimumHeight, alignment: .leading)
            .contentShape(Rectangle())
        }
        .tint(tokens.accent)
        .padding(tokens.inset)
        .skydownPanelSurface(colorScheme: colorScheme, cornerRadius: tokens.radius, appearance: .quiet)
        .transaction { transaction in
            if reduceMotion { transaction.animation = nil }
        }
    }
}

#Preview("Disclosure states") {
    DisclosurePreview()
}

private struct DisclosurePreview: View {
    @State private var isExpanded = false
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        ScrollView {
            SkydownDisclosureSection(
                title: "Equipment & setup", systemImage: "camera", colorScheme: scheme,
                isExpanded: $isExpanded, summary: "Explore the production setup"
            ) {
                Text("Content stays inside the feature, not in the design component.")
            }
            .padding()
        }
    }
}
