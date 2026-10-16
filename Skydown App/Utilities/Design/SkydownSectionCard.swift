import SwiftUI

/// Content hierarchy, not a screen container. Business state stays with the feature.
struct SkydownSectionCard<Content: View>: View {
    let title: String
    let colorScheme: ColorScheme
    @ViewBuilder let content: Content
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        let tokens = SkydownPanelTokens(colorScheme: colorScheme, accent: AppColors.accent(for: colorScheme), increasedContrast: contrast == .increased)
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingRelaxed) {
            Text(title)
                .font(AppTypography.sectionHeadline)
                .foregroundStyle(AppColors.text(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            content
        }
        .padding(tokens.sectionInset)
        .skydownPanelSurface(
            colorScheme: colorScheme,
            cornerRadius: tokens.sectionRadius,
            appearance: .quiet
        )
    }
}

#Preview("Panel appearances") {
    ScrollView {
        ForEach([ColorScheme.light, .dark], id: \.self) { scheme in
            VStack {
                SkydownSectionCard(title: "Quiet content", colorScheme: scheme) {
                    Text("A readable surface for forms and grouped controls.")
                }
                Text("Cinematic brand surface")
                    .padding()
                    .skydownPanelSurface(colorScheme: scheme)
            }
            .padding()
            .environment(\.colorScheme, scheme)
        }
    }
}
